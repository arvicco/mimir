# frozen_string_literal: true
#
# fake_transport.rb -- preload shim for CONTRACT tests. The real scripts
# run as subprocesses with BTC::Http's transport replaced by a
# fixture-backed fake:
#
#   ruby -I test/support -r fake_transport scripts/gex.rb --json
#
# (contract tests set this via RUBYOPT so it also reaches the
# aggregators' own child processes). Environment knobs:
#
#   FAKE_HTTP_DIR   fixture directory (default test/fixtures)
#   FAKE_HTTP_DENY  comma-separated URL fragments answered with HTTP 500
#   FAKE_NOW        ISO8601 -- freezes Time.now; fixtures carry real
#                   expiries/dates, so tests pin "now" to recording day
#
# Unknown URLs answer 404: a contract test can never reach the wire.

require_relative '../../lib/btc/http'

module FakeTransport
  DIR = ENV['FAKE_HTTP_DIR'] || File.expand_path('../fixtures', __dir__)

  # URL fragment -> fixture file, mirroring lib/btc/fixtures.rb FIXTURES
  # (FRED is matched dynamically on series_id below).
  MAP = [
    ['get_index_price',             'deribit_index.json'],
    ['kind=option',                 'deribit_book_summary.json'],
    ['kind=future',                 'deribit_futures.json'],
    ['delayed_quotes/options/IBIT', 'cboe_options.json'],
    ['metrics=CapMVRVCur',          'coinmetrics_onchain.json'],
    ['metrics=PriceUSD',            'coinmetrics_prices.json'],
    ['funding-rate-history',        'okx_funding.json'], # MUST precede the bare 'public/funding-rate' fragment
    ['public/funding-rate',         'okx_funding_now.json'],
    ['ticker/price',                'binance_spot.json'],
    ['BTC-USD/ticker',              'coinbase_ticker.json'],
    ['hashrate/all',                'mempool_hashrate_all.json'], # MUST precede the bare 'hashrate' fragment
    ['hashrate',                    'mempool_hashrate.json'],
    ['stablecoincharts/all?stablecoin=1', 'llama_charts_usdt.json'], # MUST precede the bare 'stablecoins' host fragment
    ['stablecoincharts/all?stablecoin=2', 'llama_charts_usdc.json'],
    ['stablecoins',                 'defillama_stables.json'],
    ['farside',                     'farside_flows.html'], # also matches the archive-proxy URL
    ['flow-history',                'coinglass_flows.json'],
    ['option/info',                 'coinglass_option_info.json'],
    ['option/max-pain',             'coinglass_max_pain.json'],
    ['oi-weight-history',           'coinglass_funding_oi.json'],
    ['open-interest/aggregated-history', 'coinglass_oi_aggregated.json'],
    ['global-long-short-account-ratio',  'coinglass_global_ls_ratio.json'],
    ['top-long-short-position-ratio',    'coinglass_top_position_ratio.json'],
    ['taker-buy-sell-volume',            'coinglass_taker_volume.json'],
    ['liquidation/aggregated-history',   'coinglass_liquidation.json'],
    ['index/bitcoin/bubble-index',       'coinglass_bubble_index.json'],
    ['coinbase-premium-index',           'coinglass_premium_index.json'],
    ['exchange/balance/list',            'coinglass_exchange_balance_list.json'],
    ['exchange/balance/chart',           'coinglass_exchange_balance_chart.json'],
    ['delayed_quotes/options/MSTR', 'cboe_options_mstr.json'],
    ['frankfurter',                 'frankfurter_fx.json'],
    ['bitcointreasuries',           'bitcointreasuries_table.html'],
    ['companies/public_treasury',   'coingecko_treasury.json'],
    ['api/xbrl/companyconcept',     'sec_dei_shares.json'],
    ['strategytracker.com/latest',  'strategytracker_latest.json'],
    ['strategytracker.com/all.',    'strategytracker_treasury.json'],
    ['api.anthropic.com',           'anthropic_baseline.json'],
    ['query1.finance.yahoo.com',    'yahoo_quote_3350.json'],
    ['submissions/CIK',             'edgar_submissions.json'],
    ['Archives/edgar',              'edgar_filing.html']
  ].freeze

  Res = Struct.new(:code, :body)

  def self.respond(url)
    # FAKE_HTTP_LOG: append every requested URL, one per line, so a test can
    # PROVE which endpoints a subprocess hit (M7-2: the alert must request
    # ONLY the EDGAR submissions endpoint -- no document fetch, no AI).
    if (log = ENV['FAKE_HTTP_LOG']) && !log.empty?
      File.open(log, 'a') { |f| f.puts(url) }
    end

    deny = ENV['FAKE_HTTP_DENY'].to_s.split(',').reject(&:empty?)
    return Res.new('500', 'denied by test') if deny.any? { |f| url.include?(f) }

    file = if (m = url.match(/series_id=(\w+)/))
             "fred_#{m[1].downcase}.json"
           else
             MAP.find { |frag, _| url.include?(frag) }&.last
           end
    path = file && File.join(DIR, file)
    return Res.new('404', "no fixture for #{url}") unless path && File.exist?(path)

    Res.new('200', File.read(path))
  end

  if ENV['FAKE_NOW']
    require 'time'
    FROZEN = Time.parse(ENV['FAKE_NOW']).utc

    class << Time
      def now
        FakeTransport::FROZEN
      end
    end
  end
end

BTC::Http.transport = ->(uri, _req, _opts) { FakeTransport.respond(uri.to_s) }
