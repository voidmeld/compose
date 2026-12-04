# Compose performance

Latest: `e3e2ea644403714ac1792935cb4bec5e8f97aee0` on 2026-12-04T042842Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 5.69 ms | 5.83 ms | -21.4% |
| animate-many/memory/mounted | 2246 KiB | 2246 KiB | +0.7% |
| animate-many/memory/teardown | 8 KiB | 8 KiB | — |
| animate-many/plain | 1.30 ms | 1.32 ms | -19.4% |
| animated-navigation.extreme/compose/burst | 8.33 ms | 8.60 ms | +30.7% |
| animated-navigation.extreme/compose/cold | 9.98 ms | 15.23 ms | +3.2% |
| animated-navigation.extreme/compose/counts | 88.77 ms | 88.77 ms | +27.1% |
| animated-navigation.extreme/compose/settle | 1.2 µs | 1.6 µs | +23.6% |
| animated-navigation.extreme/compose/steady | 35.19 ms | 36.09 ms | +30.0% |
| animated-navigation.extreme/compose/teardown | 2.46 ms | 2.80 ms | +20.3% |
| animated-navigation.extreme/memory/mounted | 7101 KiB | 7101 KiB | +0.0% |
| animated-navigation.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| animated-navigation.extreme/plain/burst | 1.41 ms | 1.45 ms | +28.9% |
| animated-navigation.extreme/plain/cold | 4.32 ms | 6.78 ms | -11.1% |
| animated-navigation.extreme/plain/settle | 0.7 µs | 1.0 µs | +20.0% |
| animated-navigation.extreme/plain/steady | 18.00 ms | 18.37 ms | +27.9% |
| animated-navigation.extreme/plain/teardown | 3.63 ms | 4.14 ms | +22.7% |
| animated-navigation.large/compose/burst | 3.89 ms | 4.20 ms | -6.0% |
| animated-navigation.large/compose/cold | 4.69 ms | 8.93 ms | -17.2% |
| animated-navigation.large/compose/counts | 64.17 ms | 64.17 ms | -6.3% |
| animated-navigation.large/compose/settle | 0.9 µs | 1.1 µs | -31.4% |
| animated-navigation.large/compose/steady | 27.74 ms | 28.89 ms | -3.6% |
| animated-navigation.large/compose/teardown | 1.24 ms | 1.39 ms | -16.2% |
| animated-navigation.large/memory/mounted | 3554 KiB | 3554 KiB | +0.0% |
| animated-navigation.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| animated-navigation.large/plain/burst | 686.6 µs | 736.4 µs | +5.4% |
| animated-navigation.large/plain/cold | 2.25 ms | 5.04 ms | -26.7% |
| animated-navigation.large/plain/settle | 0.6 µs | 1.4 µs | -25.7% |
| animated-navigation.large/plain/steady | 8.94 ms | 9.10 ms | +7.3% |
| animated-navigation.large/plain/teardown | 1.18 ms | 1.36 ms | -9.4% |
| animated-navigation.medium/compose/burst | 1.39 ms | 1.51 ms | +37.2% |
| animated-navigation.medium/compose/cold | 2.02 ms | 2.86 ms | +31.7% |
| animated-navigation.medium/compose/counts | 26.42 ms | 26.42 ms | +39.0% |
| animated-navigation.medium/compose/settle | 0.6 µs | 0.7 µs | -17.4% |
| animated-navigation.medium/compose/steady | 11.58 ms | 11.91 ms | +47.4% |
| animated-navigation.medium/compose/teardown | 330.2 µs | 511.7 µs | -8.3% |
| animated-navigation.medium/memory/mounted | 1175 KiB | 1175 KiB | -0.7% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.medium/plain/burst | 215.7 µs | 267.7 µs | +23.9% |
| animated-navigation.medium/plain/cold | 539.2 µs | 1.61 ms | +7.9% |
| animated-navigation.medium/plain/settle | 0.4 µs | 1.9 µs | +5.0% |
| animated-navigation.medium/plain/steady | 2.62 ms | 2.71 ms | +20.5% |
| animated-navigation.medium/plain/teardown | 190.5 µs | 296.7 µs | +18.3% |
| branch-swap/compose | 3.93 ms | 5.60 ms | +32.6% |
| branch-swap/memory/mounted | 24 KiB | 24 KiB | +0.0% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | — |
| branch-swap/plain | 3.03 ms | 4.13 ms | +27.6% |
| cold-mount-100/compose | 477.6 µs | 790.6 µs | -21.4% |
| cold-mount-100/memory/mounted | 2388 KiB | 2388 KiB | -0.7% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 716.7 µs | 1.04 ms | +3.3% |
| cold-mount-1000/compose | 4.79 ms | 8.57 ms | -23.2% |
| cold-mount-1000/memory/mounted | 23552 KiB | 23552 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-1000/plain | 3.89 ms | 4.23 ms | +4.0% |
| cold-mount-10000/compose | 61.16 ms | 69.86 ms | -10.3% |
| cold-mount-10000/memory/mounted | 237321 KiB | 237321 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-10000/plain | 33.63 ms | 60.42 ms | -34.5% |
| data-grid.extreme/compose/burst | 817.73 ms | 852.66 ms | -1.2% |
| data-grid.extreme/compose/cold | 479.35 ms | 516.28 ms | -1.8% |
| data-grid.extreme/compose/counts | 1250.67 ms | 1250.67 ms | +6.4% |
| data-grid.extreme/compose/settle | 2.5 µs | 3.4 µs | +14.5% |
| data-grid.extreme/compose/steady | 14.44 ms | 24.67 ms | +29.7% |
| data-grid.extreme/compose/teardown | 1.22 ms | 1.49 ms | -16.2% |
| data-grid.extreme/memory/mounted | 30549 KiB | 30549 KiB | +0.0% |
| data-grid.extreme/memory/teardown | 16 KiB | 16 KiB | +1500.0% |
| data-grid.extreme/plain/burst | 711.67 ms | 738.53 ms | +0.5% |
| data-grid.extreme/plain/cold | 439.45 ms | 476.34 ms | -1.6% |
| data-grid.extreme/plain/settle | 2.3 µs | 2.8 µs | -18.9% |
| data-grid.extreme/plain/steady | 18.66 ms | 25.93 ms | +32.3% |
| data-grid.extreme/plain/teardown | 451.1 µs | 765.8 µs | +11.8% |
| data-grid.large/compose/burst | 131.13 ms | 141.74 ms | -18.4% |
| data-grid.large/compose/cold | 75.30 ms | 81.05 ms | -14.7% |
| data-grid.large/compose/counts | 233.98 ms | 233.98 ms | -7.5% |
| data-grid.large/compose/settle | 2.1 µs | 2.5 µs | -10.2% |
| data-grid.large/compose/steady | 12.30 ms | 18.11 ms | +6.2% |
| data-grid.large/compose/teardown | 524.8 µs | 588.4 µs | -21.4% |
| data-grid.large/memory/mounted | 7144 KiB | 7144 KiB | +0.1% |
| data-grid.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| data-grid.large/plain/burst | 116.14 ms | 118.44 ms | -8.6% |
| data-grid.large/plain/cold | 70.11 ms | 73.70 ms | -8.0% |
| data-grid.large/plain/settle | 2.1 µs | 2.9 µs | -32.6% |
| data-grid.large/plain/steady | 10.05 ms | 13.67 ms | -17.6% |
| data-grid.large/plain/teardown | 224.2 µs | 292.6 µs | +10.3% |
| data-grid.medium/compose/burst | 60.40 ms | 66.13 ms | +15.3% |
| data-grid.medium/compose/cold | 34.77 ms | 35.81 ms | +25.2% |
| data-grid.medium/compose/counts | 120.24 ms | 120.24 ms | +20.9% |
| data-grid.medium/compose/settle | 1.8 µs | 2.4 µs | -12.0% |
| data-grid.medium/compose/steady | 11.56 ms | 14.80 ms | +15.4% |
| data-grid.medium/compose/teardown | 300.0 µs | 336.1 µs | +9.9% |
| data-grid.medium/memory/mounted | 3735 KiB | 3735 KiB | +0.0% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.medium/plain/burst | 52.97 ms | 56.50 ms | +29.0% |
| data-grid.medium/plain/cold | 32.71 ms | 36.28 ms | +26.0% |
| data-grid.medium/plain/settle | 1.9 µs | 2.9 µs | +4.9% |
| data-grid.medium/plain/steady | 6.66 ms | 10.23 ms | -9.1% |
| data-grid.medium/plain/teardown | 101.6 µs | 149.6 µs | +26.8% |
| dense-dashboard.extreme/compose/burst | 12.79 ms | 17.61 ms | -23.6% |
| dense-dashboard.extreme/compose/cold | 438.8 µs | 762.9 µs | -21.1% |
| dense-dashboard.extreme/compose/counts | 16.86 ms | 16.86 ms | -36.0% |
| dense-dashboard.extreme/compose/settle | 1.0 µs | 1.3 µs | -32.7% |
| dense-dashboard.extreme/compose/steady | 728.4 µs | 755.2 µs | -20.4% |
| dense-dashboard.extreme/compose/teardown | 456.2 µs | 514.4 µs | -20.1% |
| dense-dashboard.extreme/memory/mounted | 1346 KiB | 1346 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 5.52 ms | 7.09 ms | -18.8% |
| dense-dashboard.extreme/plain/cold | 167.7 µs | 378.8 µs | -30.3% |
| dense-dashboard.extreme/plain/settle | 0.6 µs | 1.1 µs | -28.7% |
| dense-dashboard.extreme/plain/steady | 113.0 µs | 122.9 µs | -18.6% |
| dense-dashboard.extreme/plain/teardown | 167.5 µs | 313.9 µs | -27.0% |
| dense-dashboard.large/compose/burst | 7.53 ms | 11.32 ms | -14.6% |
| dense-dashboard.large/compose/cold | 354.9 µs | 529.9 µs | +0.8% |
| dense-dashboard.large/compose/counts | 18.20 ms | 18.20 ms | +6.2% |
| dense-dashboard.large/compose/settle | 1.0 µs | 1.2 µs | +0.1% |
| dense-dashboard.large/compose/steady | 914.2 µs | 960.3 µs | -4.9% |
| dense-dashboard.large/compose/teardown | 261.4 µs | 298.3 µs | -13.0% |
| dense-dashboard.large/memory/mounted | 707 KiB | 707 KiB | +0.0% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.large/plain/burst | 2.94 ms | 5.64 ms | -22.2% |
| dense-dashboard.large/plain/cold | 135.8 µs | 231.4 µs | -7.5% |
| dense-dashboard.large/plain/settle | 0.7 µs | 0.9 µs | -23.1% |
| dense-dashboard.large/plain/steady | 136.4 µs | 156.1 µs | -7.1% |
| dense-dashboard.large/plain/teardown | 95.5 µs | 160.5 µs | -9.7% |
| dense-dashboard.medium/compose/burst | 2.97 ms | 4.40 ms | +41.7% |
| dense-dashboard.medium/compose/cold | 197.7 µs | 408.0 µs | +11.6% |
| dense-dashboard.medium/compose/counts | 5.17 ms | 5.17 ms | +27.5% |
| dense-dashboard.medium/compose/settle | 0.7 µs | 0.8 µs | +17.5% |
| dense-dashboard.medium/compose/steady | 893.6 µs | 921.8 µs | +23.0% |
| dense-dashboard.medium/compose/teardown | 117.3 µs | 144.0 µs | +26.4% |
| dense-dashboard.medium/memory/mounted | 346 KiB | 346 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.medium/plain/burst | 1.38 ms | 2.44 ms | +14.7% |
| dense-dashboard.medium/plain/cold | 111.8 µs | 251.3 µs | +56.3% |
| dense-dashboard.medium/plain/settle | 0.5 µs | 0.7 µs | +6.1% |
| dense-dashboard.medium/plain/steady | 134.1 µs | 144.2 µs | +20.0% |
| dense-dashboard.medium/plain/teardown | 43.2 µs | 63.8 µs | +25.0% |
| entities-identity-churn-10.extreme/compose/burst | 29.70 ms | 33.24 ms | -38.1% |
| entities-identity-churn-10.extreme/compose/cold | 16.67 ms | 21.95 ms | -39.8% |
| entities-identity-churn-10.extreme/compose/counts | 123.30 ms | 123.30 ms | -26.3% |
| entities-identity-churn-10.extreme/compose/settle | 1.4 µs | 2.1 µs | -23.9% |
| entities-identity-churn-10.extreme/compose/steady | 39.28 ms | 41.44 ms | -21.7% |
| entities-identity-churn-10.extreme/compose/teardown | 852.8 µs | 1.22 ms | -29.6% |
| entities-identity-churn-10.extreme/memory/mounted | 4620 KiB | 4620 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 10.74 ms | 13.34 ms | -29.4% |
| entities-identity-churn-10.extreme/plain/cold | 6.29 ms | 9.01 ms | -10.7% |
| entities-identity-churn-10.extreme/plain/settle | 1.3 µs | 1.4 µs | -28.9% |
| entities-identity-churn-10.extreme/plain/steady | 25.58 ms | 30.18 ms | -15.6% |
| entities-identity-churn-10.extreme/plain/teardown | 303.5 µs | 405.6 µs | -17.9% |
| entities-identity-churn-10.large/compose/burst | 14.16 ms | 21.62 ms | +12.7% |
| entities-identity-churn-10.large/compose/cold | 9.77 ms | 18.21 ms | -9.4% |
| entities-identity-churn-10.large/compose/counts | 59.24 ms | 59.24 ms | +20.1% |
| entities-identity-churn-10.large/compose/settle | 1.4 µs | 1.9 µs | +12.7% |
| entities-identity-churn-10.large/compose/steady | 16.81 ms | 22.69 ms | +21.8% |
| entities-identity-churn-10.large/compose/teardown | 409.0 µs | 498.9 µs | +19.6% |
| entities-identity-churn-10.large/memory/mounted | 1899 KiB | 1899 KiB | +0.4% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.large/plain/burst | 4.81 ms | 5.87 ms | +11.4% |
| entities-identity-churn-10.large/plain/cold | 3.58 ms | 6.17 ms | +62.6% |
| entities-identity-churn-10.large/plain/settle | 1.0 µs | 1.4 µs | +23.7% |
| entities-identity-churn-10.large/plain/steady | 10.89 ms | 12.43 ms | +26.6% |
| entities-identity-churn-10.large/plain/teardown | 120.8 µs | 200.0 µs | +15.8% |
| entities-identity-churn-10.medium/compose/burst | 7.40 ms | 13.64 ms | +26.8% |
| entities-identity-churn-10.medium/compose/cold | 5.37 ms | 9.44 ms | +22.6% |
| entities-identity-churn-10.medium/compose/counts | 36.84 ms | 36.84 ms | +25.7% |
| entities-identity-churn-10.medium/compose/settle | 1.0 µs | 1.7 µs | -4.8% |
| entities-identity-churn-10.medium/compose/steady | 8.26 ms | 9.54 ms | +25.3% |
| entities-identity-churn-10.medium/compose/teardown | 203.1 µs | 420.0 µs | +13.9% |
| entities-identity-churn-10.medium/memory/mounted | 1032 KiB | 1032 KiB | +0.8% |
| entities-identity-churn-10.medium/memory/teardown | 8 KiB | 8 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 2.60 ms | 3.81 ms | +38.6% |
| entities-identity-churn-10.medium/plain/cold | 1.27 ms | 2.68 ms | +8.4% |
| entities-identity-churn-10.medium/plain/settle | 0.7 µs | 1.0 µs | -4.2% |
| entities-identity-churn-10.medium/plain/steady | 5.08 ms | 5.54 ms | +22.2% |
| entities-identity-churn-10.medium/plain/teardown | 56.4 µs | 95.7 µs | +29.6% |
| entities-identity-churn-50.extreme/compose/burst | 46.20 ms | 60.45 ms | +16.6% |
| entities-identity-churn-50.extreme/compose/cold | 25.27 ms | 53.60 ms | -2.6% |
| entities-identity-churn-50.extreme/compose/counts | 344.16 ms | 344.16 ms | -3.0% |
| entities-identity-churn-50.extreme/compose/settle | 2.1 µs | 2.9 µs | -0.5% |
| entities-identity-churn-50.extreme/compose/steady | 149.02 ms | 173.00 ms | +14.3% |
| entities-identity-churn-50.extreme/compose/teardown | 1.14 ms | 1.68 ms | +0.7% |
| entities-identity-churn-50.extreme/memory/mounted | 4609 KiB | 4609 KiB | -5.0% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.extreme/plain/burst | 17.56 ms | 25.46 ms | +16.7% |
| entities-identity-churn-50.extreme/plain/cold | 12.85 ms | 24.33 ms | +75.6% |
| entities-identity-churn-50.extreme/plain/settle | 1.8 µs | 2.5 µs | -18.6% |
| entities-identity-churn-50.extreme/plain/steady | 67.04 ms | 76.26 ms | +21.8% |
| entities-identity-churn-50.extreme/plain/teardown | 408.0 µs | 790.9 µs | +19.9% |
| entities-identity-churn-50.large/compose/burst | 9.56 ms | 13.43 ms | -36.5% |
| entities-identity-churn-50.large/compose/cold | 6.00 ms | 11.46 ms | -50.3% |
| entities-identity-churn-50.large/compose/counts | 70.80 ms | 70.80 ms | -35.6% |
| entities-identity-churn-50.large/compose/settle | 1.2 µs | 1.3 µs | -27.3% |
| entities-identity-churn-50.large/compose/steady | 35.60 ms | 43.54 ms | -28.1% |
| entities-identity-churn-50.large/compose/teardown | 301.8 µs | 426.7 µs | -28.4% |
| entities-identity-churn-50.large/memory/mounted | 1999 KiB | 1999 KiB | +0.0% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.large/plain/burst | 3.54 ms | 5.85 ms | -35.5% |
| entities-identity-churn-50.large/plain/cold | 1.87 ms | 4.92 ms | -39.3% |
| entities-identity-churn-50.large/plain/settle | 1.1 µs | 1.3 µs | -8.5% |
| entities-identity-churn-50.large/plain/steady | 15.20 ms | 18.44 ms | -31.5% |
| entities-identity-churn-50.large/plain/teardown | 87.8 µs | 182.0 µs | -30.7% |
| entities-identity-churn-50.medium/compose/burst | 8.25 ms | 13.37 ms | -8.3% |
| entities-identity-churn-50.medium/compose/cold | 5.20 ms | 12.90 ms | -5.0% |
| entities-identity-churn-50.medium/compose/counts | 56.72 ms | 56.72 ms | -3.6% |
| entities-identity-churn-50.medium/compose/settle | 1.3 µs | 1.5 µs | -30.2% |
| entities-identity-churn-50.medium/compose/steady | 25.44 ms | 32.60 ms | -3.5% |
| entities-identity-churn-50.medium/compose/teardown | 250.5 µs | 576.7 µs | -9.0% |
| entities-identity-churn-50.medium/memory/mounted | 1114 KiB | 1114 KiB | +0.0% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 2.87 ms | 5.56 ms | -13.2% |
| entities-identity-churn-50.medium/plain/cold | 1.42 ms | 3.39 ms | -2.5% |
| entities-identity-churn-50.medium/plain/settle | 0.8 µs | 1.1 µs | -42.6% |
| entities-identity-churn-50.medium/plain/steady | 11.66 ms | 16.20 ms | +0.4% |
| entities-identity-churn-50.medium/plain/teardown | 68.6 µs | 109.6 µs | -10.7% |
| entities-identity-churn.extreme/compose/burst | 57.30 ms | 71.25 ms | -11.7% |
| entities-identity-churn.extreme/compose/cold | 26.37 ms | 51.43 ms | -1.0% |
| entities-identity-churn.extreme/compose/counts | 246.92 ms | 246.92 ms | -10.5% |
| entities-identity-churn.extreme/compose/settle | 2.4 µs | 13.8 µs | -8.8% |
| entities-identity-churn.extreme/compose/steady | 96.71 ms | 122.59 ms | -11.1% |
| entities-identity-churn.extreme/compose/teardown | 1.32 ms | 2.59 ms | -14.9% |
| entities-identity-churn.extreme/memory/mounted | 4978 KiB | 4978 KiB | -0.2% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.extreme/plain/burst | 18.14 ms | 26.71 ms | -16.5% |
| entities-identity-churn.extreme/plain/cold | 9.61 ms | 15.96 ms | +7.4% |
| entities-identity-churn.extreme/plain/settle | 2.3 µs | 2.7 µs | -1.2% |
| entities-identity-churn.extreme/plain/steady | 46.29 ms | 58.96 ms | -11.5% |
| entities-identity-churn.extreme/plain/teardown | 466.2 µs | 965.3 µs | -1.0% |
| entities-identity-churn.large/compose/burst | 14.63 ms | 19.33 ms | +0.6% |
| entities-identity-churn.large/compose/cold | 10.92 ms | 18.71 ms | +4.5% |
| entities-identity-churn.large/compose/counts | 81.94 ms | 81.94 ms | -2.5% |
| entities-identity-churn.large/compose/settle | 1.2 µs | 1.6 µs | -39.3% |
| entities-identity-churn.large/compose/steady | 29.80 ms | 36.64 ms | +14.4% |
| entities-identity-churn.large/compose/teardown | 366.4 µs | 409.6 µs | -8.1% |
| entities-identity-churn.large/memory/mounted | 1878 KiB | 1878 KiB | +0.0% |
| entities-identity-churn.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.large/plain/burst | 4.73 ms | 11.12 ms | +10.8% |
| entities-identity-churn.large/plain/cold | 3.95 ms | 6.27 ms | +13.9% |
| entities-identity-churn.large/plain/settle | 0.9 µs | 2.6 µs | -38.5% |
| entities-identity-churn.large/plain/steady | 14.35 ms | 18.68 ms | +13.4% |
| entities-identity-churn.large/plain/teardown | 119.7 µs | 190.3 µs | +2.4% |
| entities-identity-churn.medium/compose/burst | 7.01 ms | 9.47 ms | +24.0% |
| entities-identity-churn.medium/compose/cold | 4.62 ms | 8.20 ms | +6.2% |
| entities-identity-churn.medium/compose/counts | 40.01 ms | 40.01 ms | +31.4% |
| entities-identity-churn.medium/compose/settle | 1.2 µs | 1.8 µs | +34.2% |
| entities-identity-churn.medium/compose/steady | 14.00 ms | 18.40 ms | +30.1% |
| entities-identity-churn.medium/compose/teardown | 239.2 µs | 260.7 µs | +35.7% |
| entities-identity-churn.medium/memory/mounted | 1078 KiB | 1078 KiB | -0.7% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.medium/plain/burst | 2.76 ms | 5.71 ms | +36.1% |
| entities-identity-churn.medium/plain/cold | 1.24 ms | 2.43 ms | +13.6% |
| entities-identity-churn.medium/plain/settle | 1.0 µs | 1.2 µs | +26.6% |
| entities-identity-churn.medium/plain/steady | 6.71 ms | 8.89 ms | +23.6% |
| entities-identity-churn.medium/plain/teardown | 60.8 µs | 84.9 µs | +24.2% |
| entities-integrated.extreme/compose/burst | 18.22 ms | 22.36 ms | -7.6% |
| entities-integrated.extreme/compose/cold | 68.77 ms | 112.45 ms | -27.3% |
| entities-integrated.extreme/compose/counts | 235.75 ms | 235.75 ms | -22.8% |
| entities-integrated.extreme/compose/settle | 2.0 µs | 2.5 µs | -21.4% |
| entities-integrated.extreme/compose/steady | 67.83 ms | 77.40 ms | -20.7% |
| entities-integrated.extreme/compose/teardown | 41.87 ms | 49.22 ms | -21.8% |
| entities-integrated.extreme/memory/mounted | 43834 KiB | 43834 KiB | +0.0% |
| entities-integrated.extreme/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| entities-integrated.extreme/plain/burst | 5.91 ms | 9.48 ms | -16.5% |
| entities-integrated.extreme/plain/cold | 17.93 ms | 35.53 ms | -39.8% |
| entities-integrated.extreme/plain/settle | 1.5 µs | 2.7 µs | -15.8% |
| entities-integrated.extreme/plain/steady | 21.87 ms | 32.29 ms | -12.3% |
| entities-integrated.extreme/plain/teardown | 19.99 ms | 22.03 ms | -19.8% |
| entities-integrated.large/compose/burst | 10.26 ms | 12.60 ms | +6.8% |
| entities-integrated.large/compose/cold | 45.58 ms | 59.48 ms | +6.9% |
| entities-integrated.large/compose/counts | 177.75 ms | 177.75 ms | -0.6% |
| entities-integrated.large/compose/settle | 2.1 µs | 2.2 µs | -1.9% |
| entities-integrated.large/compose/steady | 56.32 ms | 64.54 ms | +6.4% |
| entities-integrated.large/compose/teardown | 18.01 ms | 19.03 ms | -0.7% |
| entities-integrated.large/memory/mounted | 18077 KiB | 18077 KiB | -0.0% |
| entities-integrated.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.large/plain/burst | 3.25 ms | 6.07 ms | -0.6% |
| entities-integrated.large/plain/cold | 10.05 ms | 22.27 ms | -13.1% |
| entities-integrated.large/plain/settle | 1.4 µs | 2.0 µs | -23.3% |
| entities-integrated.large/plain/steady | 14.16 ms | 28.66 ms | -2.9% |
| entities-integrated.large/plain/teardown | 6.41 ms | 7.45 ms | -11.1% |
| entities-integrated.medium/compose/burst | 6.83 ms | 12.39 ms | +21.9% |
| entities-integrated.medium/compose/cold | 19.25 ms | 26.37 ms | +3.0% |
| entities-integrated.medium/compose/counts | 84.28 ms | 84.28 ms | +5.6% |
| entities-integrated.medium/compose/settle | 1.3 µs | 3.5 µs | -28.5% |
| entities-integrated.medium/compose/steady | 34.29 ms | 38.82 ms | +31.5% |
| entities-integrated.medium/compose/teardown | 5.70 ms | 9.61 ms | -11.5% |
| entities-integrated.medium/memory/mounted | 9843 KiB | 9843 KiB | +0.0% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.medium/plain/burst | 2.12 ms | 3.01 ms | +15.3% |
| entities-integrated.medium/plain/cold | 5.25 ms | 13.79 ms | +11.4% |
| entities-integrated.medium/plain/settle | 0.8 µs | 1.3 µs | -25.8% |
| entities-integrated.medium/plain/steady | 11.02 ms | 15.32 ms | +14.7% |
| entities-integrated.medium/plain/teardown | 1.89 ms | 2.41 ms | -22.9% |
| entities-relevance-saturated.extreme/compose/burst | 67.58 ms | 91.40 ms | -5.3% |
| entities-relevance-saturated.extreme/compose/cold | 26.17 ms | 60.59 ms | +5.3% |
| entities-relevance-saturated.extreme/compose/counts | 212.86 ms | 212.86 ms | +9.4% |
| entities-relevance-saturated.extreme/compose/settle | 2.4 µs | 2.7 µs | -4.0% |
| entities-relevance-saturated.extreme/compose/steady | 49.64 ms | 82.75 ms | +10.1% |
| entities-relevance-saturated.extreme/compose/teardown | 13.95 ms | 14.85 ms | +13.6% |
| entities-relevance-saturated.extreme/memory/mounted | 13159 KiB | 13159 KiB | -0.2% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 16.97 ms | 28.95 ms | -3.0% |
| entities-relevance-saturated.extreme/plain/cold | 9.18 ms | 23.15 ms | +12.4% |
| entities-relevance-saturated.extreme/plain/settle | 2.1 µs | 2.6 µs | -7.9% |
| entities-relevance-saturated.extreme/plain/steady | 99.65 ms | 119.20 ms | +23.2% |
| entities-relevance-saturated.extreme/plain/teardown | 3.72 ms | 4.36 ms | +9.3% |
| entities-relevance-saturated.large/compose/burst | 27.21 ms | 38.81 ms | +4.3% |
| entities-relevance-saturated.large/compose/cold | 9.99 ms | 14.30 ms | +6.8% |
| entities-relevance-saturated.large/compose/counts | 91.77 ms | 91.77 ms | +11.0% |
| entities-relevance-saturated.large/compose/settle | 1.6 µs | 1.9 µs | -18.4% |
| entities-relevance-saturated.large/compose/steady | 15.85 ms | 28.30 ms | +9.6% |
| entities-relevance-saturated.large/compose/teardown | 3.32 ms | 3.46 ms | +8.2% |
| entities-relevance-saturated.large/memory/mounted | 5289 KiB | 5289 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.large/plain/burst | 6.07 ms | 12.26 ms | +0.5% |
| entities-relevance-saturated.large/plain/cold | 3.44 ms | 6.21 ms | -20.5% |
| entities-relevance-saturated.large/plain/settle | 1.6 µs | 2.1 µs | +27.4% |
| entities-relevance-saturated.large/plain/steady | 35.99 ms | 47.65 ms | +27.6% |
| entities-relevance-saturated.large/plain/teardown | 1.04 ms | 1.55 ms | -2.8% |
| entities-relevance-saturated.medium/compose/burst | 7.73 ms | 10.57 ms | -30.4% |
| entities-relevance-saturated.medium/compose/cold | 3.18 ms | 5.90 ms | -45.9% |
| entities-relevance-saturated.medium/compose/counts | 22.79 ms | 22.79 ms | -35.1% |
| entities-relevance-saturated.medium/compose/settle | 1.1 µs | 1.2 µs | -5.2% |
| entities-relevance-saturated.medium/compose/steady | 6.11 ms | 7.44 ms | -19.7% |
| entities-relevance-saturated.medium/compose/teardown | 826.3 µs | 916.4 µs | -24.7% |
| entities-relevance-saturated.medium/memory/mounted | 2636 KiB | 2636 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-relevance-saturated.medium/plain/burst | 1.74 ms | 2.89 ms | -38.5% |
| entities-relevance-saturated.medium/plain/cold | 1.42 ms | 3.56 ms | -19.8% |
| entities-relevance-saturated.medium/plain/settle | 1.1 µs | 1.2 µs | +41.7% |
| entities-relevance-saturated.medium/plain/steady | 10.75 ms | 12.30 ms | -39.9% |
| entities-relevance-saturated.medium/plain/teardown | 268.8 µs | 445.2 µs | -44.1% |
| entities-relevance-sweep.extreme/compose/burst | 81.80 ms | 104.89 ms | -37.8% |
| entities-relevance-sweep.extreme/compose/cold | 16.49 ms | 26.10 ms | -47.2% |
| entities-relevance-sweep.extreme/compose/counts | 235.84 ms | 235.84 ms | -36.2% |
| entities-relevance-sweep.extreme/compose/settle | 1.5 µs | 1.9 µs | -28.7% |
| entities-relevance-sweep.extreme/compose/steady | 88.02 ms | 107.61 ms | -31.7% |
| entities-relevance-sweep.extreme/compose/teardown | 9.86 ms | 11.38 ms | -25.4% |
| entities-relevance-sweep.extreme/memory/mounted | 13203 KiB | 13203 KiB | +0.0% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.extreme/plain/burst | 23.09 ms | 34.27 ms | -40.2% |
| entities-relevance-sweep.extreme/plain/cold | 6.44 ms | 13.76 ms | -30.8% |
| entities-relevance-sweep.extreme/plain/settle | 1.5 µs | 1.7 µs | -29.8% |
| entities-relevance-sweep.extreme/plain/steady | 24.50 ms | 35.86 ms | -18.6% |
| entities-relevance-sweep.extreme/plain/teardown | 1.89 ms | 2.27 ms | -44.6% |
| entities-relevance-sweep.large/compose/burst | 43.35 ms | 49.57 ms | +12.5% |
| entities-relevance-sweep.large/compose/cold | 10.81 ms | 20.85 ms | +23.7% |
| entities-relevance-sweep.large/compose/counts | 131.71 ms | 131.71 ms | +20.9% |
| entities-relevance-sweep.large/compose/settle | 1.8 µs | 2.5 µs | -2.8% |
| entities-relevance-sweep.large/compose/steady | 42.24 ms | 55.27 ms | +16.2% |
| entities-relevance-sweep.large/compose/teardown | 3.43 ms | 4.62 ms | +11.2% |
| entities-relevance-sweep.large/memory/mounted | 5313 KiB | 5313 KiB | +0.3% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.large/plain/burst | 11.53 ms | 16.33 ms | +33.2% |
| entities-relevance-sweep.large/plain/cold | 3.72 ms | 11.67 ms | +3.1% |
| entities-relevance-sweep.large/plain/settle | 1.5 µs | 2.1 µs | +10.1% |
| entities-relevance-sweep.large/plain/steady | 11.67 ms | 22.90 ms | +33.0% |
| entities-relevance-sweep.large/plain/teardown | 1.07 ms | 1.38 ms | -0.6% |
| entities-relevance-sweep.medium/compose/burst | 16.11 ms | 18.32 ms | -13.9% |
| entities-relevance-sweep.medium/compose/cold | 3.58 ms | 6.63 ms | -41.6% |
| entities-relevance-sweep.medium/compose/counts | 51.00 ms | 51.00 ms | -17.1% |
| entities-relevance-sweep.medium/compose/settle | 1.3 µs | 1.6 µs | -17.7% |
| entities-relevance-sweep.medium/compose/steady | 14.10 ms | 20.60 ms | -20.7% |
| entities-relevance-sweep.medium/compose/teardown | 998.7 µs | 1.53 ms | -9.0% |
| entities-relevance-sweep.medium/memory/mounted | 2644 KiB | 2644 KiB | -0.0% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.medium/plain/burst | 4.37 ms | 6.59 ms | -7.7% |
| entities-relevance-sweep.medium/plain/cold | 1.09 ms | 2.33 ms | -49.3% |
| entities-relevance-sweep.medium/plain/settle | 1.2 µs | 1.6 µs | +5.2% |
| entities-relevance-sweep.medium/plain/steady | 3.61 ms | 5.76 ms | -10.9% |
| entities-relevance-sweep.medium/plain/teardown | 300.2 µs | 554.3 µs | -16.4% |
| entity-labels-sparse.extreme/compose/burst | 34.50 ms | 46.29 ms | -1.0% |
| entity-labels-sparse.extreme/compose/cold | 26.92 ms | 34.52 ms | +10.3% |
| entity-labels-sparse.extreme/compose/counts | 109.31 ms | 109.31 ms | +2.1% |
| entity-labels-sparse.extreme/compose/settle | 1.8 µs | 2.4 µs | -29.5% |
| entity-labels-sparse.extreme/compose/steady | 4.27 ms | 5.01 ms | -6.5% |
| entity-labels-sparse.extreme/compose/teardown | 13.03 ms | 14.85 ms | -16.0% |
| entity-labels-sparse.extreme/memory/mounted | 12980 KiB | 12980 KiB | +0.1% |
| entity-labels-sparse.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entity-labels-sparse.extreme/plain/burst | 10.03 ms | 13.50 ms | +7.1% |
| entity-labels-sparse.extreme/plain/cold | 8.05 ms | 13.23 ms | -32.1% |
| entity-labels-sparse.extreme/plain/settle | 0.9 µs | 1.5 µs | -34.7% |
| entity-labels-sparse.extreme/plain/steady | 908.0 µs | 997.7 µs | -3.3% |
| entity-labels-sparse.extreme/plain/teardown | 5.85 ms | 6.22 ms | -11.3% |
| entity-labels-sparse.large/compose/burst | 13.10 ms | 19.92 ms | -7.9% |
| entity-labels-sparse.large/compose/cold | 13.76 ms | 16.26 ms | -1.8% |
| entity-labels-sparse.large/compose/counts | 44.78 ms | 44.78 ms | -5.5% |
| entity-labels-sparse.large/compose/settle | 1.3 µs | 2.4 µs | -15.2% |
| entity-labels-sparse.large/compose/steady | 1.87 ms | 2.04 ms | -6.9% |
| entity-labels-sparse.large/compose/teardown | 4.48 ms | 4.83 ms | -9.2% |
| entity-labels-sparse.large/memory/mounted | 6744 KiB | 6744 KiB | +0.0% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.large/plain/burst | 4.93 ms | 7.13 ms | -4.8% |
| entity-labels-sparse.large/plain/cold | 3.96 ms | 7.19 ms | -23.3% |
| entity-labels-sparse.large/plain/settle | 0.9 µs | 1.1 µs | -20.8% |
| entity-labels-sparse.large/plain/steady | 455.0 µs | 504.3 µs | -4.3% |
| entity-labels-sparse.large/plain/teardown | 1.90 ms | 2.14 ms | -13.8% |
| entity-labels-sparse.medium/compose/burst | 4.37 ms | 5.77 ms | -19.4% |
| entity-labels-sparse.medium/compose/cold | 3.85 ms | 7.93 ms | -11.7% |
| entity-labels-sparse.medium/compose/counts | 15.04 ms | 15.04 ms | -20.8% |
| entity-labels-sparse.medium/compose/settle | 0.7 µs | 1.6 µs | -43.5% |
| entity-labels-sparse.medium/compose/steady | 732.0 µs | 1.34 ms | -18.6% |
| entity-labels-sparse.medium/compose/teardown | 1.20 ms | 1.59 ms | -18.1% |
| entity-labels-sparse.medium/memory/mounted | 2978 KiB | 2978 KiB | +0.0% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.medium/plain/burst | 1.78 ms | 2.63 ms | +12.5% |
| entity-labels-sparse.medium/plain/cold | 1.41 ms | 3.39 ms | -33.4% |
| entity-labels-sparse.medium/plain/settle | 0.6 µs | 0.9 µs | +1.7% |
| entity-labels-sparse.medium/plain/steady | 171.4 µs | 260.4 µs | -20.6% |
| entity-labels-sparse.medium/plain/teardown | 486.6 µs | 809.7 µs | -9.9% |
| entity-labels.extreme/compose/burst | 24.35 ms | 26.39 ms | -17.0% |
| entity-labels.extreme/compose/cold | 16.00 ms | 20.53 ms | -29.1% |
| entity-labels.extreme/compose/counts | 95.56 ms | 95.56 ms | -12.1% |
| entity-labels.extreme/compose/settle | 1.6 µs | 3.2 µs | -15.9% |
| entity-labels.extreme/compose/steady | 18.35 ms | 23.73 ms | -15.8% |
| entity-labels.extreme/compose/teardown | 10.24 ms | 10.79 ms | -21.4% |
| entity-labels.extreme/memory/mounted | 13492 KiB | 13492 KiB | +0.0% |
| entity-labels.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entity-labels.extreme/plain/burst | 7.24 ms | 9.66 ms | -13.1% |
| entity-labels.extreme/plain/cold | 4.78 ms | 8.90 ms | -43.7% |
| entity-labels.extreme/plain/settle | 1.1 µs | 1.3 µs | -17.8% |
| entity-labels.extreme/plain/steady | 704.5 µs | 866.2 µs | -24.8% |
| entity-labels.extreme/plain/teardown | 5.17 ms | 6.34 ms | -18.3% |
| entity-labels.large/compose/burst | 16.39 ms | 22.75 ms | +7.4% |
| entity-labels.large/compose/cold | 14.16 ms | 19.69 ms | -5.7% |
| entity-labels.large/compose/counts | 74.28 ms | 74.28 ms | +15.6% |
| entity-labels.large/compose/settle | 1.9 µs | 2.2 µs | +5.6% |
| entity-labels.large/compose/steady | 17.04 ms | 25.26 ms | +14.7% |
| entity-labels.large/compose/teardown | 5.03 ms | 5.63 ms | -3.8% |
| entity-labels.large/memory/mounted | 7014 KiB | 7014 KiB | +0.0% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.large/plain/burst | 3.82 ms | 6.59 ms | -8.2% |
| entity-labels.large/plain/cold | 5.13 ms | 7.90 ms | +8.8% |
| entity-labels.large/plain/settle | 0.8 µs | 3.7 µs | -5.5% |
| entity-labels.large/plain/steady | 468.3 µs | 535.7 µs | +4.0% |
| entity-labels.large/plain/teardown | 1.85 ms | 2.54 ms | -9.3% |
| entity-labels.medium/compose/burst | 3.61 ms | 4.89 ms | -17.9% |
| entity-labels.medium/compose/cold | 3.80 ms | 4.74 ms | -12.5% |
| entity-labels.medium/compose/counts | 16.21 ms | 16.21 ms | -21.7% |
| entity-labels.medium/compose/settle | 1.1 µs | 16.4 µs | -9.3% |
| entity-labels.medium/compose/steady | 3.46 ms | 4.39 ms | -23.2% |
| entity-labels.medium/compose/teardown | 1.07 ms | 1.37 ms | -20.8% |
| entity-labels.medium/memory/mounted | 3124 KiB | 3124 KiB | +0.3% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.02 ms | 1.68 ms | -20.6% |
| entity-labels.medium/plain/cold | 1.15 ms | 3.09 ms | -42.5% |
| entity-labels.medium/plain/settle | 0.9 µs | 16.3 µs | -4.2% |
| entity-labels.medium/plain/steady | 149.8 µs | 186.5 µs | -27.2% |
| entity-labels.medium/plain/teardown | 420.8 µs | 577.0 µs | -17.1% |
| events/compose | 11.76 ms | 16.45 ms | +2.8% |
| events/memory/mounted | 1 KiB | 1 KiB | — |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 10.90 ms | 11.68 ms | +20.4% |
| inspector.extreme/compose/burst | 8.98 ms | 9.69 ms | +27.8% |
| inspector.extreme/compose/cold | 20.86 ms | 28.38 ms | +10.2% |
| inspector.extreme/compose/counts | 36.22 ms | 36.22 ms | +20.1% |
| inspector.extreme/compose/settle | 1.2 µs | 1.6 µs | +15.4% |
| inspector.extreme/compose/steady | 232.7 µs | 320.3 µs | +21.0% |
| inspector.extreme/compose/teardown | 2.63 ms | 3.33 ms | +20.3% |
| inspector.extreme/memory/mounted | 18497 KiB | 18497 KiB | +0.0% |
| inspector.extreme/memory/teardown | 8 KiB | 8 KiB | -50.0% |
| inspector.extreme/plain/burst | 1.71 ms | 2.11 ms | +30.0% |
| inspector.extreme/plain/cold | 7.61 ms | 11.91 ms | +4.6% |
| inspector.extreme/plain/settle | 0.7 µs | 1.1 µs | +14.7% |
| inspector.extreme/plain/steady | 70.7 µs | 88.3 µs | +22.4% |
| inspector.extreme/plain/teardown | 5.89 ms | 7.19 ms | +27.5% |
| inspector.large/compose/burst | 2.20 ms | 3.52 ms | -46.3% |
| inspector.large/compose/cold | 4.58 ms | 7.71 ms | -44.2% |
| inspector.large/compose/counts | 12.31 ms | 12.31 ms | -28.0% |
| inspector.large/compose/settle | 1.2 µs | 1.2 µs | +66.9% |
| inspector.large/compose/steady | 129.9 µs | 142.4 µs | -33.6% |
| inspector.large/compose/teardown | 832.6 µs | 1.31 ms | -24.0% |
| inspector.large/memory/mounted | 6590 KiB | 6590 KiB | +0.1% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 453.7 µs | 551.8 µs | -41.6% |
| inspector.large/plain/cold | 2.01 ms | 3.49 ms | -23.8% |
| inspector.large/plain/settle | 0.5 µs | 0.6 µs | -14.9% |
| inspector.large/plain/steady | 52.4 µs | 63.8 µs | -21.2% |
| inspector.large/plain/teardown | 1.33 ms | 1.51 ms | -16.7% |
| inspector.medium/compose/burst | 1.15 ms | 1.37 ms | -21.8% |
| inspector.medium/compose/cold | 2.20 ms | 3.76 ms | -3.7% |
| inspector.medium/compose/counts | 4.01 ms | 4.01 ms | -15.5% |
| inspector.medium/compose/settle | 0.6 µs | 0.8 µs | -7.7% |
| inspector.medium/compose/steady | 169.3 µs | 204.9 µs | -13.4% |
| inspector.medium/compose/teardown | 379.3 µs | 545.6 µs | -7.4% |
| inspector.medium/memory/mounted | 1880 KiB | 1880 KiB | -0.4% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 189.2 µs | 222.5 µs | -22.2% |
| inspector.medium/plain/cold | 1.04 ms | 2.53 ms | -9.7% |
| inspector.medium/plain/settle | 0.4 µs | 0.7 µs | -23.4% |
| inspector.medium/plain/steady | 51.8 µs | 71.7 µs | -19.2% |
| inspector.medium/plain/teardown | 305.9 µs | 441.8 µs | -13.7% |
| keyed-append/compose | 1.25 ms | 1.38 ms | +6.9% |
| keyed-append/memory/mounted | 2438 KiB | 2438 KiB | +0.3% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-append/plain | 1.49 ms | 1.73 ms | -5.8% |
| keyed-insert/compose | 2.76 ms | 2.87 ms | +23.6% |
| keyed-insert/memory/mounted | 2442 KiB | 2442 KiB | +0.3% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-insert/plain | 1.71 ms | 2.18 ms | +19.7% |
| keyed-prepend/compose | 4.20 ms | 5.05 ms | +24.0% |
| keyed-prepend/memory/mounted | 2438 KiB | 2438 KiB | +0.0% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-prepend/plain | 1.91 ms | 2.09 ms | +32.0% |
| keyed-remove/compose | 1.60 ms | 1.80 ms | -39.6% |
| keyed-remove/memory/mounted | 2445 KiB | 2445 KiB | +0.0% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-remove/plain | 1.17 ms | 1.48 ms | -28.5% |
| keyed-replace/compose | 55.27 ms | 62.35 ms | -6.3% |
| keyed-replace/memory/mounted | 2481 KiB | 2481 KiB | +0.0% |
| keyed-replace/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| keyed-replace/plain | 33.07 ms | 44.67 ms | +0.9% |
| keyed-reverse/compose | 3.00 ms | 3.21 ms | +29.9% |
| keyed-reverse/memory/mounted | 2441 KiB | 2441 KiB | +0.3% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 1.41 ms | 1.46 ms | +30.5% |
| keyed-rotate/compose | 3.08 ms | 3.50 ms | +0.2% |
| keyed-rotate/memory/mounted | 2441 KiB | 2441 KiB | +0.7% |
| keyed-rotate/memory/teardown | 8 KiB | 8 KiB | — |
| keyed-rotate/plain | 1.50 ms | 1.69 ms | +1.0% |
| keyed-shuffle/compose | 2.49 ms | 2.65 ms | -21.0% |
| keyed-shuffle/memory/mounted | 2433 KiB | 2433 KiB | +0.0% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.15 ms | 1.22 ms | -23.1% |
| mount-cycles/compose | 23.93 ms | 24.89 ms | -1.4% |
| mount-cycles/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| mount-cycles/plain | 17.84 ms | 18.88 ms | -12.5% |
| mount-dispose/compose | 5.76 ms | 8.49 ms | -30.8% |
| mount-dispose/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 5.28 ms | 5.70 ms | -34.1% |
| ordered-window-scroll/compose | 154.5 µs | 162.0 µs | -33.9% |
| ordered-window-scroll/memory/mounted | 1199 KiB | 1199 KiB | +0.1% |
| ordered-window-scroll/memory/teardown | 1 KiB | 1 KiB | — |
| projection-keyed-append-500/compose | 8.40 ms | 10.01 ms | -40.2% |
| projection-keyed-append-500/memory/mounted | 3410 KiB | 3410 KiB | -0.2% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/plain | 2.11 ms | 2.49 ms | -23.4% |
| projection-observe-100/compose | 833.8 µs | 1.37 ms | -32.6% |
| projection-observe-100/memory/mounted | 66 KiB | 66 KiB | -19.5% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-selection-500/compose | 814.1 µs | 870.2 µs | -22.7% |
| projection-selection-500/memory/mounted | 4342 KiB | 4342 KiB | +0.0% |
| projection-selection-500/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| projection-selection-500/plain | 122.3 µs | 138.9 µs | -20.0% |
| scene-2d.extreme/compose/burst | 17.82 ms | 29.59 ms | -17.6% |
| scene-2d.extreme/compose/cold | 7.20 ms | 14.49 ms | -36.1% |
| scene-2d.extreme/compose/counts | 150.16 ms | 150.16 ms | -16.0% |
| scene-2d.extreme/compose/settle | 1.5 µs | 1.8 µs | -32.6% |
| scene-2d.extreme/compose/steady | 57.75 ms | 70.75 ms | -26.5% |
| scene-2d.extreme/compose/teardown | 945.1 µs | 1.16 ms | -7.1% |
| scene-2d.extreme/memory/mounted | 10299 KiB | 10299 KiB | +0.0% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.extreme/plain/burst | 5.47 ms | 10.16 ms | -29.7% |
| scene-2d.extreme/plain/cold | 969.5 µs | 2.49 ms | -28.5% |
| scene-2d.extreme/plain/settle | 1.1 µs | 1.3 µs | -30.4% |
| scene-2d.extreme/plain/steady | 33.50 ms | 39.25 ms | -21.0% |
| scene-2d.extreme/plain/teardown | 375.7 µs | 492.2 µs | -21.0% |
| scene-2d.large/compose/burst | 15.28 ms | 20.53 ms | -36.1% |
| scene-2d.large/compose/cold | 4.23 ms | 5.44 ms | -40.3% |
| scene-2d.large/compose/counts | 118.59 ms | 118.59 ms | -37.4% |
| scene-2d.large/compose/settle | 1.3 µs | 1.3 µs | -15.1% |
| scene-2d.large/compose/steady | 57.22 ms | 62.41 ms | -36.7% |
| scene-2d.large/compose/teardown | 679.0 µs | 833.2 µs | -41.2% |
| scene-2d.large/memory/mounted | 4330 KiB | 4330 KiB | +0.2% |
| scene-2d.large/memory/teardown | 1 KiB | 1 KiB | — |
| scene-2d.large/plain/burst | 6.34 ms | 8.00 ms | -27.6% |
| scene-2d.large/plain/cold | 904.1 µs | 1.56 ms | -62.8% |
| scene-2d.large/plain/settle | 1.1 µs | 1.2 µs | -7.8% |
| scene-2d.large/plain/steady | 33.87 ms | 35.39 ms | -35.2% |
| scene-2d.large/plain/teardown | 317.8 µs | 403.7 µs | -39.2% |
| scene-2d.medium/compose/burst | 12.06 ms | 16.01 ms | -33.8% |
| scene-2d.medium/compose/cold | 3.62 ms | 3.90 ms | +4.3% |
| scene-2d.medium/compose/counts | 101.51 ms | 101.51 ms | -16.1% |
| scene-2d.medium/compose/settle | 1.3 µs | 1.6 µs | -18.9% |
| scene-2d.medium/compose/steady | 42.68 ms | 46.46 ms | -18.6% |
| scene-2d.medium/compose/teardown | 667.7 µs | 848.4 µs | -15.1% |
| scene-2d.medium/memory/mounted | 2423 KiB | 2423 KiB | +0.3% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 5.33 ms | 6.10 ms | +4.3% |
| scene-2d.medium/plain/cold | 916.7 µs | 1.76 ms | -25.7% |
| scene-2d.medium/plain/settle | 1.1 µs | 1.3 µs | -26.4% |
| scene-2d.medium/plain/steady | 26.11 ms | 28.69 ms | -23.9% |
| scene-2d.medium/plain/teardown | 295.3 µs | 457.0 µs | -27.3% |
| scene-3d/compose | 5.00 ms | 5.75 ms | -5.6% |
| scene-3d/memory/mounted | 1390 KiB | 1390 KiB | +1.2% |
| scene-3d/memory/teardown | 8 KiB | 8 KiB | — |
| scene-3d/plain | 2.28 ms | 2.95 ms | -21.6% |
| session-cycle.extreme/compose/burst | 93.18 ms | 148.61 ms | -23.3% |
| session-cycle.extreme/compose/cold | 4.0 µs | 5.3 µs | -25.9% |
| session-cycle.extreme/compose/counts | 234.61 ms | 234.61 ms | -30.3% |
| session-cycle.extreme/compose/settle | 2.3 µs | 2.9 µs | -10.4% |
| session-cycle.extreme/compose/steady | 161.93 ms | 220.22 ms | -8.4% |
| session-cycle.extreme/compose/teardown | 2.0 µs | 2.4 µs | -24.7% |
| session-cycle.extreme/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| session-cycle.extreme/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| session-cycle.extreme/plain/burst | 116.54 ms | 134.33 ms | +10.4% |
| session-cycle.extreme/plain/cold | 4.3 µs | 8.1 µs | -11.4% |
| session-cycle.extreme/plain/settle | 2.6 µs | 3.2 µs | +2.6% |
| session-cycle.extreme/plain/steady | 141.33 ms | 236.76 ms | -26.8% |
| session-cycle.extreme/plain/teardown | 2.4 µs | 3.1 µs | +3.8% |
| session-cycle.large/compose/burst | 27.50 ms | 44.98 ms | -22.2% |
| session-cycle.large/compose/cold | 3.0 µs | 4.7 µs | -30.3% |
| session-cycle.large/compose/counts | 93.31 ms | 93.31 ms | -14.1% |
| session-cycle.large/compose/settle | 1.5 µs | 2.1 µs | -28.3% |
| session-cycle.large/compose/steady | 56.67 ms | 70.26 ms | -18.8% |
| session-cycle.large/compose/teardown | 1.5 µs | 2.5 µs | -33.3% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | -80.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 38.30 ms | 53.05 ms | -4.3% |
| session-cycle.large/plain/cold | 3.6 µs | 20.9 µs | -17.7% |
| session-cycle.large/plain/settle | 1.7 µs | 2.1 µs | -15.0% |
| session-cycle.large/plain/steady | 51.05 ms | 81.37 ms | -18.5% |
| session-cycle.large/plain/teardown | 2.0 µs | 2.4 µs | -4.5% |
| session-cycle.medium/compose/burst | 9.80 ms | 13.35 ms | -36.9% |
| session-cycle.medium/compose/cold | 2.1 µs | 2.9 µs | -44.7% |
| session-cycle.medium/compose/counts | 27.28 ms | 27.28 ms | -34.2% |
| session-cycle.medium/compose/settle | 1.0 µs | 1.5 µs | -25.8% |
| session-cycle.medium/compose/steady | 11.23 ms | 18.09 ms | -45.6% |
| session-cycle.medium/compose/teardown | 1.1 µs | 1.4 µs | -19.9% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | — |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 4.88 ms | 8.58 ms | -47.7% |
| session-cycle.medium/plain/cold | 1.8 µs | 2.9 µs | -47.6% |
| session-cycle.medium/plain/settle | 1.0 µs | 1.2 µs | -14.7% |
| session-cycle.medium/plain/steady | 10.76 ms | 12.55 ms | -36.2% |
| session-cycle.medium/plain/teardown | 1.0 µs | 20.8 µs | -24.8% |
| spatial-scene.extreme/compose/burst | 130.26 ms | 147.20 ms | -3.1% |
| spatial-scene.extreme/compose/cold | 10.36 ms | 23.66 ms | +0.6% |
| spatial-scene.extreme/compose/counts | 250.10 ms | 250.10 ms | +6.2% |
| spatial-scene.extreme/compose/settle | 1.9 µs | 2.9 µs | -28.4% |
| spatial-scene.extreme/compose/steady | 59.97 ms | 64.65 ms | +6.5% |
| spatial-scene.extreme/compose/teardown | 3.72 ms | 4.58 ms | -3.8% |
| spatial-scene.extreme/memory/mounted | 6212 KiB | 6212 KiB | +2.4% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.extreme/plain/burst | 54.16 ms | 62.67 ms | -10.7% |
| spatial-scene.extreme/plain/cold | 3.35 ms | 6.61 ms | -5.4% |
| spatial-scene.extreme/plain/settle | 2.3 µs | 2.5 µs | -7.2% |
| spatial-scene.extreme/plain/steady | 80.27 ms | 95.72 ms | -0.7% |
| spatial-scene.extreme/plain/teardown | 1.44 ms | 2.67 ms | -0.7% |
| spatial-scene.large/compose/burst | 20.71 ms | 23.89 ms | -44.6% |
| spatial-scene.large/compose/cold | 1.93 ms | 2.84 ms | -40.6% |
| spatial-scene.large/compose/counts | 42.22 ms | 42.22 ms | -44.3% |
| spatial-scene.large/compose/settle | 1.1 µs | 1.3 µs | -19.0% |
| spatial-scene.large/compose/steady | 12.51 ms | 13.38 ms | -37.0% |
| spatial-scene.large/compose/teardown | 547.8 µs | 658.5 µs | -32.3% |
| spatial-scene.large/memory/mounted | 1905 KiB | 1905 KiB | +0.4% |
| spatial-scene.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| spatial-scene.large/plain/burst | 9.19 ms | 10.26 ms | -23.2% |
| spatial-scene.large/plain/cold | 636.3 µs | 1.27 ms | -49.8% |
| spatial-scene.large/plain/settle | 1.2 µs | 1.2 µs | +0.3% |
| spatial-scene.large/plain/steady | 16.47 ms | 17.30 ms | -33.4% |
| spatial-scene.large/plain/teardown | 218.7 µs | 416.7 µs | -27.6% |
| spatial-scene.medium/compose/burst | 11.57 ms | 13.21 ms | +6.7% |
| spatial-scene.medium/compose/cold | 1.16 ms | 2.60 ms | +11.0% |
| spatial-scene.medium/compose/counts | 31.18 ms | 31.18 ms | +27.4% |
| spatial-scene.medium/compose/settle | 0.8 µs | 1.1 µs | -43.4% |
| spatial-scene.medium/compose/steady | 9.96 ms | 10.77 ms | +37.7% |
| spatial-scene.medium/compose/teardown | 275.9 µs | 367.4 µs | +4.0% |
| spatial-scene.medium/memory/mounted | 756 KiB | 756 KiB | +1.1% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 4.23 ms | 4.73 ms | -4.6% |
| spatial-scene.medium/plain/cold | 390.8 µs | 1.29 ms | +2.1% |
| spatial-scene.medium/plain/settle | 0.6 µs | 0.9 µs | -51.9% |
| spatial-scene.medium/plain/steady | 9.14 ms | 10.22 ms | +25.4% |
| spatial-scene.medium/plain/teardown | 112.3 µs | 123.1 µs | +29.5% |
| status-panel/compose | 625.2 µs | 666.3 µs | +17.4% |
| status-panel/memory/mounted | 44 KiB | 44 KiB | +0.0% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 245.1 µs | 396.5 µs | -7.9% |
| unwind/compose | 3.52 ms | 4.23 ms | -18.3% |
| unwind/memory/mounted | 1 KiB | 1 KiB | — |
| unwind/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| unwind/plain | 2.17 ms | 3.03 ms | -28.4% |
| update-batched/compose | 1.58 ms | 1.65 ms | -19.8% |
| update-batched/memory/mounted | 1991 KiB | 1991 KiB | +0.0% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 573.2 µs | 593.3 µs | -22.1% |
| update-fanout/compose | 1.12 ms | 1.18 ms | -31.5% |
| update-fanout/memory/mounted | 1934 KiB | 1934 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 673.2 µs | 709.8 µs | -34.5% |
| update-leaf/compose | 42.4 µs | 52.7 µs | +24.7% |
| update-leaf/memory/mounted | 2963 KiB | 2963 KiB | +0.0% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | — |
| update-leaf/plain | 18.6 µs | 28.4 µs | +32.7% |
| update-repeated/compose | 172.8 µs | 187.0 µs | -19.1% |
| update-repeated/memory/mounted | 18 KiB | 18 KiB | +0.0% |
| update-repeated/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-repeated/plain | 28.0 µs | 28.7 µs | -21.1% |
| virtual-filtered-list.extreme/compose/burst | 677.05 ms | 696.63 ms | -19.5% |
| virtual-filtered-list.extreme/compose/cold | 409.42 ms | 461.13 ms | -20.7% |
| virtual-filtered-list.extreme/compose/counts | 1109.46 ms | 1109.46 ms | -19.8% |
| virtual-filtered-list.extreme/compose/settle | 2.5 µs | 3.0 µs | -1.2% |
| virtual-filtered-list.extreme/compose/steady | 8.14 ms | 18.24 ms | -29.6% |
| virtual-filtered-list.extreme/compose/teardown | 444.6 µs | 599.9 µs | -24.0% |
| virtual-filtered-list.extreme/memory/mounted | 29190 KiB | 29190 KiB | -0.4% |
| virtual-filtered-list.extreme/memory/teardown | 17 KiB | 17 KiB | +88.9% |
| virtual-filtered-list.extreme/plain/burst | 628.06 ms | 670.48 ms | -22.6% |
| virtual-filtered-list.extreme/plain/cold | 398.53 ms | 413.27 ms | -22.7% |
| virtual-filtered-list.extreme/plain/settle | 2.7 µs | 3.4 µs | -8.4% |
| virtual-filtered-list.extreme/plain/steady | 8.80 ms | 9.48 ms | -11.3% |
| virtual-filtered-list.extreme/plain/teardown | 144.5 µs | 194.1 µs | -25.8% |
| virtual-filtered-list.large/compose/burst | 127.66 ms | 135.40 ms | +23.2% |
| virtual-filtered-list.large/compose/cold | 74.33 ms | 79.96 ms | +22.5% |
| virtual-filtered-list.large/compose/counts | 223.30 ms | 223.30 ms | +23.5% |
| virtual-filtered-list.large/compose/settle | 1.8 µs | 2.7 µs | -17.6% |
| virtual-filtered-list.large/compose/steady | 11.06 ms | 13.67 ms | +12.5% |
| virtual-filtered-list.large/compose/teardown | 328.3 µs | 448.6 µs | +19.5% |
| virtual-filtered-list.large/memory/mounted | 6599 KiB | 6599 KiB | +0.1% |
| virtual-filtered-list.large/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| virtual-filtered-list.large/plain/burst | 116.14 ms | 133.90 ms | +27.1% |
| virtual-filtered-list.large/plain/cold | 72.09 ms | 82.96 ms | +26.8% |
| virtual-filtered-list.large/plain/settle | 2.4 µs | 3.2 µs | +8.1% |
| virtual-filtered-list.large/plain/steady | 7.58 ms | 9.42 ms | +11.9% |
| virtual-filtered-list.large/plain/teardown | 114.3 µs | 315.8 µs | +14.5% |
| virtual-filtered-list.medium/compose/burst | 15.50 ms | 17.69 ms | -35.9% |
| virtual-filtered-list.medium/compose/cold | 7.69 ms | 8.88 ms | -40.3% |
| virtual-filtered-list.medium/compose/counts | 36.28 ms | 36.28 ms | -33.1% |
| virtual-filtered-list.medium/compose/settle | 1.2 µs | 1.4 µs | +16.6% |
| virtual-filtered-list.medium/compose/steady | 5.53 ms | 7.44 ms | -42.2% |
| virtual-filtered-list.medium/compose/teardown | 127.1 µs | 155.6 µs | -35.2% |
| virtual-filtered-list.medium/memory/mounted | 1698 KiB | 1698 KiB | +0.5% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | — |
| virtual-filtered-list.medium/plain/burst | 12.27 ms | 13.20 ms | -34.5% |
| virtual-filtered-list.medium/plain/cold | 7.28 ms | 7.59 ms | -34.8% |
| virtual-filtered-list.medium/plain/settle | 1.0 µs | 1.2 µs | -23.4% |
| virtual-filtered-list.medium/plain/steady | 3.87 ms | 5.04 ms | -36.6% |
| virtual-filtered-list.medium/plain/teardown | 43.3 µs | 56.8 µs | -37.6% |

