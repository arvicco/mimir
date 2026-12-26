#!/usr/bin/env ruby
# frozen_string_literal: true
#
# funding_basis.rb -- perp funding (OKX BTC-USDT-SWAP) plus annualized basis
# of the nearest dated Deribit future. Contrarian positioning gauge:
#
#   score +1  7d avg funding <= -0.010%/8h (crowded shorts = squeeze fuel)
#   score -1  7d avg funding >= +0.010%/8h (longs crowded, downside room)
#   score  0  otherwise
#
# Basis is context, not score: negative annualized basis has historically
# marked terminal capitulation regimes (precedes bottoms by days-weeks).
#
# NOTE: self-reports name 'funding' (not the filename) in --json -- frozen
# contract; the aggregator keys by filename, so only standalone consumers
# see the difference.

require_relative 'common'
require_relative '../../lib/btc/options'
require_relative '../../lib/btc/deribit'

NAME = 'funding'

# Source: OKX (USDT-margined perp, same instrument class, 8h cadence and
# rate scale as the Binance BTCUSDT series the thresholds were tuned on;
# Binance's api/fapi hosts have answered HTTP 451 -- geo/legal block --
# since 2026-11-16, with no public mirror for futures). OKX wraps rows
# in a {code, msg, data} envelope, newest-first, so rows are re-sorted
# ascending before the window is cut.
#
# Replay (M12-1): OKX serves at most 100 dated 8h funding rows per call
# (~33 days -- the SHALLOWEST replay depth in the family, a
# replay-fidelity caveat; the retired Binance source served ~500). Under
# --as-of the 21-row window is the last 21 complete rows before the
# replay date; the live now-rate and the Deribit basis context (now-data,
# no dated past) are honestly skipped.
begin
  limit = Scenario.replay? ? 100 : 21
  url   = "https://www.okx.com/api/v5/public/funding-rate-history?instId=BTC-USDT-SWAP&limit=#{limit}"
  raw   = if Scenario.replay?
            require_relative '../../lib/btc/source_cache'
            BTC::SourceCache.fetch_json('okx_funding_hist', url, ttl: 86_400)['data']
          else
            Scenario.get_json(url)
          end
  hist  = raw['data'].to_a.sort_by { |r| r['fundingTime'].to_i }
  hist  = Scenario.truncate_ms(hist, 'fundingTime').last(21)
  cur   = Scenario.replay? ? nil : Scenario.get_json('https://www.okx.com/api/v5/public/funding-rate?instId=BTC-USDT-SWAP')
rescue StandardError => e
  Scenario.fail_soft(NAME, e.message)
end

rates = hist.map { |h| h['fundingRate'].to_f }
Scenario.fail_soft(NAME, 'no funding history') if rates.empty?
avg7  = rates.inject(:+) / rates.size
now_r = (cur && cur.dig('data', 0, 'fundingRate') || rates.last).to_f

basis = nil
begin
  raise 'no basis under replay' if Scenario.replay?

  spot = BTC::Deribit.index_price('btc_usd')
  futs = BTC::Deribit.book_summary('BTC', 'future')
  nearest = futs.map do |f|
    parts = f['instrument_name'].split('-')
    next unless parts.size == 2 && parts[0] == 'BTC'

    t = BTC::Options.deribit_expiry(parts[1])
    next unless t

    yrs = (t - Time.now.utc) / BTC::Options::YEAR_S
    yrs > 0.02 ? [yrs, f['mark_price'].to_f] : nil
  end.compact.min_by { |yrs, _| yrs }
  basis = nearest && (nearest[1] / spot - 1.0) / nearest[0]
rescue StandardError
  basis = nil
end

score = if avg7 <= -0.0001
          1
        elsif avg7 >= 0.0001
          -1
        else
          0
        end

Scenario.report(NAME, score,
              format('funding 7d avg %+.4f%%/8h, now %+.4f%%; basis %s',
                     avg7 * 100, now_r * 100,
                     basis ? format('%+.1f%% ann.', basis * 100) : 'n/a'),
              'note' => (basis && basis < 0 ? 'NEGATIVE basis: capitulation regime' : nil))
