# Compose performance

Latest: `38c25d65a58f8894d571236a457efcaee6f2419f` on 2026-12-28T080526Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 2.81 ms | 2.97 ms | -47.6% |
| animate-many/memory/mounted | 2077 KiB | 2077 KiB | +0.0% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 999.4 µs | 1.05 ms | -39.1% |
| animated-navigation.extreme/compose/burst | 6.55 ms | 6.72 ms | +43.6% |
| animated-navigation.extreme/compose/cold | 11.05 ms | 16.22 ms | +42.1% |
| animated-navigation.extreme/compose/counts | 71.23 ms | 71.23 ms | +63.5% |
| animated-navigation.extreme/compose/settle | 0.7 µs | 0.9 µs | +2.3% |
| animated-navigation.extreme/compose/steady | 25.70 ms | 26.43 ms | +86.6% |
| animated-navigation.extreme/compose/teardown | 2.61 ms | 3.39 ms | +36.4% |
| animated-navigation.extreme/memory/mounted | 6503 KiB | 6503 KiB | -0.1% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.extreme/plain/burst | 1.37 ms | 1.43 ms | +82.6% |
| animated-navigation.extreme/plain/cold | 4.35 ms | 8.32 ms | +36.4% |
| animated-navigation.extreme/plain/settle | 0.7 µs | 0.8 µs | +66.9% |
| animated-navigation.extreme/plain/steady | 18.88 ms | 19.13 ms | +88.6% |
| animated-navigation.extreme/plain/teardown | 3.37 ms | 3.73 ms | +20.9% |
| animated-navigation.large/compose/burst | 1.78 ms | 1.89 ms | -27.9% |
| animated-navigation.large/compose/cold | 3.67 ms | 5.54 ms | -22.0% |
| animated-navigation.large/compose/counts | 31.06 ms | 31.06 ms | -28.1% |
| animated-navigation.large/compose/settle | 0.5 µs | 0.6 µs | -26.9% |
| animated-navigation.large/compose/steady | 10.83 ms | 11.08 ms | -27.7% |
| animated-navigation.large/compose/teardown | 895.5 µs | 1.30 ms | -13.0% |
| animated-navigation.large/memory/mounted | 3259 KiB | 3259 KiB | +0.2% |
| animated-navigation.large/memory/teardown | 9 KiB | 9 KiB | — |
| animated-navigation.large/plain/burst | 419.1 µs | 475.5 µs | -13.1% |
| animated-navigation.large/plain/cold | 1.83 ms | 2.93 ms | +29.0% |
| animated-navigation.large/plain/settle | 0.4 µs | 0.5 µs | +23.8% |
| animated-navigation.large/plain/steady | 5.27 ms | 5.59 ms | -15.1% |
| animated-navigation.large/plain/teardown | 914.5 µs | 1.15 ms | -1.4% |
| animated-navigation.medium/compose/burst | 1.12 ms | 1.16 ms | +68.9% |
| animated-navigation.medium/compose/cold | 1.72 ms | 2.75 ms | +32.8% |
| animated-navigation.medium/compose/counts | 21.28 ms | 21.28 ms | +58.1% |
| animated-navigation.medium/compose/settle | 0.6 µs | 0.8 µs | -12.8% |
| animated-navigation.medium/compose/steady | 8.00 ms | 8.15 ms | +69.4% |
| animated-navigation.medium/compose/teardown | 433.5 µs | 485.2 µs | +9.7% |
| animated-navigation.medium/memory/mounted | 1070 KiB | 1070 KiB | +0.8% |
| animated-navigation.medium/memory/teardown | 1 KiB | 1 KiB | — |
| animated-navigation.medium/plain/burst | 228.8 µs | 289.8 µs | +39.1% |
| animated-navigation.medium/plain/cold | 643.0 µs | 1.98 ms | +28.1% |
| animated-navigation.medium/plain/settle | 0.5 µs | 0.8 µs | +72.2% |
| animated-navigation.medium/plain/steady | 2.64 ms | 2.76 ms | +32.9% |
| animated-navigation.medium/plain/teardown | 292.1 µs | 395.6 µs | +33.0% |
| branch-swap/compose | 3.74 ms | 7.48 ms | +62.4% |
| branch-swap/memory/mounted | 22 KiB | 22 KiB | +0.0% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | — |
| branch-swap/plain | 3.53 ms | 5.66 ms | +49.8% |
| cold-mount-100/compose | 823.2 µs | 951.1 µs | +60.9% |
| cold-mount-100/memory/mounted | 2447 KiB | 2447 KiB | +0.0% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-100/plain | 636.7 µs | 1.18 ms | +53.5% |
| cold-mount-1000/compose | 4.52 ms | 8.31 ms | -34.1% |
| cold-mount-1000/memory/mounted | 24043 KiB | 24043 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| cold-mount-1000/plain | 2.79 ms | 6.37 ms | -61.1% |
| cold-mount-10000/compose | 70.58 ms | 106.04 ms | +19.4% |
| cold-mount-10000/memory/mounted | 245457 KiB | 245457 KiB | -0.0% |
| cold-mount-10000/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| cold-mount-10000/plain | 52.46 ms | 119.85 ms | +15.3% |
| data-grid.extreme/compose/burst | 940.32 ms | 1017.99 ms | +10.5% |
| data-grid.extreme/compose/cold | 556.47 ms | 583.10 ms | +11.3% |
| data-grid.extreme/compose/counts | 1508.53 ms | 1508.53 ms | +8.6% |
| data-grid.extreme/compose/settle | 2.0 µs | 2.6 µs | -20.4% |
| data-grid.extreme/compose/steady | 18.30 ms | 22.72 ms | +66.7% |
| data-grid.extreme/compose/teardown | 1.74 ms | 2.47 ms | -6.0% |
| data-grid.extreme/memory/mounted | 30367 KiB | 30367 KiB | +0.0% |
| data-grid.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| data-grid.extreme/plain/burst | 832.09 ms | 886.52 ms | +6.5% |
| data-grid.extreme/plain/cold | 524.58 ms | 552.70 ms | +8.8% |
| data-grid.extreme/plain/settle | 2.2 µs | 2.8 µs | -24.8% |
| data-grid.extreme/plain/steady | 19.45 ms | 21.67 ms | +42.9% |
| data-grid.extreme/plain/teardown | 531.7 µs | 701.8 µs | -42.4% |
| data-grid.large/compose/burst | 94.58 ms | 102.07 ms | -17.1% |
| data-grid.large/compose/cold | 50.42 ms | 56.76 ms | -16.4% |
| data-grid.large/compose/counts | 160.68 ms | 160.68 ms | -20.1% |
| data-grid.large/compose/settle | 1.9 µs | 2.4 µs | -1.3% |
| data-grid.large/compose/steady | 8.93 ms | 14.11 ms | -14.4% |
| data-grid.large/compose/teardown | 499.4 µs | 780.0 µs | -2.9% |
| data-grid.large/memory/mounted | 7054 KiB | 7054 KiB | +0.0% |
| data-grid.large/memory/teardown | 0 KiB | 0 KiB | — |
| data-grid.large/plain/burst | 78.81 ms | 80.35 ms | -20.5% |
| data-grid.large/plain/cold | 47.31 ms | 52.50 ms | -19.4% |
| data-grid.large/plain/settle | 1.7 µs | 2.2 µs | -21.3% |
| data-grid.large/plain/steady | 6.95 ms | 10.49 ms | -23.5% |
| data-grid.large/plain/teardown | 192.5 µs | 318.9 µs | +11.8% |
| data-grid.medium/compose/burst | 61.33 ms | 67.79 ms | +45.3% |
| data-grid.medium/compose/cold | 33.96 ms | 36.73 ms | +50.4% |
| data-grid.medium/compose/counts | 124.63 ms | 124.63 ms | +45.3% |
| data-grid.medium/compose/settle | 1.1 µs | 1.7 µs | +14.3% |
| data-grid.medium/compose/steady | 13.87 ms | 18.40 ms | +72.1% |
| data-grid.medium/compose/teardown | 351.8 µs | 398.7 µs | +49.1% |
| data-grid.medium/memory/mounted | 3668 KiB | 3668 KiB | +0.0% |
| data-grid.medium/memory/teardown | 0 KiB | 0 KiB | — |
| data-grid.medium/plain/burst | 52.23 ms | 54.80 ms | +48.1% |
| data-grid.medium/plain/cold | 32.80 ms | 35.49 ms | +54.5% |
| data-grid.medium/plain/settle | 1.4 µs | 1.7 µs | +22.3% |
| data-grid.medium/plain/steady | 7.17 ms | 11.85 ms | +60.0% |
| data-grid.medium/plain/teardown | 104.9 µs | 126.9 µs | +41.4% |
| dense-dashboard.extreme/compose/burst | 10.16 ms | 16.78 ms | -32.7% |
| dense-dashboard.extreme/compose/cold | 425.1 µs | 1.55 ms | -19.7% |
| dense-dashboard.extreme/compose/counts | 18.39 ms | 18.39 ms | -30.6% |
| dense-dashboard.extreme/compose/settle | 1.2 µs | 1.5 µs | +49.4% |
| dense-dashboard.extreme/compose/steady | 610.9 µs | 684.1 µs | -39.8% |
| dense-dashboard.extreme/compose/teardown | 451.2 µs | 655.1 µs | -22.4% |
| dense-dashboard.extreme/memory/mounted | 1307 KiB | 1307 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 4.88 ms | 6.78 ms | -29.2% |
| dense-dashboard.extreme/plain/cold | 258.6 µs | 446.1 µs | +9.7% |
| dense-dashboard.extreme/plain/settle | 0.7 µs | 1.1 µs | -5.5% |
| dense-dashboard.extreme/plain/steady | 87.8 µs | 110.9 µs | -37.0% |
| dense-dashboard.extreme/plain/teardown | 152.7 µs | 226.3 µs | -29.9% |
| dense-dashboard.large/compose/burst | 5.09 ms | 9.02 ms | -14.4% |
| dense-dashboard.large/compose/cold | 233.9 µs | 691.7 µs | -9.2% |
| dense-dashboard.large/compose/counts | 8.95 ms | 8.95 ms | -23.6% |
| dense-dashboard.large/compose/settle | 0.8 µs | 1.1 µs | +51.9% |
| dense-dashboard.large/compose/steady | 625.3 µs | 677.1 µs | -23.2% |
| dense-dashboard.large/compose/teardown | 202.1 µs | 335.4 µs | -3.0% |
| dense-dashboard.large/memory/mounted | 700 KiB | 700 KiB | +1.2% |
| dense-dashboard.large/memory/teardown | 1 KiB | 1 KiB | — |
| dense-dashboard.large/plain/burst | 2.05 ms | 2.87 ms | -15.4% |
| dense-dashboard.large/plain/cold | 83.4 µs | 301.7 µs | -22.1% |
| dense-dashboard.large/plain/settle | 0.8 µs | 0.9 µs | +73.7% |
| dense-dashboard.large/plain/steady | 93.9 µs | 128.6 µs | -16.2% |
| dense-dashboard.large/plain/teardown | 75.8 µs | 129.2 µs | -3.7% |
| dense-dashboard.medium/compose/burst | 4.00 ms | 5.98 ms | +68.7% |
| dense-dashboard.medium/compose/cold | 246.5 µs | 733.6 µs | +39.1% |
| dense-dashboard.medium/compose/counts | 7.52 ms | 7.52 ms | +29.2% |
| dense-dashboard.medium/compose/settle | 0.7 µs | 1.1 µs | +15.4% |
| dense-dashboard.medium/compose/steady | 1.01 ms | 1.05 ms | +48.7% |
| dense-dashboard.medium/compose/teardown | 138.3 µs | 154.1 µs | +35.5% |
| dense-dashboard.medium/memory/mounted | 337 KiB | 337 KiB | -2.3% |
| dense-dashboard.medium/memory/teardown | 8 KiB | 8 KiB | — |
| dense-dashboard.medium/plain/burst | 1.22 ms | 2.69 ms | +35.1% |
| dense-dashboard.medium/plain/cold | 104.3 µs | 408.4 µs | +29.8% |
| dense-dashboard.medium/plain/settle | 0.5 µs | 0.8 µs | +16.2% |
| dense-dashboard.medium/plain/steady | 135.5 µs | 148.9 µs | +38.2% |
| dense-dashboard.medium/plain/teardown | 46.6 µs | 156.2 µs | +30.6% |
| entities-identity-churn-10.extreme/compose/burst | 49.37 ms | 58.61 ms | +44.1% |
| entities-identity-churn-10.extreme/compose/cold | 31.76 ms | 42.74 ms | +43.3% |
| entities-identity-churn-10.extreme/compose/counts | 211.26 ms | 211.26 ms | +51.8% |
| entities-identity-churn-10.extreme/compose/settle | 2.4 µs | 3.0 µs | +92.2% |
| entities-identity-churn-10.extreme/compose/steady | 50.61 ms | 68.89 ms | +28.1% |
| entities-identity-churn-10.extreme/compose/teardown | 1.56 ms | 1.85 ms | +70.5% |
| entities-identity-churn-10.extreme/memory/mounted | 4469 KiB | 4469 KiB | -0.4% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 15.92 ms | 24.56 ms | +43.5% |
| entities-identity-churn-10.extreme/plain/cold | 10.46 ms | 16.44 ms | +34.3% |
| entities-identity-churn-10.extreme/plain/settle | 2.2 µs | 2.6 µs | +119.9% |
| entities-identity-churn-10.extreme/plain/steady | 22.77 ms | 27.01 ms | -8.8% |
| entities-identity-churn-10.extreme/plain/teardown | 433.6 µs | 1.11 ms | +40.1% |
| entities-identity-churn-10.large/compose/burst | 15.54 ms | 22.32 ms | +64.6% |
| entities-identity-churn-10.large/compose/cold | 13.12 ms | 19.54 ms | +73.9% |
| entities-identity-churn-10.large/compose/counts | 64.45 ms | 64.45 ms | +41.9% |
| entities-identity-churn-10.large/compose/settle | 1.5 µs | 2.1 µs | +54.6% |
| entities-identity-churn-10.large/compose/steady | 17.38 ms | 19.13 ms | +36.3% |
| entities-identity-churn-10.large/compose/teardown | 490.5 µs | 989.6 µs | +64.0% |
| entities-identity-churn-10.large/memory/mounted | 1817 KiB | 1817 KiB | +0.0% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.large/plain/burst | 4.50 ms | 7.47 ms | +36.4% |
| entities-identity-churn-10.large/plain/cold | 2.71 ms | 6.46 ms | +34.2% |
| entities-identity-churn-10.large/plain/settle | 0.8 µs | 1.4 µs | -11.2% |
| entities-identity-churn-10.large/plain/steady | 10.75 ms | 11.86 ms | +53.1% |
| entities-identity-churn-10.large/plain/teardown | 118.7 µs | 158.8 µs | +16.3% |
| entities-identity-churn-10.medium/compose/burst | 10.20 ms | 14.87 ms | +53.9% |
| entities-identity-churn-10.medium/compose/cold | 5.75 ms | 12.72 ms | +33.0% |
| entities-identity-churn-10.medium/compose/counts | 40.70 ms | 40.70 ms | +23.5% |
| entities-identity-churn-10.medium/compose/settle | 1.5 µs | 1.9 µs | -8.4% |
| entities-identity-churn-10.medium/compose/steady | 9.72 ms | 11.18 ms | +60.4% |
| entities-identity-churn-10.medium/compose/teardown | 313.9 µs | 606.5 µs | +43.9% |
| entities-identity-churn-10.medium/memory/mounted | 975 KiB | 975 KiB | +0.0% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-10.medium/plain/burst | 2.98 ms | 5.71 ms | +53.4% |
| entities-identity-churn-10.medium/plain/cold | 1.56 ms | 3.24 ms | +35.9% |
| entities-identity-churn-10.medium/plain/settle | 1.4 µs | 1.9 µs | +58.8% |
| entities-identity-churn-10.medium/plain/steady | 5.72 ms | 9.33 ms | +55.4% |
| entities-identity-churn-10.medium/plain/teardown | 79.7 µs | 150.9 µs | +29.9% |
| entities-identity-churn-50.extreme/compose/burst | 39.49 ms | 67.39 ms | +14.5% |
| entities-identity-churn-50.extreme/compose/cold | 27.52 ms | 62.63 ms | +48.5% |
| entities-identity-churn-50.extreme/compose/counts | 300.56 ms | 300.56 ms | +27.0% |
| entities-identity-churn-50.extreme/compose/settle | 1.7 µs | 2.2 µs | -19.1% |
| entities-identity-churn-50.extreme/compose/steady | 145.72 ms | 168.07 ms | +18.7% |
| entities-identity-churn-50.extreme/compose/teardown | 1.21 ms | 1.34 ms | +27.6% |
| entities-identity-churn-50.extreme/memory/mounted | 4497 KiB | 4497 KiB | +0.0% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 16.67 ms | 28.54 ms | +8.8% |
| entities-identity-churn-50.extreme/plain/cold | 7.10 ms | 13.27 ms | -16.6% |
| entities-identity-churn-50.extreme/plain/settle | 1.6 µs | 2.5 µs | +12.1% |
| entities-identity-churn-50.extreme/plain/steady | 65.44 ms | 69.52 ms | +18.0% |
| entities-identity-churn-50.extreme/plain/teardown | 374.9 µs | 481.9 µs | -11.7% |
| entities-identity-churn-50.large/compose/burst | 18.83 ms | 23.97 ms | +44.7% |
| entities-identity-churn-50.large/compose/cold | 10.16 ms | 14.23 ms | +40.2% |
| entities-identity-churn-50.large/compose/counts | 109.34 ms | 109.34 ms | +37.2% |
| entities-identity-churn-50.large/compose/settle | 2.7 µs | 3.1 µs | +107.6% |
| entities-identity-churn-50.large/compose/steady | 50.48 ms | 61.58 ms | +19.0% |
| entities-identity-churn-50.large/compose/teardown | 542.2 µs | 980.7 µs | +53.6% |
| entities-identity-churn-50.large/memory/mounted | 1923 KiB | 1923 KiB | -0.4% |
| entities-identity-churn-50.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-50.large/plain/burst | 5.39 ms | 8.19 ms | +48.0% |
| entities-identity-churn-50.large/plain/cold | 3.22 ms | 8.17 ms | +40.7% |
| entities-identity-churn-50.large/plain/settle | 2.3 µs | 2.8 µs | +145.3% |
| entities-identity-churn-50.large/plain/steady | 17.22 ms | 26.24 ms | +9.0% |
| entities-identity-churn-50.large/plain/teardown | 134.2 µs | 179.8 µs | +44.3% |
| entities-identity-churn-50.medium/compose/burst | 6.35 ms | 9.69 ms | -18.3% |
| entities-identity-churn-50.medium/compose/cold | 4.99 ms | 6.66 ms | +14.6% |
| entities-identity-churn-50.medium/compose/counts | 50.23 ms | 50.23 ms | +7.5% |
| entities-identity-churn-50.medium/compose/settle | 1.1 µs | 1.3 µs | -7.0% |
| entities-identity-churn-50.medium/compose/steady | 17.77 ms | 25.93 ms | +0.2% |
| entities-identity-churn-50.medium/compose/teardown | 213.8 µs | 269.2 µs | -5.5% |
| entities-identity-churn-50.medium/memory/mounted | 1077 KiB | 1077 KiB | +0.7% |
| entities-identity-churn-50.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-50.medium/plain/burst | 2.05 ms | 3.87 ms | -13.8% |
| entities-identity-churn-50.medium/plain/cold | 1.04 ms | 2.45 ms | -8.2% |
| entities-identity-churn-50.medium/plain/settle | 0.9 µs | 1.0 µs | +27.6% |
| entities-identity-churn-50.medium/plain/steady | 8.29 ms | 13.04 ms | -5.3% |
| entities-identity-churn-50.medium/plain/teardown | 56.1 µs | 101.6 µs | -3.3% |
| entities-identity-churn.extreme/compose/burst | 45.74 ms | 50.46 ms | -2.6% |
| entities-identity-churn.extreme/compose/cold | 19.39 ms | 40.43 ms | -34.7% |
| entities-identity-churn.extreme/compose/counts | 191.39 ms | 191.39 ms | -14.6% |
| entities-identity-churn.extreme/compose/settle | 2.0 µs | 2.3 µs | +14.2% |
| entities-identity-churn.extreme/compose/steady | 82.43 ms | 96.72 ms | +10.5% |
| entities-identity-churn.extreme/compose/teardown | 1.28 ms | 1.74 ms | +5.8% |
| entities-identity-churn.extreme/memory/mounted | 4816 KiB | 4816 KiB | -0.2% |
| entities-identity-churn.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.extreme/plain/burst | 18.50 ms | 27.04 ms | +4.1% |
| entities-identity-churn.extreme/plain/cold | 6.48 ms | 15.50 ms | -24.7% |
| entities-identity-churn.extreme/plain/settle | 1.7 µs | 2.0 µs | -0.5% |
| entities-identity-churn.extreme/plain/steady | 45.30 ms | 53.44 ms | +13.3% |
| entities-identity-churn.extreme/plain/teardown | 415.3 µs | 619.3 µs | +8.8% |
| entities-identity-churn.large/compose/burst | 16.39 ms | 27.41 ms | +10.8% |
| entities-identity-churn.large/compose/cold | 11.33 ms | 24.18 ms | +25.0% |
| entities-identity-churn.large/compose/counts | 106.91 ms | 106.91 ms | +25.0% |
| entities-identity-churn.large/compose/settle | 1.7 µs | 1.9 µs | -21.3% |
| entities-identity-churn.large/compose/steady | 32.62 ms | 46.52 ms | +23.2% |
| entities-identity-churn.large/compose/teardown | 482.6 µs | 598.9 µs | +16.3% |
| entities-identity-churn.large/memory/mounted | 1808 KiB | 1808 KiB | +0.0% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.large/plain/burst | 4.95 ms | 8.54 ms | +2.3% |
| entities-identity-churn.large/plain/cold | 3.21 ms | 7.59 ms | +0.6% |
| entities-identity-churn.large/plain/settle | 1.2 µs | 1.9 µs | -32.4% |
| entities-identity-churn.large/plain/steady | 14.69 ms | 19.55 ms | +12.9% |
| entities-identity-churn.large/plain/teardown | 123.6 µs | 285.0 µs | +3.7% |
| entities-identity-churn.medium/compose/burst | 8.89 ms | 12.69 ms | +42.1% |
| entities-identity-churn.medium/compose/cold | 5.61 ms | 12.43 ms | +77.7% |
| entities-identity-churn.medium/compose/counts | 44.09 ms | 44.09 ms | +54.7% |
| entities-identity-churn.medium/compose/settle | 0.8 µs | 1.4 µs | +3.4% |
| entities-identity-churn.medium/compose/steady | 15.07 ms | 18.24 ms | +68.5% |
| entities-identity-churn.medium/compose/teardown | 257.2 µs | 338.7 µs | +59.1% |
| entities-identity-churn.medium/memory/mounted | 1026 KiB | 1026 KiB | +0.1% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.medium/plain/burst | 2.46 ms | 3.65 ms | +40.3% |
| entities-identity-churn.medium/plain/cold | 1.82 ms | 4.31 ms | +70.2% |
| entities-identity-churn.medium/plain/settle | 0.7 µs | 1.0 µs | -22.0% |
| entities-identity-churn.medium/plain/steady | 7.26 ms | 8.41 ms | +48.3% |
| entities-identity-churn.medium/plain/teardown | 61.3 µs | 93.5 µs | +9.9% |
| entities-integrated.extreme/compose/burst | 17.59 ms | 21.70 ms | -12.3% |
| entities-integrated.extreme/compose/cold | 83.63 ms | 105.06 ms | -26.4% |
| entities-integrated.extreme/compose/counts | 304.13 ms | 304.13 ms | -7.7% |
| entities-integrated.extreme/compose/settle | 1.9 µs | 2.3 µs | -3.8% |
| entities-integrated.extreme/compose/steady | 76.70 ms | 86.98 ms | -24.0% |
| entities-integrated.extreme/compose/teardown | 53.41 ms | 62.16 ms | -15.9% |
| entities-integrated.extreme/memory/mounted | 45339 KiB | 45339 KiB | +0.0% |
| entities-integrated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.extreme/plain/burst | 5.72 ms | 8.85 ms | -0.4% |
| entities-integrated.extreme/plain/cold | 22.78 ms | 37.28 ms | -26.0% |
| entities-integrated.extreme/plain/settle | 1.5 µs | 2.5 µs | -21.2% |
| entities-integrated.extreme/plain/steady | 20.95 ms | 28.10 ms | -14.5% |
| entities-integrated.extreme/plain/teardown | 21.75 ms | 23.03 ms | -15.7% |
| entities-integrated.large/compose/burst | 8.71 ms | 12.32 ms | +19.3% |
| entities-integrated.large/compose/cold | 32.39 ms | 43.63 ms | -3.7% |
| entities-integrated.large/compose/counts | 126.82 ms | 126.82 ms | -4.7% |
| entities-integrated.large/compose/settle | 1.6 µs | 2.1 µs | +12.1% |
| entities-integrated.large/compose/steady | 39.97 ms | 46.42 ms | +3.8% |
| entities-integrated.large/compose/teardown | 15.73 ms | 17.91 ms | +3.6% |
| entities-integrated.large/memory/mounted | 18706 KiB | 18706 KiB | +0.0% |
| entities-integrated.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.large/plain/burst | 2.24 ms | 5.75 ms | -11.5% |
| entities-integrated.large/plain/cold | 6.45 ms | 15.59 ms | -44.6% |
| entities-integrated.large/plain/settle | 1.1 µs | 1.6 µs | -11.4% |
| entities-integrated.large/plain/steady | 11.85 ms | 19.56 ms | +3.0% |
| entities-integrated.large/plain/teardown | 5.44 ms | 6.26 ms | -0.2% |
| entities-integrated.medium/compose/burst | 7.33 ms | 9.34 ms | +36.2% |
| entities-integrated.medium/compose/cold | 25.93 ms | 31.89 ms | +56.7% |
| entities-integrated.medium/compose/counts | 106.25 ms | 106.25 ms | +37.9% |
| entities-integrated.medium/compose/settle | 1.4 µs | 1.9 µs | -21.0% |
| entities-integrated.medium/compose/steady | 40.61 ms | 49.55 ms | +42.7% |
| entities-integrated.medium/compose/teardown | 8.72 ms | 9.93 ms | +3.7% |
| entities-integrated.medium/memory/mounted | 10127 KiB | 10127 KiB | +0.1% |
| entities-integrated.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-integrated.medium/plain/burst | 2.46 ms | 4.79 ms | +40.0% |
| entities-integrated.medium/plain/cold | 7.24 ms | 12.12 ms | +15.6% |
| entities-integrated.medium/plain/settle | 1.4 µs | 2.1 µs | +2.2% |
| entities-integrated.medium/plain/steady | 12.57 ms | 15.93 ms | +54.0% |
| entities-integrated.medium/plain/teardown | 3.01 ms | 3.92 ms | +1.4% |
| entities-relevance-saturated.extreme/compose/burst | 79.93 ms | 98.78 ms | +26.0% |
| entities-relevance-saturated.extreme/compose/cold | 27.71 ms | 38.12 ms | +38.5% |
| entities-relevance-saturated.extreme/compose/counts | 210.88 ms | 210.88 ms | +33.3% |
| entities-relevance-saturated.extreme/compose/settle | 1.6 µs | 2.3 µs | +4.3% |
| entities-relevance-saturated.extreme/compose/steady | 41.18 ms | 76.18 ms | +9.2% |
| entities-relevance-saturated.extreme/compose/teardown | 12.28 ms | 12.75 ms | +16.0% |
| entities-relevance-saturated.extreme/memory/mounted | 13613 KiB | 13613 KiB | +0.0% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 20.93 ms | 32.59 ms | +35.3% |
| entities-relevance-saturated.extreme/plain/cold | 9.18 ms | 21.19 ms | +43.5% |
| entities-relevance-saturated.extreme/plain/settle | 1.7 µs | 2.0 µs | -6.4% |
| entities-relevance-saturated.extreme/plain/steady | 98.58 ms | 110.60 ms | +14.5% |
| entities-relevance-saturated.extreme/plain/teardown | 3.19 ms | 3.72 ms | +60.9% |
| entities-relevance-saturated.large/compose/burst | 27.05 ms | 40.72 ms | +24.6% |
| entities-relevance-saturated.large/compose/cold | 12.00 ms | 23.96 ms | +71.9% |
| entities-relevance-saturated.large/compose/counts | 79.37 ms | 79.37 ms | +32.5% |
| entities-relevance-saturated.large/compose/settle | 1.4 µs | 1.9 µs | +24.3% |
| entities-relevance-saturated.large/compose/steady | 18.27 ms | 31.32 ms | +55.6% |
| entities-relevance-saturated.large/compose/teardown | 2.97 ms | 3.51 ms | +30.4% |
| entities-relevance-saturated.large/memory/mounted | 5427 KiB | 5427 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.large/plain/burst | 6.49 ms | 12.34 ms | +24.4% |
| entities-relevance-saturated.large/plain/cold | 4.89 ms | 16.68 ms | +71.2% |
| entities-relevance-saturated.large/plain/settle | 1.2 µs | 1.7 µs | +18.6% |
| entities-relevance-saturated.large/plain/steady | 37.34 ms | 42.68 ms | +67.2% |
| entities-relevance-saturated.large/plain/teardown | 1.10 ms | 1.39 ms | +83.5% |
| entities-relevance-saturated.medium/compose/burst | 11.95 ms | 16.85 ms | +23.6% |
| entities-relevance-saturated.medium/compose/cold | 5.29 ms | 8.18 ms | +60.3% |
| entities-relevance-saturated.medium/compose/counts | 30.24 ms | 30.24 ms | +23.9% |
| entities-relevance-saturated.medium/compose/settle | 2.1 µs | 2.8 µs | +120.7% |
| entities-relevance-saturated.medium/compose/steady | 6.12 ms | 10.51 ms | +5.1% |
| entities-relevance-saturated.medium/compose/teardown | 1.40 ms | 2.11 ms | +70.8% |
| entities-relevance-saturated.medium/memory/mounted | 2699 KiB | 2699 KiB | -0.3% |
| entities-relevance-saturated.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.medium/plain/burst | 2.89 ms | 7.61 ms | +36.7% |
| entities-relevance-saturated.medium/plain/cold | 1.46 ms | 3.76 ms | +54.2% |
| entities-relevance-saturated.medium/plain/settle | 2.0 µs | 2.7 µs | +135.6% |
| entities-relevance-saturated.medium/plain/steady | 12.18 ms | 15.29 ms | +12.1% |
| entities-relevance-saturated.medium/plain/teardown | 800.7 µs | 1.03 ms | +195.4% |
| entities-relevance-sweep.extreme/compose/burst | 165.09 ms | 196.24 ms | +60.9% |
| entities-relevance-sweep.extreme/compose/cold | 24.44 ms | 47.15 ms | +20.0% |
| entities-relevance-sweep.extreme/compose/counts | 382.41 ms | 382.41 ms | +29.2% |
| entities-relevance-sweep.extreme/compose/settle | 2.7 µs | 3.0 µs | +38.2% |
| entities-relevance-sweep.extreme/compose/steady | 134.91 ms | 189.38 ms | +29.8% |
| entities-relevance-sweep.extreme/compose/teardown | 16.80 ms | 17.69 ms | +42.8% |
| entities-relevance-sweep.extreme/memory/mounted | 13761 KiB | 13761 KiB | -0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.extreme/plain/burst | 42.97 ms | 73.61 ms | +112.2% |
| entities-relevance-sweep.extreme/plain/cold | 11.23 ms | 22.38 ms | +25.6% |
| entities-relevance-sweep.extreme/plain/settle | 3.2 µs | 3.9 µs | +120.4% |
| entities-relevance-sweep.extreme/plain/steady | 31.42 ms | 62.98 ms | +31.9% |
| entities-relevance-sweep.extreme/plain/teardown | 5.16 ms | 6.57 ms | +136.5% |
| entities-relevance-sweep.large/compose/burst | 47.18 ms | 63.66 ms | +37.3% |
| entities-relevance-sweep.large/compose/cold | 11.88 ms | 24.85 ms | +59.0% |
| entities-relevance-sweep.large/compose/counts | 136.76 ms | 136.76 ms | +37.2% |
| entities-relevance-sweep.large/compose/settle | 1.7 µs | 1.9 µs | +35.0% |
| entities-relevance-sweep.large/compose/steady | 47.58 ms | 64.63 ms | +40.3% |
| entities-relevance-sweep.large/compose/teardown | 3.48 ms | 3.76 ms | +37.0% |
| entities-relevance-sweep.large/memory/mounted | 5531 KiB | 5531 KiB | +0.0% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.large/plain/burst | 12.40 ms | 20.35 ms | +36.7% |
| entities-relevance-sweep.large/plain/cold | 4.61 ms | 7.38 ms | +99.3% |
| entities-relevance-sweep.large/plain/settle | 1.5 µs | 2.2 µs | +41.3% |
| entities-relevance-sweep.large/plain/steady | 12.77 ms | 16.90 ms | +75.0% |
| entities-relevance-sweep.large/plain/teardown | 1.29 ms | 1.73 ms | +76.0% |
| entities-relevance-sweep.medium/compose/burst | 17.86 ms | 24.40 ms | -8.5% |
| entities-relevance-sweep.medium/compose/cold | 3.98 ms | 7.06 ms | -26.5% |
| entities-relevance-sweep.medium/compose/counts | 53.88 ms | 53.88 ms | -30.6% |
| entities-relevance-sweep.medium/compose/settle | 1.3 µs | 1.9 µs | -34.2% |
| entities-relevance-sweep.medium/compose/steady | 16.04 ms | 20.22 ms | -16.7% |
| entities-relevance-sweep.medium/compose/teardown | 1.07 ms | 1.34 ms | -27.4% |
| entities-relevance-sweep.medium/memory/mounted | 2772 KiB | 2772 KiB | -0.0% |
| entities-relevance-sweep.medium/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| entities-relevance-sweep.medium/plain/burst | 3.11 ms | 7.14 ms | -27.7% |
| entities-relevance-sweep.medium/plain/cold | 1.64 ms | 3.92 ms | -3.2% |
| entities-relevance-sweep.medium/plain/settle | 0.9 µs | 1.3 µs | -45.9% |
| entities-relevance-sweep.medium/plain/steady | 3.69 ms | 5.83 ms | -18.3% |
| entities-relevance-sweep.medium/plain/teardown | 487.0 µs | 586.0 µs | -37.2% |
| entity-labels-sparse.extreme/compose/burst | 24.77 ms | 28.10 ms | -6.3% |
| entity-labels-sparse.extreme/compose/cold | 17.07 ms | 24.99 ms | -24.2% |
| entity-labels-sparse.extreme/compose/counts | 83.44 ms | 83.44 ms | -14.2% |
| entity-labels-sparse.extreme/compose/settle | 1.6 µs | 2.2 µs | +9.7% |
| entity-labels-sparse.extreme/compose/steady | 2.45 ms | 2.99 ms | -4.5% |
| entity-labels-sparse.extreme/compose/teardown | 10.93 ms | 11.57 ms | -7.8% |
| entity-labels-sparse.extreme/memory/mounted | 12717 KiB | 12717 KiB | +0.1% |
| entity-labels-sparse.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.extreme/plain/burst | 8.29 ms | 11.39 ms | +14.4% |
| entity-labels-sparse.extreme/plain/cold | 5.33 ms | 12.82 ms | -36.6% |
| entity-labels-sparse.extreme/plain/settle | 1.1 µs | 1.2 µs | +46.2% |
| entity-labels-sparse.extreme/plain/steady | 802.3 µs | 1.13 ms | +19.3% |
| entity-labels-sparse.extreme/plain/teardown | 5.84 ms | 6.08 ms | +3.2% |
| entity-labels-sparse.large/compose/burst | 10.43 ms | 12.66 ms | -13.0% |
| entity-labels-sparse.large/compose/cold | 6.61 ms | 13.40 ms | -40.0% |
| entity-labels-sparse.large/compose/counts | 31.46 ms | 31.46 ms | -14.3% |
| entity-labels-sparse.large/compose/settle | 1.2 µs | 1.6 µs | +6.0% |
| entity-labels-sparse.large/compose/steady | 1.26 ms | 1.38 ms | -6.2% |
| entity-labels-sparse.large/compose/teardown | 3.67 ms | 3.82 ms | -6.7% |
| entity-labels-sparse.large/memory/mounted | 6595 KiB | 6595 KiB | +0.1% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.large/plain/burst | 2.60 ms | 3.95 ms | -39.5% |
| entity-labels-sparse.large/plain/cold | 2.80 ms | 4.74 ms | -7.7% |
| entity-labels-sparse.large/plain/settle | 0.9 µs | 1.1 µs | +54.0% |
| entity-labels-sparse.large/plain/steady | 371.3 µs | 455.2 µs | +3.9% |
| entity-labels-sparse.large/plain/teardown | 1.61 ms | 2.16 ms | -3.7% |
| entity-labels-sparse.medium/compose/burst | 3.51 ms | 4.39 ms | -37.1% |
| entity-labels-sparse.medium/compose/cold | 3.68 ms | 6.73 ms | -34.4% |
| entity-labels-sparse.medium/compose/counts | 14.89 ms | 14.89 ms | -38.4% |
| entity-labels-sparse.medium/compose/settle | 0.7 µs | 1.0 µs | -16.5% |
| entity-labels-sparse.medium/compose/steady | 512.9 µs | 757.6 µs | -34.9% |
| entity-labels-sparse.medium/compose/teardown | 1.08 ms | 1.41 ms | -26.1% |
| entity-labels-sparse.medium/memory/mounted | 2921 KiB | 2921 KiB | -0.3% |
| entity-labels-sparse.medium/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| entity-labels-sparse.medium/plain/burst | 881.8 µs | 1.60 ms | -52.9% |
| entity-labels-sparse.medium/plain/cold | 1.21 ms | 2.11 ms | -12.4% |
| entity-labels-sparse.medium/plain/settle | 0.4 µs | 0.6 µs | -31.0% |
| entity-labels-sparse.medium/plain/steady | 129.1 µs | 138.1 µs | -39.0% |
| entity-labels-sparse.medium/plain/teardown | 326.3 µs | 446.7 µs | -37.4% |
| entity-labels.extreme/compose/burst | 25.62 ms | 31.57 ms | -31.1% |
| entity-labels.extreme/compose/cold | 16.09 ms | 23.87 ms | -34.8% |
| entity-labels.extreme/compose/counts | 86.54 ms | 86.54 ms | -30.8% |
| entity-labels.extreme/compose/settle | 1.3 µs | 2.3 µs | -43.0% |
| entity-labels.extreme/compose/steady | 13.62 ms | 15.17 ms | -36.5% |
| entity-labels.extreme/compose/teardown | 11.62 ms | 13.06 ms | -16.0% |
| entity-labels.extreme/memory/mounted | 13422 KiB | 13422 KiB | +0.1% |
| entity-labels.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entity-labels.extreme/plain/burst | 6.17 ms | 10.49 ms | -30.7% |
| entity-labels.extreme/plain/cold | 6.55 ms | 9.12 ms | -39.4% |
| entity-labels.extreme/plain/settle | 1.0 µs | 1.2 µs | -43.0% |
| entity-labels.extreme/plain/steady | 807.5 µs | 1.01 ms | -18.4% |
| entity-labels.extreme/plain/teardown | 5.18 ms | 6.32 ms | -22.4% |
| entity-labels.large/compose/burst | 12.27 ms | 14.94 ms | +2.2% |
| entity-labels.large/compose/cold | 9.62 ms | 14.23 ms | -17.8% |
| entity-labels.large/compose/counts | 49.29 ms | 49.29 ms | -11.5% |
| entity-labels.large/compose/settle | 1.2 µs | 1.7 µs | +25.5% |
| entity-labels.large/compose/steady | 7.25 ms | 8.82 ms | -18.5% |
| entity-labels.large/compose/teardown | 4.20 ms | 4.94 ms | +0.5% |
| entity-labels.large/memory/mounted | 6970 KiB | 6970 KiB | +0.1% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.large/plain/burst | 3.57 ms | 6.04 ms | -8.5% |
| entity-labels.large/plain/cold | 2.89 ms | 4.97 ms | -12.6% |
| entity-labels.large/plain/settle | 0.9 µs | 1.2 µs | +44.9% |
| entity-labels.large/plain/steady | 366.0 µs | 454.8 µs | +2.2% |
| entity-labels.large/plain/teardown | 1.74 ms | 1.92 ms | +6.0% |
| entity-labels.medium/compose/burst | 4.53 ms | 6.35 ms | -7.4% |
| entity-labels.medium/compose/cold | 3.35 ms | 5.89 ms | -10.6% |
| entity-labels.medium/compose/counts | 17.06 ms | 17.06 ms | -17.9% |
| entity-labels.medium/compose/settle | 0.8 µs | 1.0 µs | +40.1% |
| entity-labels.medium/compose/steady | 3.01 ms | 3.75 ms | -11.5% |
| entity-labels.medium/compose/teardown | 1.24 ms | 1.46 ms | -4.3% |
| entity-labels.medium/memory/mounted | 3104 KiB | 3104 KiB | +0.5% |
| entity-labels.medium/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| entity-labels.medium/plain/burst | 1.01 ms | 1.55 ms | -12.7% |
| entity-labels.medium/plain/cold | 1.48 ms | 3.90 ms | +11.6% |
| entity-labels.medium/plain/settle | 0.7 µs | 1.0 µs | +68.8% |
| entity-labels.medium/plain/steady | 163.4 µs | 222.6 µs | +0.6% |
| entity-labels.medium/plain/teardown | 444.2 µs | 671.5 µs | -1.9% |
| events/compose | 10.61 ms | 16.07 ms | +29.1% |
| events/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| events/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| events/plain | 10.06 ms | 12.62 ms | +31.1% |
| inspector.extreme/compose/burst | 7.80 ms | 7.95 ms | +41.9% |
| inspector.extreme/compose/cold | 20.22 ms | 22.31 ms | +52.3% |
| inspector.extreme/compose/counts | 36.36 ms | 36.36 ms | +52.9% |
| inspector.extreme/compose/settle | 1.0 µs | 1.5 µs | +1.6% |
| inspector.extreme/compose/steady | 228.3 µs | 248.9 µs | +47.7% |
| inspector.extreme/compose/teardown | 2.75 ms | 3.54 ms | +49.5% |
| inspector.extreme/memory/mounted | 18656 KiB | 18656 KiB | +0.0% |
| inspector.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| inspector.extreme/plain/burst | 1.73 ms | 2.15 ms | +53.4% |
| inspector.extreme/plain/cold | 6.73 ms | 12.27 ms | +29.4% |
| inspector.extreme/plain/settle | 0.7 µs | 1.1 µs | -10.6% |
| inspector.extreme/plain/steady | 78.4 µs | 100.4 µs | +13.8% |
| inspector.extreme/plain/teardown | 5.60 ms | 6.21 ms | +18.9% |
| inspector.large/compose/burst | 2.27 ms | 2.61 ms | +8.4% |
| inspector.large/compose/cold | 6.43 ms | 9.47 ms | +23.7% |
| inspector.large/compose/counts | 16.50 ms | 16.50 ms | +16.9% |
| inspector.large/compose/settle | 0.7 µs | 1.2 µs | -19.8% |
| inspector.large/compose/steady | 144.5 µs | 193.4 µs | +1.9% |
| inspector.large/compose/teardown | 971.9 µs | 1.29 ms | +18.8% |
| inspector.large/memory/mounted | 6669 KiB | 6669 KiB | +0.0% |
| inspector.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| inspector.large/plain/burst | 435.1 µs | 553.3 µs | -8.3% |
| inspector.large/plain/cold | 2.59 ms | 6.56 ms | +38.7% |
| inspector.large/plain/settle | 0.6 µs | 0.9 µs | +28.1% |
| inspector.large/plain/steady | 48.1 µs | 77.3 µs | -7.0% |
| inspector.large/plain/teardown | 1.24 ms | 1.48 ms | -5.1% |
| inspector.medium/compose/burst | 785.1 µs | 902.2 µs | -43.1% |
| inspector.medium/compose/cold | 1.54 ms | 3.09 ms | -44.8% |
| inspector.medium/compose/counts | 4.33 ms | 4.33 ms | -29.4% |
| inspector.medium/compose/settle | 0.4 µs | 0.5 µs | -16.8% |
| inspector.medium/compose/steady | 128.1 µs | 173.5 µs | -35.0% |
| inspector.medium/compose/teardown | 293.6 µs | 351.3 µs | -27.7% |
| inspector.medium/memory/mounted | 1916 KiB | 1916 KiB | +0.0% |
| inspector.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| inspector.medium/plain/burst | 152.3 µs | 211.2 µs | -42.0% |
| inspector.medium/plain/cold | 716.3 µs | 2.39 ms | -23.4% |
| inspector.medium/plain/settle | 0.3 µs | 0.3 µs | -41.8% |
| inspector.medium/plain/steady | 41.4 µs | 76.9 µs | -33.1% |
| inspector.medium/plain/teardown | 236.0 µs | 348.2 µs | -30.6% |
| keyed-append/compose | 733.5 µs | 1.29 ms | -6.7% |
| keyed-append/memory/mounted | 2321 KiB | 2321 KiB | +0.3% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-append/plain | 1.18 ms | 1.54 ms | +4.6% |
| keyed-insert/compose | 2.69 ms | 3.11 ms | +65.7% |
| keyed-insert/memory/mounted | 2305 KiB | 2305 KiB | -0.3% |
| keyed-insert/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-insert/plain | 1.79 ms | 2.14 ms | +20.7% |
| keyed-prepend/compose | 4.18 ms | 5.49 ms | +67.4% |
| keyed-prepend/memory/mounted | 2305 KiB | 2305 KiB | +0.0% |
| keyed-prepend/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-prepend/plain | 1.90 ms | 2.36 ms | +43.3% |
| keyed-remove/compose | 1.58 ms | 1.85 ms | +9.3% |
| keyed-remove/memory/mounted | 2317 KiB | 2317 KiB | +0.3% |
| keyed-remove/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-remove/plain | 1.19 ms | 1.77 ms | -1.0% |
| keyed-replace/compose | 39.33 ms | 48.19 ms | -14.5% |
| keyed-replace/memory/mounted | 2348 KiB | 2348 KiB | -0.3% |
| keyed-replace/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-replace/plain | 20.80 ms | 23.86 ms | -18.3% |
| keyed-reverse/compose | 2.94 ms | 3.22 ms | +57.5% |
| keyed-reverse/memory/mounted | 2325 KiB | 2325 KiB | +0.3% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 1.50 ms | 1.56 ms | +31.8% |
| keyed-rotate/compose | 1.60 ms | 1.69 ms | -26.6% |
| keyed-rotate/memory/mounted | 2317 KiB | 2317 KiB | -0.3% |
| keyed-rotate/memory/teardown | 8 KiB | 8 KiB | — |
| keyed-rotate/plain | 978.7 µs | 1.06 ms | -9.6% |
| keyed-shuffle/compose | 1.63 ms | 1.80 ms | -44.4% |
| keyed-shuffle/memory/mounted | 2325 KiB | 2325 KiB | +0.0% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 941.1 µs | 1.05 ms | -37.0% |
| mount-cycles/compose | 17.03 ms | 19.28 ms | -11.3% |
| mount-cycles/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| mount-cycles/plain | 11.89 ms | 14.28 ms | -20.9% |
| mount-dispose/compose | 7.85 ms | 10.48 ms | +26.2% |
| mount-dispose/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| mount-dispose/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| mount-dispose/plain | 6.79 ms | 8.85 ms | +25.4% |
| ordered-window-scroll/compose | 149.7 µs | 227.1 µs | -7.9% |
| ordered-window-scroll/memory/mounted | 1198 KiB | 1198 KiB | +0.8% |
| ordered-window-scroll/memory/teardown | 9 KiB | 9 KiB | — |
| projection-keyed-append-500/compose | 5.27 ms | 7.16 ms | -56.0% |
| projection-keyed-append-500/memory/mounted | 3402 KiB | 3402 KiB | -0.5% |
| projection-keyed-append-500/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| projection-keyed-append-500/plain | 1.76 ms | 3.78 ms | -25.0% |
| projection-observe-100/compose | 1.11 ms | 1.68 ms | +28.7% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 868.5 µs | 938.7 µs | -26.4% |
| projection-selection-500/memory/mounted | 4342 KiB | 4342 KiB | +0.0% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/plain | 123.5 µs | 155.7 µs | -13.7% |
| scene-2d.extreme/compose/burst | 19.61 ms | 32.38 ms | -19.2% |
| scene-2d.extreme/compose/cold | 7.21 ms | 13.24 ms | -34.1% |
| scene-2d.extreme/compose/counts | 145.17 ms | 145.17 ms | -37.4% |
| scene-2d.extreme/compose/settle | 1.7 µs | 2.3 µs | -20.0% |
| scene-2d.extreme/compose/steady | 56.84 ms | 71.05 ms | -21.0% |
| scene-2d.extreme/compose/teardown | 981.9 µs | 1.05 ms | -22.7% |
| scene-2d.extreme/memory/mounted | 10248 KiB | 10248 KiB | +0.1% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.extreme/plain/burst | 6.61 ms | 13.23 ms | -29.6% |
| scene-2d.extreme/plain/cold | 1.05 ms | 4.96 ms | -30.3% |
| scene-2d.extreme/plain/settle | 1.4 µs | 1.7 µs | -35.0% |
| scene-2d.extreme/plain/steady | 33.51 ms | 35.79 ms | -22.7% |
| scene-2d.extreme/plain/teardown | 585.3 µs | 724.2 µs | -6.5% |
| scene-2d.large/compose/burst | 24.31 ms | 30.80 ms | +24.9% |
| scene-2d.large/compose/cold | 4.74 ms | 12.49 ms | +31.8% |
| scene-2d.large/compose/counts | 134.02 ms | 134.02 ms | -0.0% |
| scene-2d.large/compose/settle | 2.3 µs | 2.7 µs | +94.2% |
| scene-2d.large/compose/steady | 56.20 ms | 59.62 ms | -4.8% |
| scene-2d.large/compose/teardown | 1.17 ms | 1.84 ms | +67.0% |
| scene-2d.large/memory/mounted | 4271 KiB | 4271 KiB | +0.0% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.large/plain/burst | 9.21 ms | 11.31 ms | +62.6% |
| scene-2d.large/plain/cold | 1.30 ms | 4.63 ms | +29.7% |
| scene-2d.large/plain/settle | 2.1 µs | 2.4 µs | +71.8% |
| scene-2d.large/plain/steady | 35.29 ms | 41.81 ms | +4.1% |
| scene-2d.large/plain/teardown | 621.3 µs | 952.5 µs | +73.2% |
| scene-2d.medium/compose/burst | 17.36 ms | 20.53 ms | -11.3% |
| scene-2d.medium/compose/cold | 2.53 ms | 5.04 ms | -26.9% |
| scene-2d.medium/compose/counts | 93.63 ms | 93.63 ms | -27.1% |
| scene-2d.medium/compose/settle | 1.3 µs | 1.7 µs | -25.0% |
| scene-2d.medium/compose/steady | 40.00 ms | 42.19 ms | -21.1% |
| scene-2d.medium/compose/teardown | 732.8 µs | 1.29 ms | -29.7% |
| scene-2d.medium/memory/mounted | 2358 KiB | 2358 KiB | +0.0% |
| scene-2d.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.medium/plain/burst | 4.07 ms | 6.59 ms | -40.9% |
| scene-2d.medium/plain/cold | 876.4 µs | 1.91 ms | -39.0% |
| scene-2d.medium/plain/settle | 1.0 µs | 1.3 µs | -34.5% |
| scene-2d.medium/plain/steady | 25.60 ms | 29.28 ms | -17.5% |
| scene-2d.medium/plain/teardown | 307.8 µs | 487.0 µs | -34.5% |
| scene-3d/compose | 4.81 ms | 6.05 ms | -26.9% |
| scene-3d/memory/mounted | 1357 KiB | 1357 KiB | +0.0% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | — |
| scene-3d/plain | 2.69 ms | 3.45 ms | -0.7% |
| session-cycle.extreme/compose/burst | 119.04 ms | 143.56 ms | -4.1% |
| session-cycle.extreme/compose/cold | 4.1 µs | 6.7 µs | -18.5% |
| session-cycle.extreme/compose/counts | 259.01 ms | 259.01 ms | -26.2% |
| session-cycle.extreme/compose/settle | 1.9 µs | 3.2 µs | -16.8% |
| session-cycle.extreme/compose/steady | 120.61 ms | 206.20 ms | -48.5% |
| session-cycle.extreme/compose/teardown | 1.6 µs | 2.5 µs | -47.7% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | -80.0% |
| session-cycle.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.extreme/plain/burst | 99.37 ms | 139.74 ms | -4.6% |
| session-cycle.extreme/plain/cold | 4.0 µs | 5.3 µs | -17.5% |
| session-cycle.extreme/plain/settle | 2.0 µs | 2.4 µs | -18.4% |
| session-cycle.extreme/plain/steady | 156.25 ms | 207.02 ms | -25.2% |
| session-cycle.extreme/plain/teardown | 1.9 µs | 2.2 µs | -33.9% |
| session-cycle.large/compose/burst | 36.55 ms | 46.35 ms | -33.5% |
| session-cycle.large/compose/cold | 3.7 µs | 4.9 µs | -19.8% |
| session-cycle.large/compose/counts | 100.74 ms | 100.74 ms | -20.8% |
| session-cycle.large/compose/settle | 1.6 µs | 1.9 µs | -28.1% |
| session-cycle.large/compose/steady | 54.42 ms | 69.05 ms | -15.1% |
| session-cycle.large/compose/teardown | 1.8 µs | 2.4 µs | -25.1% |
| session-cycle.large/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 36.39 ms | 50.35 ms | +4.1% |
| session-cycle.large/plain/cold | 3.7 µs | 5.0 µs | -24.9% |
| session-cycle.large/plain/settle | 1.5 µs | 2.0 µs | -38.0% |
| session-cycle.large/plain/steady | 51.87 ms | 71.09 ms | -27.4% |
| session-cycle.large/plain/teardown | 1.6 µs | 2.3 µs | -42.1% |
| session-cycle.medium/compose/burst | 12.84 ms | 29.51 ms | +82.6% |
| session-cycle.medium/compose/cold | 4.4 µs | 7.2 µs | +129.9% |
| session-cycle.medium/compose/counts | 34.55 ms | 34.55 ms | +29.3% |
| session-cycle.medium/compose/settle | 1.9 µs | 7.4 µs | +110.8% |
| session-cycle.medium/compose/steady | 22.50 ms | 40.03 ms | +48.1% |
| session-cycle.medium/compose/teardown | 2.2 µs | 2.6 µs | +140.6% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 11.58 ms | 16.65 ms | +85.8% |
| session-cycle.medium/plain/cold | 4.5 µs | 13.0 µs | +128.2% |
| session-cycle.medium/plain/settle | 1.7 µs | 2.5 µs | +74.3% |
| session-cycle.medium/plain/steady | 15.57 ms | 21.28 ms | +42.4% |
| session-cycle.medium/plain/teardown | 1.9 µs | 2.5 µs | +118.5% |
| spatial-scene.extreme/compose/burst | 104.69 ms | 118.94 ms | -5.5% |
| spatial-scene.extreme/compose/cold | 7.70 ms | 18.60 ms | -10.2% |
| spatial-scene.extreme/compose/counts | 179.21 ms | 179.21 ms | -8.0% |
| spatial-scene.extreme/compose/settle | 1.5 µs | 2.0 µs | -14.7% |
| spatial-scene.extreme/compose/steady | 39.74 ms | 45.45 ms | -4.9% |
| spatial-scene.extreme/compose/teardown | 3.99 ms | 4.76 ms | +37.0% |
| spatial-scene.extreme/memory/mounted | 8108 KiB | 8108 KiB | +28.9% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.extreme/plain/burst | 44.15 ms | 50.62 ms | -1.4% |
| spatial-scene.extreme/plain/cold | 2.13 ms | 6.66 ms | -30.2% |
| spatial-scene.extreme/plain/settle | 1.8 µs | 2.6 µs | -4.2% |
| spatial-scene.extreme/plain/steady | 55.22 ms | 63.60 ms | -17.0% |
| spatial-scene.extreme/plain/teardown | 1.86 ms | 2.37 ms | +59.2% |
| spatial-scene.large/compose/burst | 29.86 ms | 31.51 ms | +27.3% |
| spatial-scene.large/compose/cold | 2.30 ms | 4.83 ms | +13.8% |
| spatial-scene.large/compose/counts | 50.10 ms | 50.10 ms | +7.2% |
| spatial-scene.large/compose/settle | 1.9 µs | 2.5 µs | +105.4% |
| spatial-scene.large/compose/steady | 11.93 ms | 13.62 ms | -8.4% |
| spatial-scene.large/compose/teardown | 713.2 µs | 1.85 ms | +20.2% |
| spatial-scene.large/memory/mounted | 1849 KiB | 1849 KiB | -0.4% |
| spatial-scene.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.large/plain/burst | 11.33 ms | 15.68 ms | +19.2% |
| spatial-scene.large/plain/cold | 1.66 ms | 2.39 ms | +141.8% |
| spatial-scene.large/plain/settle | 1.9 µs | 2.8 µs | +98.9% |
| spatial-scene.large/plain/steady | 15.86 ms | 19.65 ms | -4.6% |
| spatial-scene.large/plain/teardown | 291.5 µs | 732.4 µs | +27.2% |
| spatial-scene.medium/compose/burst | 11.48 ms | 18.19 ms | +13.3% |
| spatial-scene.medium/compose/cold | 1.32 ms | 3.36 ms | +24.7% |
| spatial-scene.medium/compose/counts | 35.01 ms | 35.01 ms | +23.9% |
| spatial-scene.medium/compose/settle | 1.3 µs | 1.9 µs | -25.7% |
| spatial-scene.medium/compose/steady | 10.13 ms | 11.95 ms | +45.7% |
| spatial-scene.medium/compose/teardown | 344.7 µs | 470.1 µs | +22.1% |
| spatial-scene.medium/memory/mounted | 733 KiB | 733 KiB | +0.0% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 5.62 ms | 6.96 ms | +10.1% |
| spatial-scene.medium/plain/cold | 452.7 µs | 838.3 µs | +19.6% |
| spatial-scene.medium/plain/settle | 0.9 µs | 1.6 µs | -17.0% |
| spatial-scene.medium/plain/steady | 9.07 ms | 10.07 ms | +21.9% |
| spatial-scene.medium/plain/teardown | 114.3 µs | 158.3 µs | +12.8% |
| status-panel/compose | 378.3 µs | 441.2 µs | -6.7% |
| status-panel/memory/mounted | 42 KiB | 42 KiB | +0.0% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 56.8 µs | 64.1 µs | -34.7% |
| unwind/compose | 3.08 ms | 6.46 ms | -22.7% |
| unwind/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| unwind/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| unwind/plain | 2.85 ms | 3.91 ms | -14.2% |
| update-batched/compose | 1.28 ms | 1.37 ms | -21.8% |
| update-batched/memory/mounted | 2017 KiB | 2017 KiB | +0.0% |
| update-batched/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| update-batched/plain | 582.2 µs | 589.5 µs | -12.9% |
| update-fanout/compose | 932.6 µs | 970.4 µs | -51.1% |
| update-fanout/memory/mounted | 1989 KiB | 1989 KiB | +0.4% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 523.9 µs | 561.3 µs | -48.9% |
| update-leaf/compose | 41.5 µs | 46.8 µs | +41.0% |
| update-leaf/memory/mounted | 3019 KiB | 3019 KiB | +0.0% |
| update-leaf/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-leaf/plain | 16.8 µs | 18.8 µs | +17.7% |
| update-repeated/compose | 175.8 µs | 189.9 µs | -17.7% |
| update-repeated/memory/mounted | 8 KiB | 8 KiB | -52.9% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | — |
| update-repeated/plain | 28.2 µs | 47.7 µs | -18.6% |
| virtual-filtered-list.extreme/compose/burst | 790.66 ms | 893.63 ms | -2.0% |
| virtual-filtered-list.extreme/compose/cold | 449.65 ms | 487.74 ms | -10.2% |
| virtual-filtered-list.extreme/compose/counts | 1258.13 ms | 1258.13 ms | -5.3% |
| virtual-filtered-list.extreme/compose/settle | 2.7 µs | 3.3 µs | +45.0% |
| virtual-filtered-list.extreme/compose/steady | 10.19 ms | 13.75 ms | -20.7% |
| virtual-filtered-list.extreme/compose/teardown | 803.7 µs | 1.19 ms | +29.0% |
| virtual-filtered-list.extreme/memory/mounted | 29163 KiB | 29163 KiB | +0.0% |
| virtual-filtered-list.extreme/memory/teardown | 8 KiB | 8 KiB | -50.0% |
| virtual-filtered-list.extreme/plain/burst | 685.54 ms | 717.55 ms | -8.7% |
| virtual-filtered-list.extreme/plain/cold | 432.32 ms | 444.24 ms | -8.1% |
| virtual-filtered-list.extreme/plain/settle | 2.7 µs | 3.2 µs | +26.7% |
| virtual-filtered-list.extreme/plain/steady | 6.95 ms | 10.47 ms | -32.8% |
| virtual-filtered-list.extreme/plain/teardown | 262.1 µs | 624.0 µs | +31.1% |
| virtual-filtered-list.large/compose/burst | 122.10 ms | 126.27 ms | +41.2% |
| virtual-filtered-list.large/compose/cold | 74.13 ms | 78.33 ms | +50.8% |
| virtual-filtered-list.large/compose/counts | 220.42 ms | 220.42 ms | +47.8% |
| virtual-filtered-list.large/compose/settle | 1.5 µs | 1.9 µs | -5.2% |
| virtual-filtered-list.large/compose/steady | 13.54 ms | 18.76 ms | +61.3% |
| virtual-filtered-list.large/compose/teardown | 369.6 µs | 525.5 µs | +40.5% |
| virtual-filtered-list.large/memory/mounted | 6516 KiB | 6516 KiB | -0.1% |
| virtual-filtered-list.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.large/plain/burst | 111.02 ms | 112.22 ms | +49.0% |
| virtual-filtered-list.large/plain/cold | 69.81 ms | 73.97 ms | +49.3% |
| virtual-filtered-list.large/plain/settle | 1.3 µs | 2.0 µs | -12.4% |
| virtual-filtered-list.large/plain/steady | 7.68 ms | 9.64 ms | +40.5% |
| virtual-filtered-list.large/plain/teardown | 109.1 µs | 156.2 µs | +33.8% |
| virtual-filtered-list.medium/compose/burst | 21.72 ms | 32.01 ms | +34.0% |
| virtual-filtered-list.medium/compose/cold | 8.79 ms | 14.45 ms | +8.9% |
| virtual-filtered-list.medium/compose/counts | 43.60 ms | 43.60 ms | +20.5% |
| virtual-filtered-list.medium/compose/settle | 2.7 µs | 3.2 µs | +218.1% |
| virtual-filtered-list.medium/compose/steady | 9.71 ms | 15.02 ms | +35.8% |
| virtual-filtered-list.medium/compose/teardown | 186.8 µs | 325.6 µs | +31.8% |
| virtual-filtered-list.medium/memory/mounted | 1658 KiB | 1658 KiB | +0.0% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| virtual-filtered-list.medium/plain/burst | 13.68 ms | 15.78 ms | +7.6% |
| virtual-filtered-list.medium/plain/cold | 7.59 ms | 8.80 ms | +6.0% |
| virtual-filtered-list.medium/plain/settle | 2.0 µs | 2.5 µs | +118.0% |
| virtual-filtered-list.medium/plain/steady | 4.42 ms | 5.90 ms | +19.6% |
| virtual-filtered-list.medium/plain/teardown | 48.6 µs | 126.4 µs | +7.2% |

