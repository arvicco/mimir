# test/fixtures -- recorded API responses

Real responses trimmed to the minimum the parsers need
(the trim IS part of the frozen fixture shape). Regenerate
with `rake fixtures:record` (network; loop-run since the
2026-09-12 ruling), then review the diff before committing.

Recorded 2026-07-04 18:27 UTC:

- `deribit_index.json` -- OK (https://www.deribit.com/api/v2/public/get_index_price?index_name=btc_usd)
- `deribit_book_summary.json` -- OK (https://www.deribit.com/api/v2/public/get_book_summary_by_currency?currency=BTC&kind=option)
- `deribit_book_full.json` -- OK (https://www.deribit.com/api/v2/public/get_book_summary_by_currency?currency=BTC&kind=option) -- full live board, untrimmed strikes (SVI surface pin); recorded 2026-09-12
- `deribit_futures.json` -- OK (https://www.deribit.com/api/v2/public/get_book_summary_by_currency?currency=BTC&kind=future)
- `cboe_options.json` -- OK (https://cdn.cboe.com/api/global/delayed_quotes/options/IBIT.json)
- `coinmetrics_prices.json` -- OK (https://community-api.coinmetrics.io/v4/timeseries/asset-metrics?assets=btc&metrics=PriceUSD&frequency=1d&page_size=5&paging_from=start&start_time=2026-06-28)
- `coinmetrics_onchain.json` -- OK (https://community-api.coinmetrics.io/v4/timeseries/asset-metrics?assets=btc&metrics=CapMVRVCur,PriceUSD&frequency=1d&page_size=5&start_time=2026-06-28)
- `okx_funding.json` -- OK (https://www.okx.com/api/v5/public/funding-rate-history?instId=BTC-USDT-SWAP&limit=21)
- `okx_funding_now.json` -- OK (https://www.okx.com/api/v5/public/funding-rate?instId=BTC-USDT-SWAP)
- `binance_spot.json` -- OK (https://api.binance.com/api/v3/ticker/price?symbol=BTCUSDT)
- `coinbase_ticker.json` -- OK (https://api.exchange.coinbase.com/products/BTC-USD/ticker)
- `mempool_hashrate.json` -- OK (https://mempool.space/api/v1/mining/hashrate/6m)
- `mempool_hashrate_all.json` -- OK (https://mempool.space/api/v1/mining/hashrate/all -- full-history hashrate for the M12 replay harness; recorded 2026-09-12)
- `defillama_stables.json` -- OK (https://stablecoins.llama.fi/stablecoins?includePrices=false)
- `llama_charts_usdt.json` -- OK (https://stablecoins.llama.fi/stablecoincharts/all?stablecoin=1 -- USDT daily supply history for the M12 replay harness; recorded 2026-09-12)
- `llama_charts_usdc.json` -- OK (https://stablecoins.llama.fi/stablecoincharts/all?stablecoin=2 -- USDC daily supply history for the M12 replay harness; recorded 2026-09-12)
- `coinglass_premium_index.json` -- OK (https://open-api-v4.coinglass.com/api/coinbase-premium-index?interval=1d -- Coinbase premium daily history for the M12 replay harness; recorded 2026-09-12)
- `coinglass_bubble_index.json` -- OK (https://open-api-v4.coinglass.com/api/index/bitcoin/bubble-index -- bubble-index history for the M12 x-ref card; recorded 2026-09-12)
- `farside_flows.html` -- OK (https://farside.co.uk/btc/)
- `coinglass_flows.json` -- OK (https://open-api-v4.coinglass.com/api/etf/bitcoin/flow-history)
- `frankfurter_fx.json` -- OK (https://api.frankfurter.dev/v1/latest?base=USD&symbols=JPY)
- `fred_walcl.json` -- OK (https://api.stlouisfed.org/fred/series/observations?series_id=WALCL&api_key=[REDACTED]&file_type=json&sort_order=desc&limit=6)
- `fred_wtregen.json` -- OK (https://api.stlouisfed.org/fred/series/observations?series_id=WTREGEN&api_key=[REDACTED]&file_type=json&sort_order=desc&limit=6)
- `fred_rrpontsyd.json` -- OK (https://api.stlouisfed.org/fred/series/observations?series_id=RRPONTSYD&api_key=[REDACTED]&file_type=json&sort_order=desc&limit=25)
- `fred_dfii10.json` -- OK (https://api.stlouisfed.org/fred/series/observations?series_id=DFII10&api_key=[REDACTED]&file_type=json&sort_order=desc&limit=25)
- `edgar_submissions.json` -- OK (https://data.sec.gov/submissions/CIK0001050446.json)
- `edgar_filing.html` -- OK (https://www.sec.gov/Archives/edgar/data/1050446/000119312526286871/mstr-20260629.htm)
- `bitcointreasuries_table.html` -- OK (https://bitcointreasuries.net/ -- trimmed to 9 entity objects, M7-9 treasury ref)

Recorded 2026-07-08 04:40 UTC (M7-11/12/14 structured sources):

- `coingecko_treasury.json` -- OK (https://api.coingecko.com/api/v3/companies/public_treasury/bitcoin -- trimmed to the universe's 9 rows incl. the empty-symbol SpaceX row)
- `sec_dei_shares.json` -- OK (https://data.sec.gov/api/xbrl/companyconcept/CIK0001849635/dei/EntityCommonStockSharesOutstanding.json -- DJT, trimmed to the last 4 facts)
- `strategytracker_latest.json` -- OK (https://data.strategytracker.com/latest.json -- version pointer, verbatim)
- `strategytracker_treasury.json` -- OK (https://data.strategytracker.com/all.v20260708T041926Z.json -- re-trimmed 2026-07-09 to 3350.T/MSTR/ASST processedMetrics metric fields + last treasury rows, M7-15 validate)

Recorded 2026-07-09 (M7-15 validation tool):

- `btco_latest_payload.json` -- OK (own KV `v1:btco:latest`, 13:32Z envelope verbatim -- the published surface the validator reconciles against)
- `anthropic_baseline.json` -- SYNTHETIC (canned Claude API response carrying a deterministic --baseline research JSON; not a recorded upstream -- the messages API answer is model-generated by nature, M7-16 flow tests)

Recorded 2026-07-10 (non-US quotes, owner ruling that day):

- `yahoo_quote_3350.json` -- OK (https://query1.finance.yahoo.com/v8/finance/chart/3350.T?interval=1d&range=1d -- trimmed to the meta block, 248.0 JPY)

Recorded 2026-07-10 ~21:10 UTC (M8-3/M8-4/M8-5 sources; keyed probes by
the loop under the owner's "keep going" ruling -- refresh on the next
owner-run `rake fixtures:record` pass if recorder entries get added):

- `coinglass_option_info.json` -- OK (https://open-api-v4.coinglass.com/api/option/info?symbol=BTC -- all 6 exchange rows, verbatim)
- `coinglass_max_pain.json` -- OK (https://open-api-v4.coinglass.com/api/option/max-pain?symbol=BTC&exchange=Deribit -- trimmed to the first 4 expiry rows; NOTE the endpoint 400s without the exchange param)
- `coinglass_funding_oi.json` -- OK (https://open-api-v4.coinglass.com/api/futures/funding-rate/oi-weight-history?symbol=BTC&interval=8h -- trimmed to the last 30 OHLC rows)
- `cboe_options_mstr.json` -- OK (https://cdn.cboe.com/api/global/delayed_quotes/options/MSTR.json -- trimmed to 48 live rows: iv>0, oi>0, 16 nearest-ATM strikes across the 3 weekly expiries strictly after the recording day, spot 94.66)

Recorded 2026-08-12 (M10-2, crowd-positioning family; owner-run
`rake fixtures:record SOURCES=...`, all daily/1d, tier-safe cadence.
Each trimmed to the last 10 rows, 03 Aug 2026..12 Aug 2026; all five
endpoints served, none tier-gated):

- `coinglass_oi_aggregated.json` -- OK (https://open-api-v4.coinglass.com/api/futures/open-interest/aggregated-history?symbol=BTC&interval=1d -- aggregated OI OHLC rows: time,open,high,low,close)
- `coinglass_global_ls_ratio.json` -- OK (https://open-api-v4.coinglass.com/api/futures/global-long-short-account-ratio/history?exchange=Binance&symbol=BTCUSDT&interval=1d -- retail account L/S; REQUIRES exchange+symbol (BTCUSDT), 400s otherwise; rows: global_account_long/short_percent + _long_short_ratio)
- `coinglass_top_position_ratio.json` -- OK (https://open-api-v4.coinglass.com/api/futures/top-long-short-position-ratio/history?exchange=Binance&symbol=BTCUSDT&interval=1d -- top-trader position L/S; same required params; rows: top_position_long/short_percent + _long_short_ratio)
- `coinglass_taker_volume.json` -- OK (https://open-api-v4.coinglass.com/api/futures/taker-buy-sell-volume/history?exchange=Binance&symbol=BTCUSDT&interval=1d -- per-exchange taker flow; rows: taker_buy_volume_usd, taker_sell_volume_usd)
- `coinglass_liquidation.json` -- OK (https://open-api-v4.coinglass.com/api/futures/liquidation/aggregated-history?symbol=BTC&interval=1d&exchange_list=Binance,OKX,Bybit -- REQUIRES exchange_list, 400s otherwise; rows: aggregated_long/short_liquidation_usd)
- `coinglass_exchange_balance_list.json` -- OK (https://open-api-v4.coinglass.com/api/exchange/balance/list?symbol=BTC -- M11-7 reserves snapshot, recorded 2026-08-29; rows: exchange_name, total_balance, balance_change_{1d,7d,30d} absolute + percent)
- `coinglass_exchange_balance_chart.json` -- OK (https://open-api-v4.coinglass.com/api/exchange/balance/chart?symbol=BTC -- M11-7 reserves daily history, recorded 2026-08-29, trimmed to the trailing 130 days; data: time_list, price_list, data_map = one balance series per exchange, nil-padded for defunct venues)

`scorecard/` (M10-6, SYNTHETIC -- generated deterministically, not
recorded upstream): fixture ledgers for the scripts/scorecard.rb --json
contract test. Shaped exactly like the real ledgers; sized so h7/h30
cells are eligible and h90 is span-ineligible (both cell shapes pinned).

- `scorecard/prices.csv` -- daily `date,close` closes 2026-05-01..2026-10-15 (alternating +/- moves; the join reference)
- `scorecard/lppl_ledger.jsonl` -- 71 rows / 70 UTC days 2026-05-01..2026-07-09 (one duplicate day exercises dedup-to-last); verdict + trend/envelope/fit/logperiodic/percentile scores
- `scorecard/scenario_history.jsonl` -- 70 daily rows, regime + 7 module scores (etf_flows/funding_basis/cb_premium/macro/hash_ribbons/onchain_value/stables)
- `scorecard/gex_history/` -- 12 daily BTC-combined snapshot files (btc_spot + combined.gamma_flip); span 11d keeps gex cells ineligible