## Trends over the last 4 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 4
    line [7066.0, 5543.7, 7237.4, 5686.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [7973.4, 4469.2, 6372.6, 8329.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [10165.4, 9216.8, 9665.2, 9978.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [82802.3, 50581.5, 69828.4, 88769.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.0, 1.4, 0.9, 1.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [35005.4, 18632.4, 27080.2, 35193.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2433.2, 2448.0, 2047.5, 2462.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [3977.2, 3224.9, 4140.0, 3890.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [5290.3, 4827.2, 5663.1, 4686.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [67246.0, 49519.1, 68492.1, 64174.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 1.5, 1.3, 0.9]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [27760.5, 21861.1, 28776.1, 27735.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1322.6, 1369.8, 1473.6, 1235.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [1323.9, 1003.8, 1015.7, 1393.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [1476.2, 1252.8, 1534.1, 2020.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [23867.1, 19387.9, 19009.4, 26417.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.6, 0.5, 0.7, 0.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [10761.6, 7884.6, 7858.6, 11580.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [324.9, 265.1, 360.2, 330.2]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 4
    line [4364.7, 4110.5, 2967.2, 3933.9]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 4
    line [711.2, 800.6, 607.6, 477.6]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 4
    line [7902.9, 7477.1, 6241.6, 4790.8]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 4
    line [78609.4, 92594.9, 68205.5, 61162.9]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [1000995.4, 649605.7, 827609.5, 817730.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [577895.2, 378612.6, 488248.8, 479347.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [1654603.7, 1079198.6, 1175097.4, 1250668.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.4, 2.3, 2.1, 2.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [15779.8, 10502.8, 11138.1, 14441.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1548.2, 1027.8, 1454.5, 1218.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [154890.4, 128444.6, 160634.8, 131127.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [85427.7, 67633.1, 88323.0, 75304.4]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [239021.5, 215132.1, 252864.3, 233980.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.3, 2.6, 2.3, 2.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [12579.7, 10061.1, 11578.2, 12301.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [645.5, 560.0, 667.9, 524.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [60973.5, 38031.4, 52376.8, 60401.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [34661.7, 22286.8, 27784.8, 34773.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [118514.1, 79511.4, 99478.7, 120244.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 1.7, 2.0, 1.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [11085.7, 7253.2, 10012.1, 11555.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [321.2, 197.5, 272.8, 300.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [14803.3, 14614.1, 16726.1, 12786.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [494.7, 460.2, 556.3, 438.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [24076.5, 20102.2, 26337.7, 16857.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.9, 1.4, 1.4, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [898.5, 738.2, 915.4, 728.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [505.0, 483.9, 570.6, 456.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [9267.5, 7649.3, 8819.0, 7527.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [364.9, 363.0, 352.1, 354.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [17186.9, 15138.1, 17133.4, 18196.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 1.3, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [900.6, 740.9, 960.9, 914.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [293.1, 268.3, 300.4, 261.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [2903.0, 2205.0, 2099.8, 2974.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [235.7, 151.9, 177.1, 197.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [6235.9, 4301.7, 4056.7, 5171.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.7, 0.5, 0.6, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [900.7, 721.7, 726.3, 893.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [129.6, 93.9, 92.8, 117.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [43944.8, 49652.7, 47988.8, 29698.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [24318.3, 29383.2, 27673.1, 16670.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [171957.2, 186039.1, 167310.6, 123295.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.5, 2.4, 1.9, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [55777.6, 53577.7, 50133.5, 39276.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1166.2, 1250.5, 1210.7, 852.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [14223.9, 10112.5, 12562.1, 14156.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [10085.2, 8093.3, 10786.3, 9774.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [61324.7, 43273.8, 49318.3, 59239.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.3, 2.3, 1.3, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [17757.5, 11250.2, 13808.3, 16812.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [402.0, 334.5, 342.0, 409.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [6598.0, 5759.0, 5832.8, 7397.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [5533.0, 4973.6, 4379.8, 5367.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [36821.5, 27186.0, 29297.7, 36840.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.0, 0.8, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [8122.5, 6013.4, 6587.9, 8257.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [209.9, 162.9, 178.2, 203.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [43856.4, 30819.5, 39620.1, 46195.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [35272.0, 22316.5, 25958.4, 25272.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [299395.8, 224918.6, 354874.5, 344164.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.0, 2.3, 2.2, 2.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [138828.9, 114442.8, 130389.3, 149022.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1113.1, 1008.7, 1135.0, 1142.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [14799.5, 16107.6, 15068.8, 9562.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [9959.0, 11012.2, 12054.0, 5995.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [108575.7, 122392.3, 109901.4, 70803.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.4, 2.3, 1.7, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [54663.7, 53686.1, 49520.9, 35601.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [426.8, 468.9, 421.4, 301.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [9587.3, 8032.4, 8990.0, 8246.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [7363.0, 4577.9, 5476.0, 5199.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [66811.1, 53620.8, 58818.8, 56716.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.0, 2.4, 1.9, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [30611.6, 24331.2, 26350.4, 25439.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [343.8, 275.0, 275.3, 250.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [56918.5, 57816.9, 64861.9, 57298.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [37585.3, 33439.3, 26639.5, 26370.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [299971.8, 290261.6, 275882.9, 246923.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.2, 2.5, 2.6, 2.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [111100.1, 98602.0, 108843.3, 96709.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1695.6, 1492.8, 1554.0, 1321.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [14579.0, 10613.4, 14545.8, 14630.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [11822.7, 8962.3, 10446.4, 10920.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [106981.6, 68152.6, 84031.0, 81943.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.5, 2.0, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [32130.3, 24615.2, 26060.1, 29804.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [444.3, 312.1, 398.7, 366.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [7886.3, 5951.2, 5651.3, 7005.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4741.2, 4034.3, 4349.6, 4621.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [39739.3, 28322.1, 30443.5, 40006.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.9, 1.8, 0.9, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [13505.6, 10554.5, 10764.4, 14004.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [219.7, 209.5, 176.3, 239.2]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [21545.6, 16593.9, 19732.0, 18223.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [108357.4, 97604.6, 94554.7, 68774.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [380852.7, 318600.3, 305469.4, 235747.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.6, 2.6, 2.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [108117.0, 86268.3, 85563.0, 67830.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [58095.6, 47581.7, 53524.2, 41865.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [12272.4, 8336.9, 9602.7, 10258.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [44369.0, 37505.6, 42657.7, 45583.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [167975.4, 156757.3, 178778.4, 177748.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.9, 2.2, 2.1, 2.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [59586.7, 47559.2, 52936.9, 56323.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [20125.3, 18784.0, 18141.3, 18008.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [7716.5, 5306.9, 5607.2, 6834.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [21813.3, 15408.9, 18680.9, 19246.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [115027.8, 65603.9, 79817.6, 84277.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.9, 1.1, 1.8, 1.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [43725.5, 23670.9, 26073.3, 34292.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [8434.1, 5180.9, 6439.8, 5700.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [68538.4, 64651.8, 71363.8, 67582.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [30533.7, 18067.7, 24857.5, 26173.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [214046.5, 183672.4, 194654.5, 212861.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.7, 2.8, 2.5, 2.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [40959.9, 41895.2, 45104.4, 49642.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [12574.4, 12110.7, 12281.4, 13947.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [25138.0, 29117.1, 26084.3, 27208.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [11042.2, 9049.6, 9356.3, 9991.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [93732.8, 86681.3, 82697.6, 91767.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.4, 2.9, 2.0, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [15319.7, 16098.0, 14467.8, 15851.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2935.6, 4085.6, 3071.7, 3324.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [11385.0, 12950.9, 11111.7, 7729.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4668.4, 5256.4, 5871.1, 3177.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [35454.1, 40535.5, 35093.2, 22790.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.8, 1.7, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [7724.8, 9185.6, 7616.8, 6113.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1145.7, 1272.3, 1097.5, 826.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [140397.7, 148326.6, 131611.6, 81796.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [25019.6, 33925.3, 31218.3, 16487.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [373375.2, 386115.4, 369867.2, 235835.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.6, 2.7, 2.1, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [121050.5, 127031.9, 128855.2, 88021.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [15043.8, 16492.8, 13210.1, 9857.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [41078.1, 34277.5, 38519.9, 43347.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [10292.0, 7577.0, 8738.7, 10809.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [127397.4, 84635.3, 108901.3, 131714.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.6, 2.2, 1.8, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [43098.3, 26645.0, 36343.2, 42235.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [3211.8, 2923.8, 3086.8, 3432.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [22636.1, 18106.0, 18715.3, 16105.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [6971.5, 6940.3, 6135.0, 3581.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [70724.6, 62309.9, 61495.9, 50995.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.9, 1.0, 1.6, 1.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [21462.4, 18406.4, 17783.9, 14098.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1468.9, 1088.2, 1098.0, 998.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [35492.8, 38602.6, 34853.2, 34503.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [25381.9, 25373.2, 24411.1, 26921.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [109609.2, 119787.4, 107055.1, 109314.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.2, 3.1, 2.5, 1.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [4326.5, 4520.8, 4564.6, 4269.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [14348.5, 15324.6, 15509.0, 13026.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [14055.7, 10898.0, 14228.7, 13100.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [9940.6, 12355.7, 14006.6, 13761.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [47881.0, 46492.0, 47396.1, 44780.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.8, 1.7, 1.6, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [2208.7, 1616.4, 2008.0, 1870.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [4892.3, 4018.5, 4929.6, 4478.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [5473.9, 4110.7, 5427.5, 4373.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4287.2, 4624.6, 4364.6, 3852.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [19123.3, 18176.0, 18997.5, 15044.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.9, 1.2, 1.3, 0.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [863.8, 726.5, 899.3, 732.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1391.5, 1238.5, 1467.3, 1201.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [35946.3, 27146.4, 29329.0, 24353.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [28235.2, 27816.7, 22586.1, 16003.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [154106.7, 124071.9, 108745.5, 95561.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.4, 1.6, 1.9, 1.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [34056.0, 30224.5, 21788.0, 18348.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [14673.6, 12207.9, 13021.1, 10238.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [17732.3, 15097.1, 15259.6, 16394.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [16897.1, 13038.8, 15023.8, 14164.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [71479.3, 68708.5, 64235.0, 74282.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.2, 2.4, 1.8, 1.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [18561.6, 12725.0, 14855.1, 17039.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [5599.3, 5261.8, 5232.4, 5032.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [5689.1, 5080.1, 4394.3, 3609.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [5193.7, 4689.2, 4341.1, 3796.9]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [26376.9, 24044.1, 20707.4, 16214.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 0.8, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [6834.0, 6284.3, 4505.0, 3461.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1516.4, 1367.4, 1346.2, 1065.7]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 4
    line [12197.4, 14827.2, 11431.8, 11755.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [8488.5, 5878.7, 7025.5, 8978.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [19992.7, 17445.9, 18918.7, 20856.9]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [33878.1, 35074.4, 30162.2, 36223.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.9, 1.9, 1.0, 1.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [217.2, 231.3, 192.3, 232.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2387.5, 2847.7, 2186.6, 2630.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [3280.9, 4437.2, 4088.1, 2196.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [7897.4, 8389.0, 8199.7, 4577.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [15822.8, 17748.2, 17092.5, 12308.3]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.4, 1.0, 0.7, 1.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [189.5, 217.6, 195.6, 129.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1237.9, 1247.6, 1095.5, 832.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [1527.7, 1183.3, 1470.7, 1150.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [2017.3, 1670.7, 2283.9, 2199.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [5005.1, 3727.9, 4751.2, 4012.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.6, 0.5, 0.7, 0.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [192.2, 151.9, 195.4, 169.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [405.5, 357.7, 409.6, 379.3]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 4
    line [1388.4, 1121.1, 1165.5, 1246.5]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 4
    line [2947.2, 2067.9, 2230.9, 2757.4]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 4
    line [4310.0, 2715.8, 3384.8, 4196.1]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 4
    line [2195.4, 2629.4, 2645.7, 1597.5]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 4
    line [62427.3, 55411.9, 59007.2, 55268.0]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 4
    line [3260.2, 2310.3, 2308.4, 2998.5]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 4
    line [3123.4, 2426.1, 3070.7, 3075.5]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 4
    line [3153.5, 2368.2, 3156.9, 2493.3]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 4
    line [23507.6, 25502.7, 24268.1, 23925.0]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 4
    line [8589.5, 10063.8, 8321.7, 5755.2]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 4
    line [210.1, 255.9, 233.8, 154.5]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 4
    line [12737.8, 7972.3, 14040.4, 8399.4]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 4
    line [1114.2, 1418.0, 1237.9, 833.8]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 4
    line [1383.2, 1315.4, 1053.7, 814.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [30587.6, 27153.8, 21618.8, 17819.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [10856.9, 10168.8, 11266.7, 7203.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [220548.6, 195202.9, 178735.2, 150158.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.5, 2.3, 1.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [95344.4, 86399.7, 78517.3, 57748.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1440.2, 1108.3, 1017.0, 945.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [28331.7, 29194.4, 23898.9, 15283.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [5033.3, 5556.1, 7082.4, 4225.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [164944.4, 199293.7, 189399.8, 118589.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.3, 2.2, 1.5, 1.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [78144.2, 91648.4, 90392.9, 57216.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1131.9, 1340.4, 1154.4, 679.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [23453.3, 21799.1, 18220.6, 12056.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [3916.3, 3552.1, 3471.8, 3619.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [157341.3, 144619.5, 120989.0, 101507.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.6, 1.1, 1.6, 1.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [68137.6, 66827.8, 52448.9, 42684.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1127.7, 851.7, 786.2, 667.7]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 4
    line [9311.5, 7812.6, 5289.2, 4995.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [150273.0, 112911.0, 121416.5, 93176.6]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4.7, 4.1, 5.3, 4.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [372778.1, 373769.6, 336406.2, 234608.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.2, 2.0, 2.6, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [195514.6, 187714.9, 176753.5, 161930.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2.7, 2.2, 2.6, 2.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [47787.7, 38098.6, 35356.9, 27495.4]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4.7, 3.8, 4.3, 3.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [137328.3, 128306.1, 108640.8, 93306.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.9, 2.1, 1.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [73648.7, 75887.3, 69815.8, 56668.8]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2.2, 1.9, 2.3, 1.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [11026.1, 16918.2, 15521.5, 9797.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [3.4, 4.1, 3.8, 2.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [38312.0, 43711.1, 41478.9, 27276.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.6, 2.3, 1.4, 1.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [22879.8, 21158.9, 20669.5, 11234.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1.6, 2.2, 1.3, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [144191.5, 140514.2, 134485.0, 130261.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [11248.1, 10707.8, 10302.5, 10359.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [260366.7, 236326.5, 235406.5, 250096.9]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.2, 2.7, 2.7, 1.9]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [59382.1, 47163.0, 56325.0, 59974.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [4749.9, 5546.4, 3865.7, 3720.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [34412.2, 36085.4, 37382.1, 20706.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4669.2, 3198.3, 3252.0, 1930.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [68108.7, 71660.9, 75806.4, 42217.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.9, 1.4, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [18186.3, 18219.7, 19870.3, 12513.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [905.4, 849.6, 808.8, 547.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [13158.0, 8429.4, 10848.0, 11569.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [1280.2, 858.7, 1042.4, 1156.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [30461.1, 22198.7, 24478.9, 31175.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 1.0, 1.5, 0.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [9951.3, 7008.1, 7229.8, 9958.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [295.6, 232.2, 265.3, 275.9]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 4
    line [648.8, 451.0, 532.3, 625.2]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 4
    line [5245.3, 3804.5, 4306.4, 3519.8]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 4
    line [2780.0, 2903.7, 1969.5, 1580.4]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 4
    line [1566.5, 1082.5, 1636.5, 1120.3]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 4
    line [38.4, 45.2, 34.0, 42.4]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 4
    line [260.3, 256.5, 213.5, 172.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [755372.8, 643335.3, 840593.0, 677052.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [450019.9, 386255.9, 516199.7, 409422.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [1211615.7, 1025435.3, 1382544.8, 1109463.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 2.4, 2.5, 2.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [13279.0, 8339.0, 11562.3, 8141.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [544.4, 463.4, 584.8, 444.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [121470.1, 79686.1, 103625.3, 127661.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [74703.0, 46699.4, 60701.8, 74330.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [217228.4, 134954.8, 180781.0, 223302.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.5, 2.4, 2.2, 1.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [13239.5, 6151.5, 9835.8, 11064.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [343.3, 199.6, 274.7, 328.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [21378.5, 26026.2, 24174.5, 15497.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [10758.2, 12413.2, 12867.8, 7685.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [50886.2, 58244.0, 54192.1, 36278.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.8, 2.2, 1.0, 1.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [10427.3, 9883.8, 9577.1, 5530.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [178.1, 212.9, 196.0, 127.1]
```