## Trends over the last 13 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 13
    line [5309.1, 3930.7, 2825.2, 2889.8, 5398.3, 5340.9, 2889.3, 3949.1, 4010.2, 2887.2, 2422.0, 5372.7, 2812.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [3258.4, 4532.7, 4595.4, 4462.2, 6154.1, 4583.6, 3610.5, 5235.6, 4574.0, 7469.1, 5290.9, 4559.3, 6545.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [6300.8, 6879.1, 5534.5, 7403.3, 9660.9, 8303.3, 8269.2, 8332.9, 6732.3, 14313.2, 9015.3, 7776.9, 11053.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [39322.4, 39055.0, 40096.3, 42568.6, 58481.7, 42099.3, 45164.2, 56752.8, 41038.2, 120134.3, 62949.3, 43570.9, 71232.5]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.5, 0.9, 0.9, 0.7, 0.8, 0.8, 0.9, 0.8, 0.8, 1.3, 0.8, 0.7, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [12225.0, 13538.2, 13764.1, 13756.1, 20383.8, 14067.6, 13407.7, 19373.5, 13918.6, 27609.3, 19240.1, 13774.8, 25700.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1139.8, 1618.4, 1664.9, 1790.5, 2328.2, 1806.3, 2459.8, 2247.2, 1837.1, 3396.0, 2487.6, 1911.6, 2607.9]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [2531.8, 1775.5, 1773.1, 3204.3, 1765.5, 1761.2, 1748.9, 1545.3, 1760.8, 1733.5, 3345.1, 2469.9, 1780.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [3507.7, 3820.0, 4369.6, 5967.2, 3478.5, 3610.3, 3596.0, 3139.5, 3130.2, 2785.1, 5632.8, 4706.5, 3669.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [42614.6, 29082.1, 30741.2, 53890.6, 27973.1, 29279.3, 29768.0, 25558.2, 29536.8, 27450.8, 49704.0, 43213.9, 31063.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.6, 0.7, 0.8, 0.8, 0.5, 0.5, 1.2, 0.9, 0.7, 0.5, 1.2, 0.7, 0.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [15652.8, 10726.8, 10772.6, 20843.1, 10657.6, 10766.2, 10171.0, 9199.3, 10895.6, 10541.2, 20945.7, 14978.1, 10828.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [907.6, 734.1, 840.2, 1241.4, 892.9, 759.3, 1221.8, 967.4, 910.4, 722.7, 1485.9, 1029.4, 895.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [855.0, 1082.2, 597.2, 599.4, 503.3, 1125.6, 870.7, 576.5, 1086.1, 593.4, 730.2, 665.4, 1124.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [2012.2, 1484.5, 980.0, 1275.9, 1128.4, 1745.1, 1403.7, 1071.5, 1951.6, 917.9, 1108.5, 1294.3, 1718.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [17411.7, 20674.8, 11676.3, 11807.6, 10119.4, 20374.7, 16265.5, 11655.7, 18896.5, 10782.8, 13108.4, 13462.1, 21278.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.0, 0.6, 0.5, 0.4, 0.3, 0.7, 0.8, 0.4, 0.5, 0.4, 0.5, 0.7, 0.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [5968.8, 7851.1, 4546.6, 4426.5, 3752.4, 7943.2, 5837.6, 4187.2, 7803.8, 4399.6, 5197.7, 4722.4, 7997.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [486.5, 349.8, 220.2, 217.4, 312.8, 420.7, 407.1, 310.3, 323.4, 199.5, 248.0, 395.2, 433.5]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 13
    line [2500.0, 2445.7, 2552.2, 2584.1, 4410.4, 2442.2, 3214.0, 3086.5, 2341.2, 6094.6, 3957.7, 2303.1, 3740.2]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 13
    line [625.7, 593.2, 553.0, 541.3, 741.3, 552.9, 662.3, 655.8, 610.9, 539.4, 735.7, 511.7, 823.2]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 13
    line [6577.0, 7311.7, 7794.2, 5376.9, 5041.7, 7658.2, 5213.0, 6442.6, 4782.9, 5436.7, 8283.1, 6862.1, 4519.9]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 13
    line [110736.8, 92567.8, 107819.9, 84935.0, 73265.0, 57387.2, 93681.0, 72747.4, 64789.3, 90224.7, 75789.6, 59104.5, 70578.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [741803.2, 833069.7, 646100.1, 544074.5, 609450.8, 913182.2, 891603.3, 679370.2, 779932.8, 611640.2, 657485.6, 850679.6, 940324.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [448922.9, 495198.1, 366116.4, 319854.6, 380590.7, 540140.9, 523962.3, 400482.2, 459785.1, 356205.7, 399061.9, 499963.0, 556467.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [1261835.8, 1380213.8, 1048610.2, 880494.6, 1098730.0, 1432804.5, 1428603.3, 1225374.9, 1240594.6, 1033471.6, 1116829.6, 1389484.9, 1508526.9]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.4, 2.2, 3.1, 1.3, 2.4, 2.0, 2.6, 2.3, 1.8, 2.2, 2.1, 2.5, 2.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [12042.9, 16924.0, 9783.0, 8745.2, 8969.9, 16735.5, 12085.9, 9307.1, 16560.8, 9957.6, 12176.6, 10981.3, 18304.7]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1297.7, 1490.0, 1240.3, 1151.5, 1389.2, 1690.5, 1559.3, 1280.5, 1368.5, 1375.4, 1271.7, 1851.5, 1739.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [107366.7, 90474.6, 91154.9, 141199.7, 94850.2, 91957.5, 115254.5, 98316.5, 95769.2, 90974.1, 145418.4, 114126.4, 94578.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [60597.7, 50873.8, 50626.4, 78694.9, 52600.9, 50924.4, 61320.0, 52395.9, 52297.7, 50151.7, 76918.6, 60331.9, 50420.4]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [187195.8, 155968.0, 159034.9, 245684.3, 163555.2, 155939.9, 188197.1, 166840.0, 166779.4, 156978.3, 258606.3, 201145.9, 160677.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.7, 1.2, 1.7, 1.9, 1.9, 1.3, 2.3, 2.2, 2.1, 1.0, 1.7, 1.9, 1.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [9406.9, 7679.9, 9842.1, 16109.3, 8295.5, 7951.0, 9390.3, 7845.4, 8462.9, 8059.4, 13819.2, 10434.9, 8932.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [494.4, 467.0, 483.7, 648.6, 526.3, 489.5, 688.0, 511.8, 499.4, 461.9, 801.3, 514.4, 499.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [37079.7, 42528.1, 41736.2, 43197.1, 59212.9, 44728.1, 43786.3, 50766.2, 42018.2, 62325.5, 51459.2, 42216.5, 61331.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [20437.5, 22692.4, 22261.8, 23207.3, 32563.6, 23058.3, 23307.0, 27791.2, 23270.8, 34722.0, 28605.6, 22570.1, 33955.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [67948.5, 86389.4, 83366.7, 86380.5, 117779.3, 87554.3, 85865.7, 99412.0, 86191.5, 152867.5, 99994.0, 85752.4, 124630.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.7, 1.2, 1.3, 1.7, 1.5, 1.7, 2.4, 1.5, 1.2, 1.1, 1.5, 1.0, 1.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [6830.0, 9426.0, 8612.6, 9083.6, 10443.2, 8751.1, 8701.6, 8653.7, 9200.4, 13209.5, 9620.4, 8061.7, 13874.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [189.7, 227.9, 241.1, 261.6, 322.1, 251.5, 272.4, 278.2, 244.8, 353.7, 287.9, 235.9, 351.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [15859.4, 11369.8, 11380.2, 10023.3, 13591.9, 15861.7, 10279.1, 10999.9, 15345.4, 10452.7, 8071.1, 15091.7, 10159.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [617.0, 395.0, 402.7, 337.7, 481.3, 529.5, 348.7, 395.0, 497.6, 364.6, 323.4, 529.7, 425.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [19888.8, 17984.6, 15943.5, 16606.2, 21599.4, 22249.6, 15134.0, 18286.4, 22964.3, 14616.1, 14013.9, 26521.6, 18392.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.8, 0.7, 1.1, 0.8, 0.6, 0.7, 0.7, 0.7, 1.5, 0.8, 0.6, 0.8, 1.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [1031.3, 809.0, 611.3, 626.9, 1000.3, 1037.7, 615.4, 818.5, 820.4, 632.2, 521.2, 1014.1, 610.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [534.2, 427.7, 383.1, 382.9, 503.3, 532.2, 350.0, 437.7, 570.7, 387.6, 311.9, 581.5, 451.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [5969.8, 4400.4, 4461.2, 8933.1, 5521.3, 5107.6, 5579.6, 4951.9, 5819.1, 5942.8, 7685.4, 5941.9, 5087.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [267.1, 244.0, 228.0, 361.3, 302.1, 226.9, 297.5, 236.0, 255.9, 258.2, 341.1, 257.7, 233.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [11158.1, 7452.1, 8912.4, 14389.0, 9160.6, 8319.2, 8571.0, 7723.4, 9202.5, 8972.0, 12873.6, 11701.4, 8945.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.6, 0.9, 0.9, 0.9, 0.8, 0.8, 1.0, 0.8, 0.9, 0.7, 0.7, 0.5, 0.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [832.7, 605.9, 629.7, 1003.8, 632.3, 619.4, 561.3, 547.5, 629.9, 619.8, 1011.2, 813.7, 625.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [214.7, 181.6, 184.6, 323.0, 213.7, 196.3, 201.4, 171.2, 216.5, 190.2, 268.4, 208.5, 202.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [2465.9, 3169.8, 1842.2, 2099.2, 1900.7, 2866.6, 2383.3, 1879.0, 2999.9, 1785.5, 2299.6, 2368.6, 3996.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [205.7, 227.7, 167.8, 169.0, 155.6, 230.9, 250.7, 137.0, 214.1, 177.1, 194.8, 177.2, 246.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [4367.6, 5450.8, 3653.4, 4617.8, 4004.6, 7072.1, 5991.4, 4587.4, 6257.0, 4495.3, 4954.5, 5818.5, 7519.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.6, 0.6, 1.0, 0.7, 0.4, 0.6, 0.7, 0.5, 0.5, 0.7, 0.7, 0.6, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [836.2, 1000.5, 638.5, 626.6, 527.0, 1020.5, 814.2, 604.7, 995.9, 616.8, 753.7, 679.3, 1010.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [102.9, 118.0, 89.7, 94.8, 76.9, 120.6, 108.2, 82.0, 123.0, 90.0, 101.1, 102.1, 138.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [54152.9, 38892.5, 45185.3, 47142.3, 44867.9, 31397.6, 39200.5, 50196.7, 36431.0, 42546.9, 36291.6, 34259.3, 49367.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [36900.6, 31896.7, 31671.4, 40341.1, 25078.3, 18439.5, 21339.1, 31680.3, 28290.8, 22320.3, 24874.4, 22165.2, 31760.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [231825.1, 148883.4, 168242.3, 204527.4, 174981.4, 122423.0, 160334.4, 211279.0, 152234.9, 152910.8, 154673.8, 139183.8, 211262.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.1, 1.6, 1.8, 1.6, 1.8, 1.0, 1.6, 1.5, 1.6, 1.8, 1.4, 1.2, 2.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [65539.5, 39402.9, 49010.2, 49698.6, 47417.8, 36267.6, 42756.6, 50476.2, 41426.7, 36772.7, 37608.7, 39507.6, 50609.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1840.1, 1039.8, 1397.4, 1330.3, 1197.5, 925.1, 1010.6, 1288.9, 1052.9, 1161.2, 1059.3, 915.9, 1561.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [8829.0, 11203.0, 9607.5, 10546.9, 14139.4, 10773.1, 14727.3, 12834.0, 9835.7, 18742.5, 15048.5, 9443.8, 15542.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [7156.8, 6599.3, 7889.1, 7969.4, 10691.0, 8874.9, 9243.8, 10777.9, 7219.0, 17143.6, 10478.4, 7540.8, 13116.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [32372.8, 41535.4, 40845.1, 44895.3, 62387.0, 46987.1, 62155.2, 50839.7, 42945.5, 85083.4, 58528.3, 45418.7, 64446.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.8, 1.2, 1.1, 1.2, 1.1, 1.2, 2.2, 1.0, 0.9, 1.9, 1.6, 1.0, 1.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [8861.5, 12010.3, 11616.5, 12986.4, 17159.6, 13330.2, 15768.3, 13153.6, 11997.0, 25199.7, 14455.0, 12753.3, 17381.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [249.7, 298.8, 297.1, 322.5, 398.0, 312.6, 516.8, 355.1, 271.2, 696.8, 409.3, 299.1, 490.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [6648.1, 8948.4, 5421.7, 4786.0, 6755.3, 8499.6, 6643.7, 5869.4, 8348.5, 5599.3, 6273.7, 6629.6, 10202.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [4388.3, 7160.6, 5002.4, 3189.6, 3711.4, 5687.6, 5488.3, 3834.7, 4892.1, 3118.1, 3658.0, 4324.8, 5753.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [27526.7, 39401.4, 30670.0, 27233.4, 26786.3, 45576.4, 34871.8, 28292.1, 39239.1, 28813.5, 32579.5, 32963.3, 40697.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.1, 1.1, 1.0, 0.8, 1.6, 1.5, 1.8, 0.9, 0.6, 0.8, 0.8, 1.7, 1.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [6512.3, 8710.6, 5612.2, 4949.7, 5137.2, 9536.1, 7468.3, 4866.8, 7951.6, 5078.7, 5636.1, 6060.4, 9719.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [186.7, 261.4, 188.8, 150.9, 191.4, 293.9, 244.0, 153.7, 219.2, 162.4, 171.1, 218.1, 313.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [32152.0, 32352.8, 30723.8, 34186.0, 43302.2, 34715.8, 37871.9, 35328.9, 36157.1, 56625.8, 39923.0, 34483.1, 39495.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [18926.3, 18025.8, 18617.9, 20286.8, 31043.0, 23756.6, 27619.5, 25221.4, 18321.9, 30751.4, 25238.1, 18531.9, 27518.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [235510.7, 220474.6, 233726.3, 263457.0, 302463.8, 260502.7, 297022.3, 259628.2, 221588.7, 352011.3, 284070.4, 236569.2, 300555.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.7, 1.9, 1.4, 2.0, 1.6, 1.9, 2.2, 1.7, 1.7, 1.9, 2.0, 2.1, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [110593.1, 123523.4, 120306.0, 135736.9, 141865.3, 133452.1, 126370.4, 131789.5, 115591.0, 159528.2, 132736.3, 122790.1, 145724.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [840.0, 950.1, 941.4, 1010.6, 1164.9, 1037.5, 1322.3, 1073.9, 975.0, 1315.7, 1088.0, 944.8, 1205.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [19771.0, 13105.3, 15625.6, 18647.1, 14850.5, 10093.8, 11044.8, 20093.1, 12484.4, 11099.8, 12403.0, 13007.2, 18826.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [11531.2, 11559.5, 10430.0, 11043.5, 11084.3, 7482.6, 7032.2, 11654.3, 9712.5, 7590.3, 8648.4, 7248.0, 10164.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [138481.5, 95590.1, 110374.4, 118134.7, 106454.0, 77108.3, 85361.1, 123803.6, 88244.0, 77244.5, 89245.5, 79666.8, 109341.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.8, 2.0, 1.3, 1.3, 1.6, 0.9, 1.0, 1.6, 1.1, 1.9, 1.1, 1.3, 2.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [63489.7, 42617.3, 48311.1, 53591.3, 50617.4, 35360.4, 37367.6, 59986.4, 43149.7, 35119.5, 41615.0, 42421.7, 50483.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [598.3, 385.9, 475.5, 479.2, 436.2, 305.4, 320.7, 595.3, 355.8, 312.6, 372.4, 353.0, 542.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [7274.4, 5968.9, 5774.0, 9975.6, 6488.2, 5928.9, 8448.6, 6735.7, 8550.0, 6048.4, 8705.5, 7766.2, 6346.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [4498.9, 3389.8, 3180.7, 7014.3, 3477.8, 3294.9, 4997.8, 3847.1, 4271.4, 3199.5, 6710.2, 4354.4, 4990.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [47630.5, 43461.1, 42686.5, 71245.1, 50559.2, 48359.3, 52657.6, 43824.3, 52746.7, 47719.0, 69642.8, 46708.1, 50225.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.2, 1.1, 1.0, 1.4, 1.1, 0.9, 1.9, 1.6, 1.4, 0.8, 1.1, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [19165.7, 17078.7, 16195.7, 24764.9, 16821.1, 16917.1, 18024.3, 16758.4, 17967.8, 15256.1, 25482.7, 17738.3, 17767.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [227.6, 185.0, 192.4, 323.1, 207.1, 192.1, 232.0, 224.2, 235.0, 180.1, 276.4, 226.2, 213.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [47282.1, 39873.7, 41379.4, 55880.8, 44932.0, 41077.9, 54022.0, 45350.0, 48427.9, 41625.4, 59143.8, 46980.9, 45743.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [30851.5, 17725.6, 23982.8, 38074.2, 28499.3, 25924.0, 21550.6, 19444.7, 19897.2, 18202.2, 30009.8, 29692.2, 19391.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [217514.2, 163017.7, 181183.2, 254528.0, 190586.6, 167744.9, 198406.4, 186747.7, 200696.0, 171470.7, 268874.5, 224180.2, 191393.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.2, 1.5, 1.9, 1.7, 2.2, 1.3, 2.2, 1.9, 2.1, 1.4, 1.7, 1.7, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [72057.9, 67266.9, 73735.7, 90642.7, 79375.2, 72383.9, 83532.0, 67182.9, 87977.7, 69572.0, 95695.7, 74627.0, 82430.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1221.8, 1013.4, 1116.9, 1484.1, 1312.3, 1086.1, 1512.6, 1337.8, 1304.5, 1078.2, 1491.6, 1206.0, 1276.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [14497.1, 15063.9, 12724.1, 10633.5, 10739.4, 17596.1, 14340.2, 11467.7, 15262.8, 12053.3, 13224.1, 14796.2, 16392.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [10648.3, 12250.2, 7900.3, 7148.0, 8213.0, 13118.5, 9569.5, 7945.8, 10696.4, 8536.8, 9564.9, 9065.7, 11329.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [82788.8, 102189.2, 68158.2, 69677.4, 64984.2, 104550.3, 82843.3, 62043.7, 90708.8, 72062.7, 75650.8, 85542.7, 106908.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.0, 1.8, 1.6, 1.1, 1.4, 1.6, 1.7, 1.4, 1.0, 1.4, 1.0, 2.1, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [26448.7, 31174.5, 24215.6, 21323.6, 17910.0, 34109.7, 27687.6, 18401.6, 28075.5, 25360.9, 24789.5, 26479.5, 32620.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [413.7, 438.2, 354.6, 313.6, 266.8, 482.9, 445.3, 314.2, 439.1, 333.6, 335.2, 415.0, 482.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [4432.0, 6096.5, 5293.2, 6583.9, 8528.7, 6546.9, 7073.0, 7884.6, 5667.9, 8973.8, 8383.7, 6256.1, 8892.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [3171.3, 3527.2, 3206.4, 3590.1, 5190.5, 3758.8, 3852.2, 4681.1, 3531.7, 6953.7, 6157.1, 3154.1, 5605.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [20153.5, 29228.1, 29605.3, 32019.2, 38802.6, 28663.0, 34928.2, 35016.5, 28270.5, 50630.2, 37891.5, 28490.5, 44088.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.8, 1.0, 1.0, 1.0, 1.0, 0.9, 2.1, 0.8, 0.8, 1.6, 1.2, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [7376.7, 8990.8, 9108.4, 9358.4, 12963.4, 9426.3, 11610.5, 11861.7, 10091.8, 15215.0, 12808.0, 8943.3, 15066.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [130.3, 162.1, 174.1, 173.5, 222.6, 175.0, 246.7, 204.0, 182.6, 276.9, 230.3, 161.7, 257.2]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [15580.6, 20270.6, 15467.3, 19165.8, 8471.7, 16199.7, 13568.5, 14938.7, 16810.8, 13367.5, 17940.0, 20069.3, 17592.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [92065.5, 96593.1, 115131.3, 105560.3, 74542.3, 113119.3, 86302.0, 109133.0, 74891.2, 88996.5, 111571.8, 113672.1, 83632.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [314246.7, 304359.4, 353318.6, 319106.2, 194686.2, 354101.7, 280553.3, 301678.8, 216758.7, 276600.1, 362772.3, 329341.6, 304127.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.0, 2.3, 1.7, 2.1, 1.3, 1.5, 1.5, 1.7, 1.2, 1.5, 1.7, 2.0, 1.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [85114.5, 86145.4, 83442.4, 94815.6, 49461.7, 91811.7, 78353.5, 83838.3, 63078.4, 74390.6, 101326.8, 100860.3, 76701.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [57234.6, 57364.2, 50976.0, 62707.2, 35919.0, 51968.9, 50848.6, 57763.4, 38092.1, 50846.2, 60341.0, 63469.6, 53407.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [7439.6, 7781.5, 7894.2, 9254.7, 8970.8, 7855.9, 6167.6, 5785.6, 8421.4, 8033.1, 9801.1, 7301.7, 8712.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [33029.2, 29556.5, 30212.6, 42716.2, 31301.9, 28162.7, 34370.3, 33054.1, 34162.4, 29185.6, 41064.1, 33624.0, 32386.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [135531.8, 117804.6, 122729.5, 163778.0, 123227.4, 108135.4, 124291.4, 110701.2, 126449.5, 109220.8, 174879.7, 133129.1, 126822.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.5, 1.2, 1.3, 1.5, 1.7, 1.0, 1.8, 1.8, 2.0, 1.1, 1.5, 1.4, 1.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [37117.6, 34009.4, 34700.5, 55052.8, 41657.6, 33780.0, 40048.3, 35461.9, 40259.8, 34714.3, 55954.4, 38493.3, 39969.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [13188.6, 11168.8, 11285.8, 16826.3, 15888.8, 11180.9, 18027.9, 16210.8, 16298.4, 12428.8, 18310.4, 15187.1, 15734.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [5859.2, 7296.3, 6313.2, 4939.8, 4089.3, 7812.0, 6225.2, 4379.6, 6739.4, 5498.5, 5803.1, 5382.2, 7328.0]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [17188.8, 17946.9, 13707.8, 14936.3, 11112.2, 20291.1, 16595.8, 16338.8, 21324.4, 16532.1, 16701.5, 16541.5, 25927.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [79142.3, 97523.6, 66630.0, 57667.6, 58025.5, 106518.8, 93159.0, 61533.9, 89002.7, 66594.9, 72966.8, 77029.9, 106249.4]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.6, 1.3, 1.8, 0.8, 1.4, 1.5, 1.6, 1.3, 0.9, 1.1, 1.0, 1.8, 1.4]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [29631.9, 38628.0, 27959.1, 23687.4, 20137.8, 39301.9, 31713.0, 20805.9, 34769.2, 28895.6, 29036.5, 28450.7, 40609.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [7159.0, 7520.6, 6676.9, 5181.7, 5629.0, 8436.2, 9188.0, 5591.1, 6394.8, 5745.8, 5912.6, 8403.7, 8715.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [50373.1, 56168.2, 57526.7, 66727.8, 69085.1, 66585.1, 85309.7, 67908.8, 59055.4, 85383.5, 77431.7, 63453.8, 79929.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [20514.4, 18001.8, 19193.5, 23563.8, 25579.5, 19670.6, 22670.7, 23612.1, 18902.2, 30697.6, 24481.4, 20011.3, 27710.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [150804.7, 166373.4, 166312.3, 187719.1, 228405.5, 176733.0, 200030.9, 189891.9, 161254.4, 280600.5, 205876.1, 158194.2, 210876.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.7, 1.7, 2.1, 2.3, 1.7, 2.0, 2.6, 1.9, 1.8, 2.2, 2.2, 1.6, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [27089.9, 42399.3, 38830.1, 46886.1, 50463.2, 37422.2, 41140.1, 37993.3, 43736.2, 52580.0, 39125.5, 37697.4, 41179.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [9680.6, 10738.5, 10642.6, 12567.8, 11561.9, 11354.7, 13822.3, 11727.6, 10903.9, 14044.5, 12783.1, 10586.7, 12280.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [17769.5, 20721.5, 20183.6, 22353.4, 27897.1, 22804.4, 24677.3, 24800.9, 22541.8, 50809.1, 27393.1, 21716.5, 27051.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [6322.1, 7554.1, 7115.6, 8742.3, 9900.9, 8157.4, 8183.6, 8900.0, 7095.9, 17334.2, 11383.5, 6983.2, 12001.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [46158.2, 72940.6, 74148.4, 57040.0, 79910.6, 59110.5, 60345.1, 67011.3, 55929.3, 105087.4, 70524.6, 59890.0, 79371.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.1, 1.4, 1.5, 1.3, 1.4, 1.5, 2.3, 1.2, 1.1, 2.8, 1.7, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [8837.0, 11942.8, 12587.5, 12290.6, 15139.3, 12525.1, 12101.2, 13021.5, 12051.0, 25058.1, 16351.6, 11739.6, 18270.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [2067.3, 2443.3, 2359.5, 2481.6, 2791.3, 2579.3, 3213.2, 2914.9, 2358.9, 5519.2, 3206.4, 2275.9, 2967.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [14073.0, 11126.3, 13590.7, 13781.9, 11842.3, 8799.5, 9047.9, 13771.1, 9247.2, 9116.8, 10953.5, 9664.6, 11949.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [6365.9, 4274.1, 5561.2, 6735.2, 4634.0, 3117.8, 4558.3, 5789.8, 4721.4, 3397.4, 5130.4, 3302.2, 5294.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [43165.9, 27743.2, 37889.8, 36914.5, 35217.7, 24067.7, 24211.5, 37335.8, 25626.4, 26528.4, 30041.6, 24408.4, 30238.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.1, 1.1, 1.0, 0.8, 1.4, 1.0, 1.0, 1.2, 1.0, 1.3, 0.8, 1.0, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [8343.0, 6289.1, 7630.6, 8039.6, 7880.4, 5464.4, 6776.4, 7756.3, 6854.6, 4929.1, 6812.1, 5828.3, 6123.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1354.1, 1018.9, 1101.2, 1135.0, 1067.4, 802.6, 864.8, 1170.3, 946.3, 986.6, 977.6, 817.8, 1397.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [172645.3, 110678.3, 133676.5, 133898.9, 133005.6, 87490.4, 106606.8, 134674.7, 106515.2, 120178.2, 101708.3, 102588.2, 165094.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [29472.4, 31457.8, 32170.1, 29102.3, 24601.6, 21981.7, 24803.7, 31520.0, 24659.9, 28146.3, 24356.3, 20362.7, 24441.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [436124.2, 329656.0, 369693.5, 372379.9, 360205.2, 262792.3, 344746.0, 410641.2, 309778.0, 325116.7, 320833.8, 295990.9, 382407.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.6, 2.1, 1.8, 1.8, 1.9, 1.5, 2.3, 1.8, 2.3, 2.7, 2.0, 2.0, 2.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [153499.9, 94572.1, 122687.3, 122361.2, 121512.8, 96804.8, 114095.2, 131525.0, 109380.6, 93585.4, 91462.9, 103962.1, 134909.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [15300.6, 11756.0, 13180.0, 12944.1, 13842.6, 10301.6, 11774.7, 13871.2, 12209.9, 13835.1, 11905.9, 11762.1, 16798.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [27012.3, 37780.6, 34417.8, 38416.6, 44700.9, 39482.8, 43806.4, 36880.3, 34942.7, 44920.7, 40315.5, 34366.5, 47178.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [6346.2, 7629.0, 7444.6, 7763.2, 10019.4, 7591.3, 10321.7, 9458.6, 7386.4, 16670.7, 13556.9, 7472.8, 11881.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [76461.3, 95000.5, 96401.6, 101752.9, 136800.4, 107366.8, 124304.9, 103923.2, 96088.9, 139820.5, 119888.7, 99647.8, 136759.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.4, 1.5, 1.5, 1.8, 1.7, 1.9, 2.0, 1.5, 1.1, 1.4, 1.5, 1.2, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [24619.0, 33180.5, 35598.7, 35746.8, 46683.0, 34323.9, 40092.9, 36820.6, 33056.9, 43445.6, 35141.2, 33902.2, 47575.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [2513.6, 2848.3, 2749.4, 2850.3, 2967.5, 3142.5, 3702.0, 3064.1, 2514.9, 3270.4, 3340.2, 2537.8, 3477.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [19371.1, 21235.8, 19321.5, 20690.8, 11139.6, 21476.9, 15735.6, 17868.4, 14495.5, 16520.4, 21494.4, 19518.4, 17857.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [4788.9, 4801.1, 5434.9, 4501.5, 3229.9, 5794.3, 5132.4, 4500.1, 3144.4, 4532.2, 5781.2, 5411.6, 3978.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [60064.8, 68514.5, 75731.2, 62459.5, 33088.4, 81553.8, 57821.1, 55545.4, 46011.4, 54005.7, 71752.9, 77587.0, 53875.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.8, 1.6, 1.2, 2.1, 0.6, 1.4, 1.4, 1.3, 1.0, 1.0, 1.1, 2.0, 1.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [16543.8, 19316.0, 21200.4, 17984.8, 10385.3, 20880.1, 17588.7, 16004.3, 13642.1, 17432.1, 22226.8, 19254.0, 16035.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1354.8, 1114.5, 1199.5, 1235.1, 663.8, 1323.0, 1221.6, 1146.9, 832.6, 1077.6, 1299.9, 1475.3, 1071.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [24998.5, 21857.9, 22023.1, 34306.4, 26622.3, 22974.2, 30166.8, 20130.7, 26617.7, 22582.9, 31825.3, 26442.1, 24772.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [21655.9, 15455.1, 17076.8, 26338.4, 17532.4, 16650.0, 18539.5, 20326.7, 21035.6, 16055.7, 29645.3, 22515.6, 17070.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [91880.3, 75132.1, 77791.4, 113796.1, 83319.1, 81912.8, 102474.7, 82782.6, 86221.4, 79989.8, 112661.6, 97277.3, 83440.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.8, 1.5, 1.5, 1.8, 1.6, 1.2, 2.1, 1.7, 1.6, 1.2, 1.6, 1.5, 1.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [2635.3, 2111.4, 2184.9, 3429.3, 2606.9, 2371.0, 2986.2, 2453.2, 2747.4, 2242.2, 3290.9, 2560.9, 2446.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [11502.9, 9802.1, 10003.8, 14180.1, 11279.0, 10227.4, 12433.6, 10411.2, 11759.6, 9898.8, 13001.6, 11859.3, 10932.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [11400.3, 9328.7, 10035.4, 14058.0, 10630.0, 9791.3, 9716.0, 10758.6, 11400.0, 11110.3, 13868.8, 11991.8, 10434.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [8946.3, 7253.0, 7720.8, 13055.3, 7233.9, 7512.1, 9222.4, 10350.4, 8734.2, 8552.1, 11593.6, 11010.6, 6610.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [36052.9, 29772.9, 29928.4, 45693.8, 31462.3, 30594.5, 33096.8, 32256.1, 33645.5, 34017.0, 51544.6, 36719.1, 31463.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.9, 1.1, 1.3, 1.2, 1.2, 1.0, 1.7, 1.7, 1.3, 1.1, 1.4, 1.1, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [1350.8, 1077.0, 1158.7, 1589.3, 1250.8, 1142.1, 1314.3, 1461.5, 1419.2, 1291.3, 1796.4, 1344.8, 1261.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [3694.4, 3254.3, 3584.7, 4808.5, 3623.3, 3480.1, 3966.2, 4077.2, 3855.9, 3756.1, 4647.9, 3935.3, 3672.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [4961.9, 4190.0, 3395.0, 3904.5, 5168.4, 5283.3, 3776.8, 4592.2, 4980.3, 3895.2, 3229.1, 5587.9, 3512.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [4691.8, 3205.8, 2808.0, 2838.9, 5171.8, 5078.1, 3833.5, 4325.2, 5698.6, 3077.5, 3276.9, 5611.5, 3678.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [15850.9, 14071.7, 12183.2, 14437.0, 21245.3, 21733.7, 13100.8, 15790.9, 25760.4, 12988.5, 12286.7, 24179.4, 14890.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.7, 0.7, 1.0, 0.8, 0.6, 0.6, 0.8, 0.6, 1.2, 0.8, 0.6, 0.9, 0.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [766.9, 579.7, 486.5, 517.4, 753.2, 767.4, 511.4, 597.2, 685.4, 527.4, 442.3, 788.2, 512.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1294.3, 1111.9, 1027.4, 1111.8, 1294.4, 1326.7, 1085.1, 1187.3, 1485.0, 1062.8, 967.3, 1468.7, 1085.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [30156.0, 29602.0, 34049.5, 32478.5, 16138.3, 36963.7, 27462.0, 28833.2, 24830.5, 28509.6, 36749.2, 37154.3, 25616.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [26498.2, 25075.2, 29166.9, 23356.7, 16051.6, 30015.5, 26422.5, 24581.3, 15092.5, 22028.2, 29021.5, 24678.3, 16086.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [113983.9, 107944.6, 141142.8, 97621.7, 69509.1, 137994.0, 123401.9, 126136.1, 83053.3, 105315.7, 139504.5, 125132.4, 86544.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.0, 1.8, 1.6, 2.1, 0.8, 1.6, 1.5, 1.9, 1.2, 1.5, 1.6, 2.3, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [19961.2, 17398.3, 25421.0, 15878.0, 10624.5, 27318.1, 18313.5, 19180.4, 13268.6, 18879.4, 27009.6, 21439.1, 13619.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [12564.4, 13720.0, 13550.5, 13094.5, 7941.2, 14420.5, 12837.2, 13877.5, 10101.3, 12066.2, 14632.8, 13831.8, 11618.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [12993.8, 10954.3, 10755.2, 17126.1, 11310.6, 10747.3, 11483.9, 11069.9, 13175.6, 10867.9, 15886.2, 12007.3, 12272.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [11531.8, 8227.8, 8802.4, 14288.9, 9279.8, 7810.5, 9940.7, 8172.7, 9423.7, 7689.0, 15458.6, 11702.8, 9621.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [55953.0, 42679.6, 42929.6, 79484.1, 47563.5, 45922.7, 53764.0, 46363.0, 49886.4, 46062.2, 74511.5, 55708.5, 49285.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.2, 1.2, 1.3, 1.8, 1.1, 1.1, 2.0, 1.4, 1.4, 1.0, 1.5, 1.0, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [8515.9, 6320.8, 6266.6, 13250.7, 6500.2, 6243.1, 7064.1, 6596.4, 7713.7, 6294.9, 13376.3, 8894.4, 7249.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [4406.1, 3670.3, 3698.0, 5718.8, 4040.8, 3748.7, 4621.3, 3945.5, 4544.0, 3654.6, 5297.6, 4183.7, 4202.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [5559.5, 4755.3, 5611.7, 4907.9, 3010.7, 6546.2, 4983.8, 5147.5, 3651.3, 4495.0, 5869.1, 4892.4, 4528.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [4587.1, 4209.3, 5133.0, 3831.0, 2404.4, 5960.1, 4320.8, 4332.0, 3617.3, 3907.4, 5199.1, 3741.7, 3346.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [23151.0, 21534.7, 25536.3, 17586.5, 11426.5, 25108.7, 21051.3, 20021.8, 16697.7, 18741.8, 25049.0, 20788.5, 17063.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.3, 1.1, 0.7, 0.9, 0.4, 1.3, 0.6, 0.9, 0.8, 0.6, 0.8, 0.5, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [3863.7, 3730.1, 4877.6, 3268.7, 2299.6, 5158.8, 3475.6, 3779.0, 3050.1, 3453.8, 5066.7, 3402.0, 3011.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1452.2, 1423.7, 1499.5, 1334.9, 850.0, 1737.6, 1295.8, 1440.3, 1126.4, 1280.6, 1611.8, 1290.6, 1235.2]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 13
    line [7603.8, 8214.2, 8541.0, 9421.9, 10267.0, 8306.0, 10516.6, 8853.0, 6945.0, 16623.3, 14053.5, 8215.2, 10609.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [4239.5, 5652.2, 5401.4, 5568.3, 7243.3, 5880.9, 5426.4, 6397.5, 5642.4, 7676.5, 6739.4, 5493.7, 7796.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [12201.6, 12637.6, 12208.4, 13622.7, 20001.4, 11831.8, 16659.0, 18242.0, 12724.4, 21574.5, 20291.0, 13272.6, 20217.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [22665.0, 23928.6, 24130.6, 26528.1, 34816.8, 24168.5, 30079.5, 32102.5, 25986.4, 41894.6, 36327.5, 23787.5, 36360.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.8, 1.2, 1.2, 1.1, 1.3, 1.2, 1.7, 1.0, 1.1, 1.2, 1.6, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [134.9, 156.6, 147.4, 150.4, 219.9, 171.8, 234.5, 199.3, 161.5, 251.6, 228.9, 154.6, 228.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1523.0, 1981.0, 1839.2, 1954.4, 2499.2, 2269.8, 2703.6, 2316.3, 1979.7, 2599.4, 2790.5, 1842.5, 2753.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [4013.2, 3010.9, 3625.5, 3683.1, 2682.7, 2132.6, 2377.9, 3790.6, 2191.0, 2337.5, 3010.6, 2096.6, 2271.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [9183.5, 6611.0, 7545.9, 7161.2, 6873.3, 4754.1, 5729.9, 9050.0, 5564.9, 5989.6, 6142.0, 5197.3, 6428.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [17436.2, 14392.6, 16070.8, 19555.0, 18091.8, 13449.1, 15692.1, 19968.7, 16148.3, 15425.3, 16638.4, 14119.0, 16504.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.1, 0.8, 0.7, 0.6, 1.0, 0.9, 1.0, 0.8, 0.9, 0.8, 0.6, 0.9, 0.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [256.6, 182.3, 191.4, 193.5, 174.2, 137.1, 153.7, 229.9, 144.6, 155.7, 166.6, 141.9, 144.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1398.8, 959.0, 1053.2, 1079.4, 1094.3, 842.4, 900.9, 1327.9, 904.0, 1011.3, 949.3, 818.2, 971.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [1351.8, 1028.8, 718.3, 745.1, 1315.9, 1361.2, 737.1, 1054.9, 1095.3, 784.0, 646.4, 1379.8, 785.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [2494.4, 1653.1, 1265.2, 1253.0, 2296.1, 2455.3, 1238.3, 1892.6, 2193.6, 1479.1, 1380.9, 2791.7, 1540.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [4643.4, 4488.3, 3579.6, 3657.6, 5822.8, 5856.9, 3270.4, 4940.3, 5724.2, 3372.2, 3213.9, 6138.2, 4334.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [0.6, 0.5, 0.6, 0.5, 0.5, 0.5, 0.5, 0.4, 0.6, 0.5, 0.3, 0.5, 0.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [186.2, 158.3, 120.6, 121.0, 187.4, 190.3, 122.7, 153.2, 167.9, 123.1, 101.2, 197.2, 128.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [402.3, 341.1, 268.6, 274.4, 397.9, 399.0, 258.8, 338.8, 399.2, 288.5, 207.0, 406.0, 293.6]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 13
    line [793.1, 714.6, 725.1, 1140.9, 748.7, 703.3, 650.7, 805.7, 729.3, 708.1, 1156.5, 785.9, 733.5]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 13
    line [2001.0, 2575.8, 1591.6, 1440.0, 1358.2, 2680.3, 2105.6, 1697.1, 2543.4, 1484.2, 1797.3, 1622.8, 2689.6]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 13
    line [2226.6, 2332.0, 2272.6, 2440.0, 3506.1, 2495.5, 2415.1, 3209.8, 2355.8, 4144.5, 3210.7, 2497.9, 4181.4]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 13
    line [2624.0, 1826.4, 2409.4, 2651.5, 1919.8, 1432.4, 1560.1, 2502.7, 1458.8, 1452.3, 1997.8, 1443.3, 1577.8]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 13
    line [45807.2, 32439.3, 33564.2, 55337.4, 39298.4, 33041.6, 44682.1, 39765.7, 42090.0, 33028.0, 59526.0, 46031.4, 39334.2]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 13
    line [2283.3, 2903.9, 1539.8, 1503.0, 1369.2, 3055.3, 2164.9, 1714.0, 2842.6, 1565.9, 1799.9, 1869.6, 2944.3]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 13
    line [2207.1, 1527.5, 1515.4, 2968.5, 1531.8, 1511.3, 1481.0, 1470.1, 1569.3, 1545.7, 2848.3, 2181.9, 1601.7]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 13
    line [2890.9, 2192.6, 1559.1, 1616.3, 2894.0, 2892.1, 1589.7, 2179.0, 2236.5, 1585.4, 1397.4, 2925.4, 1626.3]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 13
    line [17493.8, 14826.1, 15277.9, 22953.1, 15349.2, 13860.2, 18243.3, 16918.9, 15364.4, 15935.0, 20000.8, 19201.5, 17033.6]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 13
    line [10202.5, 6970.8, 8762.4, 9335.8, 7353.2, 4720.3, 5901.9, 9310.0, 7378.3, 6566.1, 7369.1, 6217.7, 7846.7]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 13
    line [251.6, 208.9, 250.4, 248.1, 203.2, 160.4, 153.2, 251.5, 162.9, 144.5, 209.2, 162.5, 149.7]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 13
    line [11157.0, 6752.9, 6498.6, 5861.3, 11114.8, 11271.2, 5879.6, 6945.4, 7203.2, 5938.4, 4595.9, 11964.6, 5266.3]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 13
    line [1309.1, 1036.5, 1241.6, 1302.5, 1084.6, 854.4, 866.2, 1282.4, 852.1, 761.9, 1039.5, 864.1, 1112.6]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 13
    line [1184.8, 1151.2, 1364.1, 941.9, 688.5, 1402.4, 1128.3, 1126.3, 896.8, 1118.7, 1366.6, 1180.5, 868.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [23462.1, 27107.7, 27832.2, 26197.0, 13505.2, 27248.4, 19243.9, 24279.6, 16912.9, 19280.3, 27237.1, 24260.9, 19607.6]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [8646.0, 11268.1, 11998.9, 8193.3, 5755.6, 10516.1, 9878.5, 11556.1, 6591.1, 9718.9, 10519.0, 10937.0, 7209.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [173314.8, 189758.3, 217468.5, 161706.7, 109322.6, 224142.3, 172399.5, 173705.7, 141007.8, 170558.0, 227368.9, 231966.6, 145170.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.4, 2.4, 1.6, 2.4, 0.9, 1.7, 1.5, 1.9, 1.0, 1.3, 1.5, 2.1, 1.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [70400.8, 72616.1, 88573.3, 64140.9, 46636.2, 93005.2, 69257.9, 70287.9, 55984.1, 68337.2, 91545.0, 71931.7, 56839.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1019.3, 1061.0, 1076.3, 1101.3, 628.0, 1238.8, 987.1, 1206.4, 694.0, 986.6, 1189.9, 1270.1, 981.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [27885.9, 24935.9, 27500.9, 29629.5, 22195.4, 16005.6, 19539.6, 31228.3, 19500.8, 20841.1, 21973.5, 19464.1, 24314.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [5491.5, 4515.3, 5313.5, 5883.8, 6219.0, 4848.9, 4122.0, 5243.9, 4177.0, 4140.4, 4498.5, 3598.2, 4744.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [203204.0, 165009.0, 196486.3, 196944.2, 174158.1, 129659.5, 139062.3, 202704.0, 136950.0, 124464.5, 153583.7, 134046.2, 134024.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.8, 1.3, 1.1, 1.4, 1.7, 1.0, 1.5, 1.4, 1.6, 1.9, 1.1, 1.2, 2.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [94418.2, 69019.5, 90228.2, 90289.1, 74934.2, 55376.2, 58155.0, 91464.2, 57126.8, 54971.9, 69619.8, 59039.4, 56198.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [1245.3, 1021.0, 1158.7, 1284.0, 993.9, 749.1, 886.9, 1126.8, 964.1, 979.0, 916.3, 701.3, 1170.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [17594.9, 19195.3, 21149.9, 15727.8, 9574.2, 22044.2, 17367.6, 18859.2, 13374.1, 18274.1, 21781.0, 19571.4, 17363.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [3358.0, 3454.0, 3719.1, 4971.1, 1715.6, 4167.7, 3442.5, 3279.1, 2237.6, 3045.0, 3878.4, 3463.3, 2532.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [121139.4, 123927.9, 148763.9, 111114.4, 68227.8, 149688.4, 120195.7, 124366.7, 90531.7, 115501.9, 144745.8, 128372.0, 93631.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.2, 1.9, 1.2, 1.5, 0.5, 1.4, 1.1, 1.5, 1.0, 1.0, 1.2, 1.7, 1.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [51610.0, 54093.7, 67222.8, 45391.0, 33310.8, 68082.5, 51882.2, 50998.0, 39573.8, 50584.8, 67309.2, 50685.2, 40004.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [817.1, 816.7, 889.4, 892.7, 396.1, 995.0, 792.9, 945.3, 594.4, 782.8, 920.5, 1042.1, 732.8]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 13
    line [7420.4, 6352.0, 8443.6, 5227.1, 3605.3, 9556.3, 6652.4, 6793.4, 4616.8, 6768.3, 8586.5, 6575.9, 4807.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [120648.0, 106676.5, 93746.0, 152704.6, 107319.1, 125286.1, 98698.4, 107996.6, 81969.4, 127082.2, 139216.3, 124077.6, 119040.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [4.5, 4.7, 3.9, 4.8, 4.0, 3.9, 4.3, 4.0, 3.9, 4.2, 4.1, 5.1, 4.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [471065.8, 325182.0, 335080.1, 317619.4, 238640.1, 293954.0, 296401.2, 315801.1, 283081.4, 341945.1, 336756.0, 351175.1, 259013.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.4, 2.2, 2.1, 2.4, 1.7, 1.9, 1.9, 2.0, 1.6, 2.0, 1.8, 2.3, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [173883.9, 198837.5, 197169.9, 176141.0, 120369.7, 184667.7, 190653.8, 191781.2, 167228.6, 165986.4, 179285.6, 234293.6, 120614.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [2.4, 2.3, 2.2, 2.3, 2.2, 2.3, 2.1, 2.2, 1.5, 2.1, 2.1, 3.1, 1.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [47742.0, 44568.5, 56047.4, 51371.6, 31062.0, 51939.0, 44359.8, 48879.2, 28185.7, 53806.1, 46071.8, 54944.3, 36553.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [4.4, 4.2, 3.4, 5.0, 4.0, 3.4, 3.7, 4.2, 3.2, 3.5, 4.6, 4.6, 3.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [133047.6, 117560.2, 118695.0, 114562.9, 89430.4, 135459.6, 108601.9, 97634.3, 84096.2, 118572.0, 121721.7, 127131.0, 100737.8]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.1, 1.9, 1.5, 2.4, 1.5, 1.6, 1.6, 1.7, 1.3, 1.7, 1.7, 2.2, 1.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [60508.7, 59375.2, 59684.9, 65271.0, 43670.5, 62612.6, 63079.9, 56979.7, 56436.3, 51921.3, 67334.6, 64062.0, 54416.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [2.3, 2.1, 1.8, 2.7, 1.9, 1.8, 2.0, 1.9, 1.1, 1.8, 1.8, 2.5, 1.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [13079.7, 12967.9, 15622.1, 10816.3, 9844.3, 7297.2, 10276.7, 16305.2, 7661.1, 8940.7, 12264.6, 7028.8, 12836.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [3.9, 3.3, 3.0, 3.3, 2.7, 2.0, 2.6, 3.6, 2.2, 4.3, 3.0, 1.9, 4.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [41601.7, 34221.7, 41619.1, 37420.8, 36896.2, 26188.3, 38151.4, 42815.3, 30981.7, 28369.1, 29882.6, 26709.4, 34546.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.9, 1.4, 1.1, 1.1, 1.2, 0.8, 1.0, 1.3, 0.9, 1.9, 1.1, 0.9, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [25697.9, 14219.8, 18890.0, 23217.4, 20083.0, 12182.2, 14931.5, 19103.5, 14632.3, 15638.6, 17288.0, 15193.0, 22498.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [2.1, 1.4, 1.1, 1.3, 1.2, 0.9, 1.1, 1.7, 1.0, 2.1, 1.2, 0.9, 2.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [102628.5, 85180.6, 81629.4, 140739.4, 106886.3, 94110.1, 116426.7, 99179.1, 107352.2, 91967.4, 149446.5, 110763.5, 104691.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [9488.7, 6726.8, 10757.8, 12077.7, 10604.2, 11133.1, 7768.2, 13254.5, 10204.1, 9773.0, 12185.9, 8569.1, 7696.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [200550.8, 180814.3, 164834.8, 286106.9, 179156.6, 161218.7, 204597.6, 175874.7, 191720.5, 163368.4, 259460.6, 194749.6, 179212.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.5, 1.3, 1.5, 1.5, 1.8, 1.5, 1.8, 2.0, 1.9, 1.2, 1.8, 1.8, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [44072.2, 36388.5, 40088.4, 57554.4, 38612.3, 41867.6, 36226.7, 38258.7, 40004.7, 37970.5, 58099.8, 41783.6, 39737.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [2878.1, 2756.5, 2964.0, 5051.2, 4118.4, 4008.9, 4161.1, 3852.6, 3956.5, 3210.1, 4908.3, 2912.9, 3990.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [39252.1, 26988.1, 35414.2, 39659.3, 31510.1, 22175.4, 26815.0, 36512.7, 26274.4, 25318.4, 28542.7, 23445.0, 29856.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [3473.1, 2596.8, 3258.6, 3516.4, 4370.5, 2032.2, 2263.1, 3236.9, 2736.7, 3467.7, 2868.8, 2021.3, 2299.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [80467.3, 57165.5, 73986.9, 74720.3, 66495.2, 45233.6, 50163.7, 70733.9, 49577.4, 47975.2, 54138.0, 46726.0, 50095.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.6, 1.1, 0.9, 1.3, 1.4, 0.9, 0.9, 1.2, 1.0, 2.0, 0.9, 0.9, 1.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [20767.6, 13962.4, 19474.5, 19492.3, 17441.8, 13251.5, 13531.0, 19209.6, 13683.8, 12513.7, 14781.4, 13026.8, 11927.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [928.2, 680.1, 891.5, 1067.4, 830.0, 582.8, 620.6, 841.3, 659.3, 698.3, 704.0, 593.6, 713.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [10647.5, 13235.2, 8908.7, 8081.1, 8692.2, 14471.5, 11021.7, 7389.6, 12213.1, 8189.3, 9517.0, 10127.7, 11478.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [1130.3, 1348.3, 898.2, 804.7, 899.4, 1415.7, 1122.5, 939.3, 1213.2, 811.3, 980.6, 1059.8, 1322.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [27366.3, 36150.4, 25133.2, 23823.8, 21533.8, 35944.7, 25335.1, 24057.2, 35101.0, 23578.8, 27789.6, 28264.4, 35011.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.5, 1.1, 1.2, 0.8, 1.0, 1.2, 1.6, 1.5, 0.6, 0.8, 0.8, 1.7, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [7448.8, 10234.8, 6487.2, 6417.6, 5541.0, 10403.0, 7321.9, 6158.2, 10043.6, 6318.7, 7822.3, 6951.5, 10128.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [291.6, 322.2, 231.8, 212.3, 222.5, 406.5, 291.2, 254.1, 281.7, 214.5, 234.0, 282.4, 344.7]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 13
    line [415.1, 350.4, 352.5, 597.7, 371.7, 349.9, 317.1, 351.3, 375.5, 364.7, 617.3, 405.7, 378.3]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 13
    line [3620.9, 4338.4, 4640.8, 2656.9, 1976.9, 4848.1, 3683.3, 4374.2, 3152.7, 3062.9, 4623.3, 3983.4, 3080.0]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 13
    line [1686.4, 1638.8, 2317.7, 1299.2, 1015.4, 2348.3, 1653.1, 1666.7, 1297.4, 1641.1, 2307.9, 1635.7, 1278.5]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 13
    line [1803.6, 1229.0, 934.3, 972.0, 1856.8, 1820.7, 980.0, 1221.1, 1237.0, 977.6, 808.9, 1908.5, 932.6]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 13
    line [22.6, 30.2, 30.7, 29.4, 37.2, 30.3, 26.9, 33.0, 31.8, 41.1, 33.0, 29.4, 41.5]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 13
    line [221.9, 228.0, 259.8, 179.1, 141.0, 259.5, 218.4, 221.6, 171.2, 216.9, 259.3, 213.5, 175.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 13
    line [724842.7, 632002.3, 584169.5, 555454.3, 771090.6, 770625.3, 548262.7, 690391.6, 809840.5, 530878.7, 440034.9, 806572.9, 790662.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 13
    line [446844.8, 381898.4, 341546.6, 324406.5, 461319.6, 474785.2, 327075.6, 409723.8, 481168.6, 319633.3, 261390.7, 500557.4, 449654.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 13
    line [1192075.0, 1035528.5, 933528.3, 876601.4, 1274072.0, 1284084.0, 876023.6, 1060634.4, 1314601.3, 854724.8, 722631.8, 1328608.6, 1258134.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.0, 2.4, 3.4, 2.1, 1.7, 1.9, 2.3, 1.7, 2.3, 1.7, 2.0, 1.8, 2.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 13
    line [12791.7, 9114.9, 8878.9, 9617.6, 14439.6, 12513.5, 8021.6, 11076.7, 10758.7, 7853.4, 7068.8, 12861.7, 10194.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [645.1, 534.3, 573.6, 479.2, 615.5, 644.0, 514.3, 526.2, 539.1, 472.7, 365.2, 623.0, 803.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 13
    line [74141.3, 87476.1, 84161.5, 89554.3, 119433.3, 86457.6, 92287.5, 102747.9, 84358.1, 131477.1, 105942.1, 86445.2, 122101.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 13
    line [45256.4, 50046.8, 49322.3, 50108.7, 71688.0, 50499.9, 52367.4, 61298.0, 49603.1, 76021.1, 61624.0, 49148.9, 74132.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 13
    line [131246.7, 150494.7, 148912.6, 153193.6, 216462.7, 151653.4, 155476.4, 178621.8, 152353.9, 244061.9, 179982.4, 149161.3, 220416.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 13
    line [1.1, 1.7, 1.6, 1.7, 1.7, 1.7, 2.2, 1.8, 1.1, 2.0, 1.9, 1.6, 1.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 13
    line [6298.8, 8037.8, 8243.5, 7799.5, 13207.4, 8005.1, 7400.5, 10232.9, 8804.2, 13238.7, 10202.8, 8393.7, 13538.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [212.0, 247.3, 265.7, 281.3, 333.0, 271.9, 288.1, 305.3, 245.1, 407.4, 292.9, 263.1, 369.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 13
    line [28196.6, 22145.1, 24177.6, 24074.5, 21318.8, 16577.7, 17188.5, 24375.9, 16690.2, 16040.9, 20149.7, 16210.4, 21715.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 13
    line [13119.1, 10001.6, 12045.1, 12819.1, 10194.5, 8062.6, 8268.7, 12383.5, 8015.6, 7778.1, 9526.1, 8075.2, 8791.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 13
    line [62105.4, 44490.1, 53915.7, 58410.4, 49720.1, 38295.3, 41351.2, 58957.4, 37506.4, 35526.8, 43078.9, 36185.0, 43601.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 13
    line [2.0, 1.1, 0.7, 1.0, 1.3, 0.8, 0.8, 1.4, 0.8, 1.8, 0.8, 0.8, 2.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 13
    line [12840.1, 8042.8, 11595.4, 11447.1, 8752.3, 6323.6, 7390.0, 12411.7, 8124.4, 7780.6, 6926.3, 7145.5, 9705.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 13
    line [286.6, 190.4, 223.4, 234.4, 190.6, 160.6, 151.0, 236.2, 155.3, 141.4, 175.3, 141.7, 186.8]
```
