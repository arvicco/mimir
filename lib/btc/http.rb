# frozen_string_literal: true
#
# http.rb -- the single HTTP seam (ARCHITECTURE.md section 3). All
# runtime HTTP under scripts/ goes through BTC::Http; tests inject a
# fake transport (BTC::Http.transport=), so nothing under test/ can
# reach the network. Extracted from six per-script variants
# (a Phase-0 tool-review finding); per-caller User-Agents and timeouts are passed
# in by the callers, preserving their historical behavior.
#
# Non-200 raises StatusError whose message is exactly "HTTP <code>"
# (the historical text of the suite helpers, so fail-soft headlines are
# unchanged); the response code and body are carried as attributes for
# callers that want detail (ingest.rb). Other exceptions (timeouts, DNS,
# TLS) pass through untouched -- output redaction lives in BTC::Report.

require 'net/http'
require 'json'

module BTC
  module Http
    class StatusError < StandardError
      attr_reader :code, :body

      def initialize(code, body)
        @code = code
        @body = body
        super("HTTP #{code}")
      end
    end

    @transport = nil

    class << self
      # Injectable transport: a callable (uri, request, opts) -> response
      # responding to #code and #body. nil restores the real one.
      attr_writer :transport

      def transport
        @transport || method(:real_transport)
      end
    end

    module_function

    def real_transport(uri, req, opts)
      Net::HTTP.start(uri.host, uri.port,
                      use_ssl: uri.scheme == 'https',
                      open_timeout: opts[:open_timeout],
                      read_timeout: opts[:read_timeout]) { |h| h.request(req) }
    end

    # GET follows up to 3 redirects since 2026-10-10: CBOE moved
    # cdn.cboe.com behind a 307 to cdn-api.cboe.com (~2026-09-26) and
    # every CBOE consumer -- gex:mstr, vol:mstr, the combined GEX's ETF
    # venues, the vol-spread MSTR leg, btco quotes -- went quietly
    # stale for two weeks. Reads follow redirects (the proven farside-archive
    # get_follow); WRITES (post/put, the KV API) never do.
    def get(url, headers = {}, open_timeout: 5, read_timeout: 20)
      get_follow(url, headers, open_timeout: open_timeout, read_timeout: read_timeout)
    end

    def get_json(url, headers = {}, open_timeout: 5, read_timeout: 20)
      JSON.parse(get(url, headers,
                     open_timeout: open_timeout, read_timeout: read_timeout))
    end

    # get() following up to `hops` redirects -- the Internet Archive's
    # latest-snapshot URLs (web/2id_/...) 302 to the concrete capture
    # (the farside fallback). Only for redirects does the transport response need to
    # answer #[] for the Location header (Net::HTTPResponse does; fakes
    # returning 3xx must too). Non-redirect non-200s raise StatusError
    # exactly like get().
    # cdn-api.cboe.com (where cdn.cboe.com 307s, see above) put Cloudflare
    # in front ~2026-11-20 and 403s any request without a www.cboe.com
    # Referer (industry-wide, hit every public CBOE consumer;
    # verified 2026-12-26 with the honest mimir UA). Merged here in the seam, per hop so the
    # cdn -> cdn-api redirect carries it, because every CBOE consumer --
    # the health probe and the fixture recorder included -- must send it
    # or go dark. A caller-supplied Referer wins. GETs only.
    CBOE_REFERER = 'https://www.cboe.com/'

    def cboe_headers(uri, headers)
      host = uri.host.to_s
      return headers unless host == 'cboe.com' || host.end_with?('.cboe.com')
      return headers if headers.key?('Referer')

      headers.merge('Referer' => CBOE_REFERER)
    end

    def get_follow(url, headers = {}, open_timeout: 5, read_timeout: 20, hops: 3)
      (hops + 1).times do
        uri = URI(url)
        req = Net::HTTP::Get.new(uri.request_uri, cboe_headers(uri, headers))
        res = Http.transport.call(uri, req, { open_timeout: open_timeout,
                                              read_timeout: read_timeout })
        code = res.code.to_i
        return res.body if code == 200
        raise StatusError.new(code, res.body) unless
          [301, 302, 303, 307, 308].include?(code)

        loc = res['location'].to_s
        raise StatusError.new(code, res.body) if loc.empty?

        url = loc.start_with?('http') ? loc : (uri + loc).to_s
      end
      raise StatusError.new(508, 'redirect loop')
    end

    def post(url, body, headers = {}, open_timeout: 5, read_timeout: 120)
      uri = URI(url)
      req = Net::HTTP::Post.new(uri.request_uri, headers)
      req.body = body
      run(uri, req, open_timeout: open_timeout, read_timeout: read_timeout)
    end

    # Added for the KV REST API (Phase 2); semantics identical to post.
    def put(url, body, headers = {}, open_timeout: 5, read_timeout: 60)
      uri = URI(url)
      req = Net::HTTP::Put.new(uri.request_uri, headers)
      req.body = body
      run(uri, req, open_timeout: open_timeout, read_timeout: read_timeout)
    end

    def run(uri, req, opts)
      res = Http.transport.call(uri, req, opts)
      raise StatusError.new(res.code.to_i, res.body) unless res.code.to_i == 200

      res.body
    end
  end
end
