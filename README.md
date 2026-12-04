# Compose performance

Latest: `aa4bf18e707e2dc7a43bf2d548daa0e8a380d9cf` on 2026-12-04T121439Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 3.48 ms | 3.54 ms | -51.3% |
| animate-many/memory/mounted | 2238 KiB | 2238 KiB | +0.4% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 960.2 µs | 965.2 µs | -42.7% |
| animated-navigation.extreme/compose/burst | 7.14 ms | 7.43 ms | +10.1% |
| animated-navigation.extreme/compose/cold | 9.11 ms | 13.24 ms | -6.4% |
| animated-navigation.extreme/compose/counts | 64.31 ms | 64.31 ms | -9.0% |
| animated-navigation.extreme/compose/settle | 1.3 µs | 2.4 µs | +23.7% |
| animated-navigation.extreme/compose/steady | 24.11 ms | 24.27 ms | -11.8% |
| animated-navigation.extreme/compose/teardown | 2.39 ms | 2.87 ms | +11.3% |
| animated-navigation.extreme/memory/mounted | 7117 KiB | 7117 KiB | +0.1% |
| animated-navigation.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| animated-navigation.extreme/plain/burst | 998.3 µs | 1.05 ms | -8.6% |
| animated-navigation.extreme/plain/cold | 4.13 ms | 8.08 ms | +1.3% |
| animated-navigation.extreme/plain/settle | 0.7 µs | 1.0 µs | +10.6% |
| animated-navigation.extreme/plain/steady | 13.31 ms | 13.76 ms | -5.2% |
| animated-navigation.extreme/plain/teardown | 3.71 ms | 3.86 ms | +23.6% |
| animated-navigation.large/compose/burst | 2.27 ms | 2.46 ms | -1.7% |
| animated-navigation.large/compose/cold | 3.73 ms | 5.46 ms | +8.3% |
| animated-navigation.large/compose/counts | 35.58 ms | 35.58 ms | -2.3% |
| animated-navigation.large/compose/settle | 0.7 µs | 1.1 µs | +9.7% |
| animated-navigation.large/compose/steady | 14.45 ms | 14.82 ms | +1.3% |
| animated-navigation.large/compose/teardown | 866.7 µs | 969.4 µs | +6.1% |
| animated-navigation.large/memory/mounted | 3562 KiB | 3562 KiB | +0.2% |
| animated-navigation.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| animated-navigation.large/plain/burst | 400.6 µs | 413.4 µs | +4.0% |
| animated-navigation.large/plain/cold | 1.14 ms | 2.72 ms | -26.4% |
| animated-navigation.large/plain/settle | 0.4 µs | 0.6 µs | +0.2% |
| animated-navigation.large/plain/steady | 5.28 ms | 5.41 ms | +1.8% |
| animated-navigation.large/plain/teardown | 860.0 µs | 940.3 µs | +0.1% |
| animated-navigation.medium/compose/burst | 663.5 µs | 748.6 µs | -50.9% |
| animated-navigation.medium/compose/cold | 1.21 ms | 2.67 ms | -19.2% |
| animated-navigation.medium/compose/counts | 12.75 ms | 12.75 ms | -46.7% |
| animated-navigation.medium/compose/settle | 1.0 µs | 2.2 µs | +72.9% |
| animated-navigation.medium/compose/steady | 5.08 ms | 5.32 ms | -52.7% |
| animated-navigation.medium/compose/teardown | 396.5 µs | 637.6 µs | +8.9% |
| animated-navigation.medium/memory/mounted | 1167 KiB | 1167 KiB | -0.7% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.medium/plain/burst | 126.5 µs | 169.0 µs | -40.9% |
| animated-navigation.medium/plain/cold | 720.0 µs | 1.15 ms | +27.5% |
| animated-navigation.medium/plain/settle | 0.5 µs | 1.1 µs | -4.0% |
| animated-navigation.medium/plain/steady | 1.53 ms | 1.57 ms | -40.3% |
| animated-navigation.medium/plain/teardown | 150.1 µs | 272.2 µs | -27.2% |
| branch-swap/compose | 3.17 ms | 5.00 ms | -6.4% |
| branch-swap/memory/mounted | 24 KiB | 24 KiB | +0.0% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| branch-swap/plain | 2.43 ms | 3.49 ms | -2.9% |
| cold-mount-100/compose | 457.8 µs | 779.5 µs | -27.8% |
| cold-mount-100/memory/mounted | 2396 KiB | 2396 KiB | -0.3% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 552.9 µs | 943.7 µs | -18.7% |
| cold-mount-1000/compose | 6.60 ms | 10.11 ms | -17.8% |
| cold-mount-1000/memory/mounted | 23552 KiB | 23552 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| cold-mount-1000/plain | 5.04 ms | 7.47 ms | -10.9% |
| cold-mount-10000/compose | 87.40 ms | 92.43 ms | -14.9% |
| cold-mount-10000/memory/mounted | 237297 KiB | 237297 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-10000/plain | 70.98 ms | 72.17 ms | -9.1% |
| data-grid.extreme/compose/burst | 730.33 ms | 821.67 ms | -14.2% |
| data-grid.extreme/compose/cold | 418.80 ms | 452.88 ms | -17.6% |
| data-grid.extreme/compose/counts | 1104.56 ms | 1104.56 ms | -14.4% |
| data-grid.extreme/compose/settle | 3.0 µs | 4.1 µs | +13.0% |
| data-grid.extreme/compose/steady | 10.16 ms | 14.44 ms | -29.6% |
| data-grid.extreme/compose/teardown | 1.44 ms | 1.78 ms | +10.7% |
| data-grid.extreme/memory/mounted | 30533 KiB | 30533 KiB | -0.0% |
| data-grid.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| data-grid.extreme/plain/burst | 636.21 ms | 731.81 ms | -17.6% |
| data-grid.extreme/plain/cold | 404.83 ms | 450.65 ms | -17.1% |
| data-grid.extreme/plain/settle | 3.0 µs | 3.4 µs | +29.9% |
| data-grid.extreme/plain/steady | 10.85 ms | 12.78 ms | -43.4% |
| data-grid.extreme/plain/teardown | 732.9 µs | 1.24 ms | +53.3% |
| data-grid.large/compose/burst | 91.64 ms | 97.65 ms | -1.2% |
| data-grid.large/compose/cold | 50.98 ms | 56.22 ms | +0.0% |
| data-grid.large/compose/counts | 158.49 ms | 158.49 ms | +2.5% |
| data-grid.large/compose/settle | 1.6 µs | 2.0 µs | +15.2% |
| data-grid.large/compose/steady | 7.07 ms | 12.05 ms | -1.6% |
| data-grid.large/compose/teardown | 419.8 µs | 502.4 µs | -1.6% |
| data-grid.large/memory/mounted | 7136 KiB | 7136 KiB | +0.0% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.large/plain/burst | 78.23 ms | 81.36 ms | +1.2% |
| data-grid.large/plain/cold | 47.86 ms | 52.43 ms | +2.3% |
| data-grid.large/plain/settle | 1.6 µs | 1.9 µs | -0.2% |
| data-grid.large/plain/steady | 6.63 ms | 8.27 ms | -2.4% |
| data-grid.large/plain/teardown | 189.1 µs | 387.8 µs | +18.4% |
| data-grid.medium/compose/burst | 51.74 ms | 56.66 ms | +3.8% |
| data-grid.medium/compose/cold | 29.65 ms | 38.87 ms | +9.7% |
| data-grid.medium/compose/counts | 104.13 ms | 104.13 ms | +9.0% |
| data-grid.medium/compose/settle | 1.5 µs | 1.9 µs | -16.9% |
| data-grid.medium/compose/steady | 10.39 ms | 12.52 ms | +11.4% |
| data-grid.medium/compose/teardown | 266.7 µs | 306.1 µs | +2.3% |
| data-grid.medium/memory/mounted | 3735 KiB | 3735 KiB | +0.2% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.medium/plain/burst | 44.44 ms | 46.53 ms | +6.9% |
| data-grid.medium/plain/cold | 27.57 ms | 29.64 ms | +7.9% |
| data-grid.medium/plain/settle | 1.3 µs | 1.5 µs | -30.3% |
| data-grid.medium/plain/steady | 6.95 ms | 8.28 ms | -1.8% |
| data-grid.medium/plain/teardown | 89.6 µs | 135.0 µs | +8.1% |
| dense-dashboard.extreme/compose/burst | 7.73 ms | 11.08 ms | -48.3% |
| dense-dashboard.extreme/compose/cold | 270.4 µs | 596.4 µs | -45.7% |
| dense-dashboard.extreme/compose/counts | 10.54 ms | 10.54 ms | -53.1% |
| dense-dashboard.extreme/compose/settle | 0.5 µs | 0.6 µs | -47.1% |
| dense-dashboard.extreme/compose/steady | 480.5 µs | 500.0 µs | -47.4% |
| dense-dashboard.extreme/compose/teardown | 282.2 µs | 317.1 µs | -48.9% |
| dense-dashboard.extreme/memory/mounted | 1346 KiB | 1346 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 3.27 ms | 4.03 ms | -45.5% |
| dense-dashboard.extreme/plain/cold | 105.4 µs | 317.4 µs | -50.7% |
| dense-dashboard.extreme/plain/settle | 0.4 µs | 0.5 µs | -38.9% |
| dense-dashboard.extreme/plain/steady | 79.8 µs | 82.7 µs | -41.7% |
| dense-dashboard.extreme/plain/teardown | 122.3 µs | 175.5 µs | -41.9% |
| dense-dashboard.large/compose/burst | 4.65 ms | 6.68 ms | +11.9% |
| dense-dashboard.large/compose/cold | 213.7 µs | 497.0 µs | -0.1% |
| dense-dashboard.large/compose/counts | 8.96 ms | 8.96 ms | -2.4% |
| dense-dashboard.large/compose/settle | 1.0 µs | 1.3 µs | -2.1% |
| dense-dashboard.large/compose/steady | 560.3 µs | 579.1 µs | -0.4% |
| dense-dashboard.large/compose/teardown | 178.7 µs | 213.3 µs | +1.1% |
| dense-dashboard.large/memory/mounted | 707 KiB | 707 KiB | -1.1% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.large/plain/burst | 2.29 ms | 2.91 ms | +35.4% |
| dense-dashboard.large/plain/cold | 85.5 µs | 190.1 µs | -0.3% |
| dense-dashboard.large/plain/settle | 1.0 µs | 1.7 µs | +6.4% |
| dense-dashboard.large/plain/steady | 94.7 µs | 117.5 µs | +1.4% |
| dense-dashboard.large/plain/teardown | 71.7 µs | 89.1 µs | -5.3% |
| dense-dashboard.medium/compose/burst | 1.66 ms | 3.48 ms | -35.1% |
| dense-dashboard.medium/compose/cold | 161.7 µs | 266.6 µs | -21.1% |
| dense-dashboard.medium/compose/counts | 2.98 ms | 2.98 ms | -43.2% |
| dense-dashboard.medium/compose/settle | 0.5 µs | 0.8 µs | -30.6% |
| dense-dashboard.medium/compose/steady | 463.0 µs | 490.6 µs | -48.6% |
| dense-dashboard.medium/compose/teardown | 81.1 µs | 141.1 µs | -28.9% |
| dense-dashboard.medium/memory/mounted | 346 KiB | 346 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| dense-dashboard.medium/plain/burst | 928.4 µs | 1.90 ms | -33.3% |
| dense-dashboard.medium/plain/cold | 61.4 µs | 158.2 µs | -27.6% |
| dense-dashboard.medium/plain/settle | 0.4 µs | 0.7 µs | -24.0% |
| dense-dashboard.medium/plain/steady | 76.0 µs | 94.4 µs | -43.9% |
| dense-dashboard.medium/plain/teardown | 32.1 µs | 47.1 µs | -38.4% |
| entities-identity-churn-10.extreme/compose/burst | 39.51 ms | 45.86 ms | -8.5% |
| entities-identity-churn-10.extreme/compose/cold | 21.02 ms | 36.93 ms | -33.8% |
| entities-identity-churn-10.extreme/compose/counts | 153.65 ms | 153.65 ms | -7.1% |
| entities-identity-churn-10.extreme/compose/settle | 2.2 µs | 2.8 µs | -13.3% |
| entities-identity-churn-10.extreme/compose/steady | 50.20 ms | 54.88 ms | +7.5% |
| entities-identity-churn-10.extreme/compose/teardown | 1.02 ms | 1.73 ms | -9.4% |
| entities-identity-churn-10.extreme/memory/mounted | 4620 KiB | 4620 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.extreme/plain/burst | 16.02 ms | 23.13 ms | -3.2% |
| entities-identity-churn-10.extreme/plain/cold | 7.18 ms | 12.37 ms | +1.2% |
| entities-identity-churn-10.extreme/plain/settle | 1.8 µs | 2.2 µs | +7.6% |
| entities-identity-churn-10.extreme/plain/steady | 30.50 ms | 35.57 ms | +19.0% |
| entities-identity-churn-10.extreme/plain/teardown | 360.6 µs | 845.8 µs | +12.5% |
| entities-identity-churn-10.large/compose/burst | 11.79 ms | 17.87 ms | -4.3% |
| entities-identity-churn-10.large/compose/cold | 11.46 ms | 14.83 ms | +40.0% |
| entities-identity-churn-10.large/compose/counts | 54.15 ms | 54.15 ms | +7.6% |
| entities-identity-churn-10.large/compose/settle | 1.4 µs | 3.4 µs | +1.5% |
| entities-identity-churn-10.large/compose/steady | 16.04 ms | 21.30 ms | +12.7% |
| entities-identity-churn-10.large/compose/teardown | 361.3 µs | 418.0 µs | +10.1% |
| entities-identity-churn-10.large/memory/mounted | 1883 KiB | 1883 KiB | -0.4% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.large/plain/burst | 4.54 ms | 5.68 ms | +9.4% |
| entities-identity-churn-10.large/plain/cold | 2.90 ms | 5.50 ms | +26.1% |
| entities-identity-churn-10.large/plain/settle | 1.2 µs | 1.4 µs | +12.3% |
| entities-identity-churn-10.large/plain/steady | 8.93 ms | 11.64 ms | +0.9% |
| entities-identity-churn-10.large/plain/teardown | 122.1 µs | 199.2 µs | +11.4% |
| entities-identity-churn-10.medium/compose/burst | 4.89 ms | 7.19 ms | -39.1% |
| entities-identity-churn-10.medium/compose/cold | 4.34 ms | 6.48 ms | -21.6% |
| entities-identity-churn-10.medium/compose/counts | 24.32 ms | 24.32 ms | -34.8% |
| entities-identity-churn-10.medium/compose/settle | 1.7 µs | 2.2 µs | +82.3% |
| entities-identity-churn-10.medium/compose/steady | 5.07 ms | 6.74 ms | -41.1% |
| entities-identity-churn-10.medium/compose/teardown | 169.3 µs | 290.3 µs | -24.2% |
| entities-identity-churn-10.medium/memory/mounted | 1024 KiB | 1024 KiB | +0.8% |
| entities-identity-churn-10.medium/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| entities-identity-churn-10.medium/plain/burst | 1.51 ms | 3.03 ms | -40.6% |
| entities-identity-churn-10.medium/plain/cold | 1.67 ms | 3.39 ms | -7.9% |
| entities-identity-churn-10.medium/plain/settle | 0.9 µs | 1.5 µs | +31.3% |
| entities-identity-churn-10.medium/plain/steady | 2.81 ms | 4.21 ms | -47.1% |
| entities-identity-churn-10.medium/plain/teardown | 44.8 µs | 95.6 µs | -20.6% |
| entities-identity-churn-50.extreme/compose/burst | 38.98 ms | 61.46 ms | +14.5% |
| entities-identity-churn-50.extreme/compose/cold | 26.36 ms | 50.22 ms | +17.1% |
| entities-identity-churn-50.extreme/compose/counts | 304.38 ms | 304.38 ms | -0.4% |
| entities-identity-churn-50.extreme/compose/settle | 2.4 µs | 2.6 µs | +13.1% |
| entities-identity-churn-50.extreme/compose/steady | 150.77 ms | 179.83 ms | +6.6% |
| entities-identity-churn-50.extreme/compose/teardown | 1.13 ms | 2.34 ms | +20.1% |
| entities-identity-churn-50.extreme/memory/mounted | 4618 KiB | 4618 KiB | +0.2% |
| entities-identity-churn-50.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-identity-churn-50.extreme/plain/burst | 16.60 ms | 23.43 ms | +12.1% |
| entities-identity-churn-50.extreme/plain/cold | 6.53 ms | 17.54 ms | +5.1% |
| entities-identity-churn-50.extreme/plain/settle | 1.9 µs | 2.6 µs | -12.6% |
| entities-identity-churn-50.extreme/plain/steady | 74.58 ms | 85.54 ms | +42.3% |
| entities-identity-churn-50.extreme/plain/teardown | 437.0 µs | 818.1 µs | +27.2% |
| entities-identity-churn-50.large/compose/burst | 14.21 ms | 15.86 ms | +0.8% |
| entities-identity-churn-50.large/compose/cold | 8.36 ms | 14.39 ms | -23.3% |
| entities-identity-churn-50.large/compose/counts | 95.62 ms | 95.62 ms | +0.4% |
| entities-identity-churn-50.large/compose/settle | 1.5 µs | 2.2 µs | -33.7% |
| entities-identity-churn-50.large/compose/steady | 46.29 ms | 58.78 ms | -8.6% |
| entities-identity-churn-50.large/compose/teardown | 381.3 µs | 559.3 µs | -8.6% |
| entities-identity-churn-50.large/memory/mounted | 1991 KiB | 1991 KiB | -0.4% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.large/plain/burst | 4.90 ms | 7.27 ms | +4.7% |
| entities-identity-churn-50.large/plain/cold | 3.05 ms | 7.13 ms | -9.8% |
| entities-identity-churn-50.large/plain/settle | 1.1 µs | 1.3 µs | -30.9% |
| entities-identity-churn-50.large/plain/steady | 21.49 ms | 27.73 ms | +7.0% |
| entities-identity-churn-50.large/plain/teardown | 104.0 µs | 188.5 µs | +0.1% |
| entities-identity-churn-50.medium/compose/burst | 5.96 ms | 7.34 ms | -2.9% |
| entities-identity-churn-50.medium/compose/cold | 3.42 ms | 6.55 ms | +15.7% |
| entities-identity-churn-50.medium/compose/counts | 44.76 ms | 44.76 ms | +5.1% |
| entities-identity-churn-50.medium/compose/settle | 1.2 µs | 1.4 µs | -3.7% |
| entities-identity-churn-50.medium/compose/steady | 18.43 ms | 21.45 ms | +9.4% |
| entities-identity-churn-50.medium/compose/teardown | 186.4 µs | 197.6 µs | +4.4% |
| entities-identity-churn-50.medium/memory/mounted | 1114 KiB | 1114 KiB | +0.0% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 2.26 ms | 3.14 ms | +20.7% |
| entities-identity-churn-50.medium/plain/cold | 1.23 ms | 1.76 ms | +46.3% |
| entities-identity-churn-50.medium/plain/settle | 1.1 µs | 5.3 µs | +7.3% |
| entities-identity-churn-50.medium/plain/steady | 7.03 ms | 9.68 ms | +1.8% |
| entities-identity-churn-50.medium/plain/teardown | 54.5 µs | 123.9 µs | +2.7% |
| entities-identity-churn.extreme/compose/burst | 43.65 ms | 50.03 ms | +4.7% |
| entities-identity-churn.extreme/compose/cold | 17.54 ms | 32.38 ms | -1.0% |
| entities-identity-churn.extreme/compose/counts | 180.91 ms | 180.91 ms | -4.1% |
| entities-identity-churn.extreme/compose/settle | 1.9 µs | 2.3 µs | -15.6% |
| entities-identity-churn.extreme/compose/steady | 76.93 ms | 85.18 ms | -4.9% |
| entities-identity-churn.extreme/compose/teardown | 1.06 ms | 2.73 ms | -5.5% |
| entities-identity-churn.extreme/memory/mounted | 4978 KiB | 4978 KiB | -0.2% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.extreme/plain/burst | 16.08 ms | 19.81 ms | -2.7% |
| entities-identity-churn.extreme/plain/cold | 5.48 ms | 16.13 ms | +7.7% |
| entities-identity-churn.extreme/plain/settle | 1.7 µs | 2.5 µs | -2.7% |
| entities-identity-churn.extreme/plain/steady | 40.84 ms | 48.18 ms | -1.3% |
| entities-identity-churn.extreme/plain/teardown | 411.8 µs | 852.7 µs | -9.4% |
| entities-identity-churn.large/compose/burst | 12.53 ms | 17.16 ms | -12.4% |
| entities-identity-churn.large/compose/cold | 9.91 ms | 22.35 ms | -20.1% |
| entities-identity-churn.large/compose/counts | 68.66 ms | 68.66 ms | -25.7% |
| entities-identity-churn.large/compose/settle | 2.6 µs | 3.3 µs | +90.5% |
| entities-identity-churn.large/compose/steady | 24.98 ms | 57.00 ms | -13.9% |
| entities-identity-churn.large/compose/teardown | 319.4 µs | 637.5 µs | -19.8% |
| entities-identity-churn.large/memory/mounted | 1878 KiB | 1878 KiB | +0.0% |
| entities-identity-churn.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.large/plain/burst | 3.88 ms | 7.02 ms | -14.1% |
| entities-identity-churn.large/plain/cold | 2.65 ms | 5.69 ms | +0.5% |
| entities-identity-churn.large/plain/settle | 1.9 µs | 2.6 µs | +95.7% |
| entities-identity-churn.large/plain/steady | 10.57 ms | 12.40 ms | -26.5% |
| entities-identity-churn.large/plain/teardown | 89.3 µs | 229.1 µs | -21.0% |
| entities-identity-churn.medium/compose/burst | 7.06 ms | 10.98 ms | +18.2% |
| entities-identity-churn.medium/compose/cold | 4.12 ms | 6.21 ms | -0.4% |
| entities-identity-churn.medium/compose/counts | 34.01 ms | 34.01 ms | +8.0% |
| entities-identity-churn.medium/compose/settle | 1.5 µs | 1.7 µs | +25.5% |
| entities-identity-churn.medium/compose/steady | 11.87 ms | 15.38 ms | +1.8% |
| entities-identity-churn.medium/compose/teardown | 215.9 µs | 333.9 µs | +19.3% |
| entities-identity-churn.medium/memory/mounted | 1078 KiB | 1078 KiB | +0.0% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.medium/plain/burst | 2.25 ms | 3.46 ms | +8.1% |
| entities-identity-churn.medium/plain/cold | 1.14 ms | 2.87 ms | +3.9% |
| entities-identity-churn.medium/plain/settle | 1.1 µs | 1.3 µs | +48.9% |
| entities-identity-churn.medium/plain/steady | 6.13 ms | 8.77 ms | +13.6% |
| entities-identity-churn.medium/plain/teardown | 60.5 µs | 84.0 µs | +22.8% |
| entities-integrated.extreme/compose/burst | 20.25 ms | 22.74 ms | +0.0% |
| entities-integrated.extreme/compose/cold | 93.08 ms | 111.46 ms | -11.7% |
| entities-integrated.extreme/compose/counts | 306.24 ms | 306.24 ms | -6.1% |
| entities-integrated.extreme/compose/settle | 2.4 µs | 2.9 µs | +13.0% |
| entities-integrated.extreme/compose/steady | 86.09 ms | 100.95 ms | -8.5% |
| entities-integrated.extreme/compose/teardown | 53.52 ms | 57.68 ms | -3.2% |
| entities-integrated.extreme/memory/mounted | 43834 KiB | 43834 KiB | +2.9% |
| entities-integrated.extreme/memory/teardown | 16 KiB | 16 KiB | +100.0% |
| entities-integrated.extreme/plain/burst | 6.76 ms | 8.04 ms | +12.1% |
| entities-integrated.extreme/plain/cold | 24.43 ms | 45.60 ms | -25.1% |
| entities-integrated.extreme/plain/settle | 1.9 µs | 2.5 µs | +18.3% |
| entities-integrated.extreme/plain/steady | 28.23 ms | 38.68 ms | +13.9% |
| entities-integrated.extreme/plain/teardown | 25.04 ms | 27.95 ms | +3.5% |
| entities-integrated.large/compose/burst | 8.41 ms | 10.24 ms | -2.9% |
| entities-integrated.large/compose/cold | 28.99 ms | 42.16 ms | +0.8% |
| entities-integrated.large/compose/counts | 113.42 ms | 113.42 ms | -10.6% |
| entities-integrated.large/compose/settle | 1.9 µs | 2.5 µs | +13.5% |
| entities-integrated.large/compose/steady | 36.46 ms | 45.76 ms | -4.3% |
| entities-integrated.large/compose/teardown | 12.36 ms | 16.08 ms | +5.2% |
| entities-integrated.large/memory/mounted | 18093 KiB | 18093 KiB | +0.0% |
| entities-integrated.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-integrated.large/plain/burst | 2.15 ms | 5.62 ms | -1.3% |
| entities-integrated.large/plain/cold | 6.84 ms | 14.98 ms | -34.2% |
| entities-integrated.large/plain/settle | 1.3 µs | 1.6 µs | -3.0% |
| entities-integrated.large/plain/steady | 10.09 ms | 17.81 ms | -5.5% |
| entities-integrated.large/plain/teardown | 4.72 ms | 5.98 ms | -6.7% |
| entities-integrated.medium/compose/burst | 4.96 ms | 9.53 ms | -27.0% |
| entities-integrated.medium/compose/cold | 15.53 ms | 22.69 ms | -14.0% |
| entities-integrated.medium/compose/counts | 63.82 ms | 63.82 ms | -32.0% |
| entities-integrated.medium/compose/settle | 2.1 µs | 2.5 µs | +44.4% |
| entities-integrated.medium/compose/steady | 24.83 ms | 34.21 ms | -33.8% |
| entities-integrated.medium/compose/teardown | 7.72 ms | 10.40 ms | +12.6% |
| entities-integrated.medium/memory/mounted | 9835 KiB | 9835 KiB | +0.0% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.medium/plain/burst | 1.58 ms | 5.03 ms | -31.5% |
| entities-integrated.medium/plain/cold | 5.61 ms | 9.40 ms | -2.5% |
| entities-integrated.medium/plain/settle | 1.9 µs | 2.3 µs | +67.4% |
| entities-integrated.medium/plain/steady | 7.51 ms | 13.03 ms | -27.1% |
| entities-integrated.medium/plain/teardown | 2.86 ms | 4.52 ms | +11.6% |
| entities-relevance-saturated.extreme/compose/burst | 71.38 ms | 78.70 ms | -2.8% |
| entities-relevance-saturated.extreme/compose/cold | 24.80 ms | 34.11 ms | +6.0% |
| entities-relevance-saturated.extreme/compose/counts | 192.87 ms | 192.87 ms | +0.1% |
| entities-relevance-saturated.extreme/compose/settle | 2.2 µs | 2.7 µs | +0.1% |
| entities-relevance-saturated.extreme/compose/steady | 51.07 ms | 69.69 ms | +22.0% |
| entities-relevance-saturated.extreme/compose/teardown | 12.86 ms | 13.61 ms | +7.3% |
| entities-relevance-saturated.extreme/memory/mounted | 13167 KiB | 13167 KiB | -0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 16.10 ms | 25.20 ms | +3.5% |
| entities-relevance-saturated.extreme/plain/cold | 7.17 ms | 15.95 ms | -6.9% |
| entities-relevance-saturated.extreme/plain/settle | 2.4 µs | 2.6 µs | +5.1% |
| entities-relevance-saturated.extreme/plain/steady | 94.21 ms | 115.73 ms | +24.8% |
| entities-relevance-saturated.extreme/plain/teardown | 2.73 ms | 3.43 ms | -23.1% |
| entities-relevance-saturated.large/compose/burst | 23.79 ms | 30.21 ms | +6.8% |
| entities-relevance-saturated.large/compose/cold | 9.46 ms | 11.53 ms | -4.2% |
| entities-relevance-saturated.large/compose/counts | 79.45 ms | 79.45 ms | +0.5% |
| entities-relevance-saturated.large/compose/settle | 1.4 µs | 1.8 µs | -13.8% |
| entities-relevance-saturated.large/compose/steady | 14.99 ms | 24.65 ms | -3.6% |
| entities-relevance-saturated.large/compose/teardown | 2.85 ms | 3.31 ms | -5.6% |
| entities-relevance-saturated.large/memory/mounted | 5297 KiB | 5297 KiB | +0.2% |
| entities-relevance-saturated.large/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| entities-relevance-saturated.large/plain/burst | 5.85 ms | 8.72 ms | +10.7% |
| entities-relevance-saturated.large/plain/cold | 3.03 ms | 5.96 ms | -3.0% |
| entities-relevance-saturated.large/plain/settle | 1.5 µs | 2.0 µs | +2.3% |
| entities-relevance-saturated.large/plain/steady | 31.61 ms | 39.75 ms | +13.4% |
| entities-relevance-saturated.large/plain/teardown | 975.5 µs | 1.13 ms | -14.6% |
| entities-relevance-saturated.medium/compose/burst | 9.20 ms | 13.03 ms | -24.8% |
| entities-relevance-saturated.medium/compose/cold | 4.62 ms | 8.71 ms | -10.9% |
| entities-relevance-saturated.medium/compose/counts | 28.46 ms | 28.46 ms | -23.5% |
| entities-relevance-saturated.medium/compose/settle | 1.3 µs | 1.5 µs | -39.3% |
| entities-relevance-saturated.medium/compose/steady | 7.61 ms | 10.18 ms | +11.4% |
| entities-relevance-saturated.medium/compose/teardown | 936.7 µs | 1.36 ms | -32.4% |
| entities-relevance-saturated.medium/memory/mounted | 2636 KiB | 2636 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-saturated.medium/plain/burst | 2.14 ms | 3.65 ms | -27.8% |
| entities-relevance-saturated.medium/plain/cold | 1.36 ms | 3.57 ms | -14.3% |
| entities-relevance-saturated.medium/plain/settle | 1.2 µs | 1.7 µs | -30.6% |
| entities-relevance-saturated.medium/plain/steady | 13.51 ms | 17.70 ms | -1.2% |
| entities-relevance-saturated.medium/plain/teardown | 368.6 µs | 572.4 µs | -43.4% |
| entities-relevance-sweep.extreme/compose/burst | 110.79 ms | 130.56 ms | -13.5% |
| entities-relevance-sweep.extreme/compose/cold | 27.01 ms | 44.38 ms | -10.1% |
| entities-relevance-sweep.extreme/compose/counts | 315.77 ms | 315.77 ms | -6.9% |
| entities-relevance-sweep.extreme/compose/settle | 2.6 µs | 3.8 µs | -3.8% |
| entities-relevance-sweep.extreme/compose/steady | 113.66 ms | 132.39 ms | +5.3% |
| entities-relevance-sweep.extreme/compose/teardown | 13.00 ms | 15.13 ms | -5.0% |
| entities-relevance-sweep.extreme/memory/mounted | 13211 KiB | 13211 KiB | +0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 8 KiB | 8 KiB | -50.0% |
| entities-relevance-sweep.extreme/plain/burst | 35.62 ms | 55.21 ms | +14.8% |
| entities-relevance-sweep.extreme/plain/cold | 8.24 ms | 20.42 ms | -6.3% |
| entities-relevance-sweep.extreme/plain/settle | 2.6 µs | 4.5 µs | +0.3% |
| entities-relevance-sweep.extreme/plain/steady | 29.59 ms | 39.27 ms | +14.8% |
| entities-relevance-sweep.extreme/plain/teardown | 3.17 ms | 4.27 ms | -17.6% |
| entities-relevance-sweep.large/compose/burst | 39.81 ms | 48.97 ms | +5.6% |
| entities-relevance-sweep.large/compose/cold | 9.33 ms | 15.63 ms | -12.3% |
| entities-relevance-sweep.large/compose/counts | 116.44 ms | 116.44 ms | +6.3% |
| entities-relevance-sweep.large/compose/settle | 1.6 µs | 2.6 µs | -11.3% |
| entities-relevance-sweep.large/compose/steady | 41.92 ms | 49.73 ms | +21.8% |
| entities-relevance-sweep.large/compose/teardown | 3.07 ms | 4.00 ms | -5.2% |
| entities-relevance-sweep.large/memory/mounted | 5305 KiB | 5305 KiB | +0.1% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.large/plain/burst | 9.68 ms | 14.38 ms | +8.3% |
| entities-relevance-sweep.large/plain/cold | 4.63 ms | 7.27 ms | +30.1% |
| entities-relevance-sweep.large/plain/settle | 1.4 µs | 1.7 µs | -10.1% |
| entities-relevance-sweep.large/plain/steady | 9.64 ms | 13.02 ms | +8.2% |
| entities-relevance-sweep.large/plain/teardown | 812.2 µs | 1.06 ms | -23.5% |
| entities-relevance-sweep.medium/compose/burst | 20.05 ms | 25.14 ms | -1.0% |
| entities-relevance-sweep.medium/compose/cold | 4.82 ms | 8.49 ms | -7.6% |
| entities-relevance-sweep.medium/compose/counts | 62.59 ms | 62.59 ms | -11.7% |
| entities-relevance-sweep.medium/compose/settle | 1.7 µs | 2.5 µs | -0.9% |
| entities-relevance-sweep.medium/compose/steady | 20.52 ms | 26.08 ms | +5.8% |
| entities-relevance-sweep.medium/compose/teardown | 1.30 ms | 1.65 ms | +4.3% |
| entities-relevance-sweep.medium/memory/mounted | 2645 KiB | 2645 KiB | -0.3% |
| entities-relevance-sweep.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-relevance-sweep.medium/plain/burst | 4.56 ms | 8.37 ms | -10.1% |
| entities-relevance-sweep.medium/plain/cold | 2.11 ms | 5.98 ms | +16.8% |
| entities-relevance-sweep.medium/plain/settle | 1.3 µs | 1.6 µs | +27.5% |
| entities-relevance-sweep.medium/plain/steady | 4.33 ms | 6.98 ms | -16.3% |
| entities-relevance-sweep.medium/plain/teardown | 433.1 µs | 597.8 µs | -16.7% |
| entity-labels-sparse.extreme/compose/burst | 23.04 ms | 27.61 ms | -4.5% |
| entity-labels-sparse.extreme/compose/cold | 16.33 ms | 23.72 ms | -1.6% |
| entity-labels-sparse.extreme/compose/counts | 70.87 ms | 70.87 ms | -0.1% |
| entity-labels-sparse.extreme/compose/settle | 1.4 µs | 2.1 µs | -3.6% |
| entity-labels-sparse.extreme/compose/steady | 2.65 ms | 3.19 ms | -5.7% |
| entity-labels-sparse.extreme/compose/teardown | 10.38 ms | 11.73 ms | +1.7% |
| entity-labels-sparse.extreme/memory/mounted | 12988 KiB | 12988 KiB | +0.0% |
| entity-labels-sparse.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.extreme/plain/burst | 6.16 ms | 9.68 ms | -10.8% |
| entity-labels-sparse.extreme/plain/cold | 5.75 ms | 8.35 ms | -16.7% |
| entity-labels-sparse.extreme/plain/settle | 1.1 µs | 1.2 µs | -17.1% |
| entity-labels-sparse.extreme/plain/steady | 764.5 µs | 856.2 µs | -12.7% |
| entity-labels-sparse.extreme/plain/teardown | 4.99 ms | 5.34 ms | -10.0% |
| entity-labels-sparse.large/compose/burst | 9.62 ms | 12.45 ms | -9.2% |
| entity-labels-sparse.large/compose/cold | 7.36 ms | 9.43 ms | -4.7% |
| entity-labels-sparse.large/compose/counts | 30.65 ms | 30.65 ms | +5.1% |
| entity-labels-sparse.large/compose/settle | 1.3 µs | 1.7 µs | +4.9% |
| entity-labels-sparse.large/compose/steady | 1.36 ms | 1.48 ms | -8.8% |
| entity-labels-sparse.large/compose/teardown | 3.35 ms | 4.17 ms | -5.1% |
| entity-labels-sparse.large/memory/mounted | 6752 KiB | 6752 KiB | +0.1% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.large/plain/burst | 3.19 ms | 6.55 ms | +5.6% |
| entity-labels-sparse.large/plain/cold | 2.79 ms | 6.25 ms | +26.6% |
| entity-labels-sparse.large/plain/settle | 1.2 µs | 1.8 µs | +5.4% |
| entity-labels-sparse.large/plain/steady | 371.6 µs | 418.1 µs | +9.2% |
| entity-labels-sparse.large/plain/teardown | 1.69 ms | 2.10 ms | +2.5% |
| entity-labels-sparse.medium/compose/burst | 2.79 ms | 3.29 ms | -45.0% |
| entity-labels-sparse.medium/compose/cold | 2.35 ms | 3.13 ms | -42.7% |
| entity-labels-sparse.medium/compose/counts | 10.30 ms | 10.30 ms | -44.9% |
| entity-labels-sparse.medium/compose/settle | 0.6 µs | 0.7 µs | -34.9% |
| entity-labels-sparse.medium/compose/steady | 451.8 µs | 467.7 µs | -48.2% |
| entity-labels-sparse.medium/compose/teardown | 756.6 µs | 975.4 µs | -46.9% |
| entity-labels-sparse.medium/memory/mounted | 2978 KiB | 2978 KiB | -0.3% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.medium/plain/burst | 709.5 µs | 1.10 ms | -50.0% |
| entity-labels-sparse.medium/plain/cold | 777.3 µs | 1.43 ms | -63.1% |
| entity-labels-sparse.medium/plain/settle | 0.4 µs | 0.4 µs | -37.6% |
| entity-labels-sparse.medium/plain/steady | 122.5 µs | 133.7 µs | -42.4% |
| entity-labels-sparse.medium/plain/teardown | 301.2 µs | 420.0 µs | -37.5% |
| entity-labels.extreme/compose/burst | 32.59 ms | 38.01 ms | -5.7% |
| entity-labels.extreme/compose/cold | 22.15 ms | 26.70 ms | -2.9% |
| entity-labels.extreme/compose/counts | 121.33 ms | 121.33 ms | -14.4% |
| entity-labels.extreme/compose/settle | 2.4 µs | 2.6 µs | +24.9% |
| entity-labels.extreme/compose/steady | 23.27 ms | 26.66 ms | -25.1% |
| entity-labels.extreme/compose/teardown | 13.45 ms | 14.03 ms | +0.0% |
| entity-labels.extreme/memory/mounted | 13484 KiB | 13484 KiB | +0.0% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.extreme/plain/burst | 10.35 ms | 14.09 ms | +2.8% |
| entity-labels.extreme/plain/cold | 8.68 ms | 13.87 ms | -9.1% |
| entity-labels.extreme/plain/settle | 1.5 µs | 1.9 µs | +51.6% |
| entity-labels.extreme/plain/steady | 1.07 ms | 1.24 ms | +16.5% |
| entity-labels.extreme/plain/teardown | 6.93 ms | 7.65 ms | +22.5% |
| entity-labels.large/compose/burst | 10.66 ms | 13.53 ms | +6.3% |
| entity-labels.large/compose/cold | 9.26 ms | 12.01 ms | +19.5% |
| entity-labels.large/compose/counts | 46.09 ms | 46.09 ms | +5.3% |
| entity-labels.large/compose/settle | 1.4 µs | 1.6 µs | +14.0% |
| entity-labels.large/compose/steady | 7.53 ms | 8.51 ms | +2.0% |
| entity-labels.large/compose/teardown | 3.63 ms | 3.86 ms | +1.6% |
| entity-labels.large/memory/mounted | 7014 KiB | 7014 KiB | -0.1% |
| entity-labels.large/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| entity-labels.large/plain/burst | 2.71 ms | 4.96 ms | +4.1% |
| entity-labels.large/plain/cold | 2.95 ms | 5.07 ms | +11.3% |
| entity-labels.large/plain/settle | 1.0 µs | 1.5 µs | -5.6% |
| entity-labels.large/plain/steady | 389.7 µs | 438.5 µs | +11.6% |
| entity-labels.large/plain/teardown | 1.72 ms | 1.98 ms | +7.6% |
| entity-labels.medium/compose/burst | 4.19 ms | 6.77 ms | -28.5% |
| entity-labels.medium/compose/cold | 4.81 ms | 5.90 ms | +3.6% |
| entity-labels.medium/compose/counts | 19.09 ms | 19.09 ms | -21.0% |
| entity-labels.medium/compose/settle | 1.4 µs | 1.6 µs | +27.0% |
| entity-labels.medium/compose/steady | 4.32 ms | 5.10 ms | -32.6% |
| entity-labels.medium/compose/teardown | 1.32 ms | 1.73 ms | -10.0% |
| entity-labels.medium/memory/mounted | 3115 KiB | 3115 KiB | +0.3% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.35 ms | 2.01 ms | -4.1% |
| entity-labels.medium/plain/cold | 2.16 ms | 4.12 ms | -2.5% |
| entity-labels.medium/plain/settle | 1.0 µs | 1.1 µs | +68.9% |
| entity-labels.medium/plain/steady | 209.6 µs | 229.8 µs | -4.2% |
| entity-labels.medium/plain/teardown | 529.8 µs | 651.4 µs | +9.2% |
| events/compose | 9.41 ms | 14.72 ms | -12.0% |
| events/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 9.73 ms | 10.53 ms | +7.1% |
| inspector.extreme/compose/burst | 7.49 ms | 9.96 ms | +5.5% |
| inspector.extreme/compose/cold | 16.22 ms | 26.80 ms | -2.6% |
| inspector.extreme/compose/counts | 30.41 ms | 30.41 ms | -4.8% |
| inspector.extreme/compose/settle | 1.4 µs | 1.8 µs | +38.8% |
| inspector.extreme/compose/steady | 203.0 µs | 249.1 µs | +8.0% |
| inspector.extreme/compose/teardown | 2.56 ms | 3.24 ms | +20.6% |
| inspector.extreme/memory/mounted | 18497 KiB | 18497 KiB | +0.0% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.extreme/plain/burst | 1.32 ms | 1.57 ms | -0.5% |
| inspector.extreme/plain/cold | 7.07 ms | 10.70 ms | +11.3% |
| inspector.extreme/plain/settle | 0.9 µs | 1.2 µs | +37.4% |
| inspector.extreme/plain/steady | 83.9 µs | 116.4 µs | +30.2% |
| inspector.extreme/plain/teardown | 5.72 ms | 6.35 ms | +8.9% |
| inspector.large/compose/burst | 2.70 ms | 4.01 ms | -31.5% |
| inspector.large/compose/cold | 5.39 ms | 9.13 ms | -26.0% |
| inspector.large/compose/counts | 14.57 ms | 14.57 ms | -8.2% |
| inspector.large/compose/settle | 1.1 µs | 1.3 µs | -36.9% |
| inspector.large/compose/steady | 152.7 µs | 176.2 µs | -38.4% |
| inspector.large/compose/teardown | 994.3 µs | 1.37 ms | -34.8% |
| inspector.large/memory/mounted | 6590 KiB | 6590 KiB | +0.1% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 543.1 µs | 910.9 µs | -13.9% |
| inspector.large/plain/cold | 2.73 ms | 3.61 ms | -18.3% |
| inspector.large/plain/settle | 0.6 µs | 1.0 µs | +2.6% |
| inspector.large/plain/steady | 59.3 µs | 81.5 µs | -19.3% |
| inspector.large/plain/teardown | 1.56 ms | 1.98 ms | -4.3% |
| inspector.medium/compose/burst | 698.4 µs | 884.2 µs | -52.2% |
| inspector.medium/compose/cold | 891.8 µs | 1.93 ms | -49.8% |
| inspector.medium/compose/counts | 2.44 ms | 2.44 ms | -48.9% |
| inspector.medium/compose/settle | 0.4 µs | 0.5 µs | -36.6% |
| inspector.medium/compose/steady | 101.2 µs | 110.7 µs | -47.7% |
| inspector.medium/compose/teardown | 212.0 µs | 293.2 µs | -48.3% |
| inspector.medium/memory/mounted | 1880 KiB | 1880 KiB | +0.0% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 133.8 µs | 160.0 µs | -45.0% |
| inspector.medium/plain/cold | 511.0 µs | 1.29 ms | -52.4% |
| inspector.medium/plain/settle | 0.3 µs | 0.3 µs | -46.8% |
| inspector.medium/plain/steady | 36.0 µs | 42.7 µs | -42.1% |
| inspector.medium/plain/teardown | 226.5 µs | 267.1 µs | -35.7% |
| keyed-append/compose | 738.8 µs | 903.5 µs | -0.8% |
| keyed-append/memory/mounted | 2430 KiB | 2430 KiB | -0.3% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-append/plain | 1.10 ms | 1.43 ms | -1.7% |
| keyed-insert/compose | 1.48 ms | 2.03 ms | -46.7% |
| keyed-insert/memory/mounted | 2442 KiB | 2442 KiB | +0.0% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-insert/plain | 1.09 ms | 1.40 ms | -36.8% |
| keyed-prepend/compose | 3.14 ms | 4.11 ms | -3.6% |
| keyed-prepend/memory/mounted | 2438 KiB | 2438 KiB | +0.0% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-prepend/plain | 1.78 ms | 1.96 ms | +23.3% |
| keyed-remove/compose | 1.85 ms | 2.04 ms | -13.9% |
| keyed-remove/memory/mounted | 2437 KiB | 2437 KiB | +0.0% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-remove/plain | 1.26 ms | 1.48 ms | -10.1% |
| keyed-replace/compose | 32.14 ms | 33.91 ms | -14.2% |
| keyed-replace/memory/mounted | 2489 KiB | 2489 KiB | +0.3% |
| keyed-replace/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| keyed-replace/plain | 19.90 ms | 21.17 ms | -4.0% |
| keyed-reverse/compose | 1.49 ms | 1.68 ms | -52.5% |
| keyed-reverse/memory/mounted | 2433 KiB | 2433 KiB | +0.0% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 833.1 µs | 970.0 µs | -41.4% |
| keyed-rotate/compose | 1.57 ms | 1.67 ms | +4.1% |
| keyed-rotate/memory/mounted | 2442 KiB | 2442 KiB | +0.7% |
| keyed-rotate/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-rotate/plain | 951.9 µs | 1.11 ms | -0.9% |
| keyed-shuffle/compose | 1.40 ms | 2.65 ms | -55.9% |
| keyed-shuffle/memory/mounted | 2433 KiB | 2433 KiB | -0.3% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 809.0 µs | 859.4 µs | -46.6% |
| mount-cycles/compose | 14.57 ms | 15.00 ms | +5.4% |
| mount-cycles/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| mount-cycles/plain | 10.60 ms | 12.27 ms | -7.6% |
| mount-dispose/compose | 7.09 ms | 9.65 ms | -22.0% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | — |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 5.99 ms | 7.53 ms | -15.5% |
| ordered-window-scroll/compose | 177.5 µs | 187.3 µs | -10.8% |
| ordered-window-scroll/memory/mounted | 1191 KiB | 1191 KiB | +0.0% |
| ordered-window-scroll/memory/teardown | 1 KiB | 1 KiB | — |
| projection-keyed-append-500/compose | 5.25 ms | 6.00 ms | -59.7% |
| projection-keyed-append-500/memory/mounted | 3418 KiB | 3418 KiB | +0.2% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/plain | 1.47 ms | 1.80 ms | -34.4% |
| projection-observe-100/compose | 1.05 ms | 1.52 ms | -3.7% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +12.1% |
| projection-observe-100/memory/teardown | 1 KiB | 1 KiB | — |
| projection-selection-500/compose | 1.06 ms | 1.12 ms | -22.0% |
| projection-selection-500/memory/mounted | 4342 KiB | 4342 KiB | +0.2% |
| projection-selection-500/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| projection-selection-500/plain | 157.5 µs | 220.0 µs | -11.2% |
| scene-2d.extreme/compose/burst | 24.47 ms | 32.20 ms | -14.3% |
| scene-2d.extreme/compose/cold | 9.45 ms | 21.90 ms | -1.7% |
| scene-2d.extreme/compose/counts | 183.38 ms | 183.38 ms | -13.9% |
| scene-2d.extreme/compose/settle | 2.2 µs | 2.7 µs | +18.6% |
| scene-2d.extreme/compose/steady | 76.65 ms | 82.46 ms | -13.6% |
| scene-2d.extreme/compose/teardown | 1.01 ms | 1.31 ms | -23.9% |
| scene-2d.extreme/memory/mounted | 10298 KiB | 10298 KiB | +0.0% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.extreme/plain/burst | 8.30 ms | 12.31 ms | -10.2% |
| scene-2d.extreme/plain/cold | 1.38 ms | 2.74 ms | -12.1% |
| scene-2d.extreme/plain/settle | 1.9 µs | 2.3 µs | -1.5% |
| scene-2d.extreme/plain/steady | 45.22 ms | 50.92 ms | -14.3% |
| scene-2d.extreme/plain/teardown | 512.6 µs | 571.5 µs | -10.6% |
| scene-2d.large/compose/burst | 27.14 ms | 30.40 ms | +27.4% |
| scene-2d.large/compose/cold | 4.33 ms | 6.79 ms | -24.8% |
| scene-2d.large/compose/counts | 151.00 ms | 151.00 ms | -4.6% |
| scene-2d.large/compose/settle | 1.9 µs | 2.3 µs | -15.5% |
| scene-2d.large/compose/steady | 67.48 ms | 75.18 ms | -9.8% |
| scene-2d.large/compose/teardown | 947.0 µs | 1.12 ms | -16.8% |
| scene-2d.large/memory/mounted | 4330 KiB | 4330 KiB | -0.2% |
| scene-2d.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.large/plain/burst | 9.46 ms | 11.97 ms | +7.3% |
| scene-2d.large/plain/cold | 1.61 ms | 2.89 ms | +13.3% |
| scene-2d.large/plain/settle | 1.9 µs | 2.5 µs | +1.6% |
| scene-2d.large/plain/steady | 43.03 ms | 45.95 ms | +3.8% |
| scene-2d.large/plain/teardown | 477.0 µs | 627.2 µs | -8.4% |
| scene-2d.medium/compose/burst | 17.68 ms | 23.36 ms | -2.3% |
| scene-2d.medium/compose/cold | 4.53 ms | 5.18 ms | -12.8% |
| scene-2d.medium/compose/counts | 121.62 ms | 121.62 ms | -19.2% |
| scene-2d.medium/compose/settle | 1.9 µs | 2.7 µs | +30.5% |
| scene-2d.medium/compose/steady | 53.60 ms | 57.66 ms | -22.6% |
| scene-2d.medium/compose/teardown | 850.2 µs | 1.36 ms | -16.6% |
| scene-2d.medium/memory/mounted | 2407 KiB | 2407 KiB | -0.3% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 6.29 ms | 9.56 ms | -9.5% |
| scene-2d.medium/plain/cold | 2.24 ms | 3.73 ms | +57.0% |
| scene-2d.medium/plain/settle | 1.5 µs | 1.7 µs | +14.0% |
| scene-2d.medium/plain/steady | 33.37 ms | 36.45 ms | -13.2% |
| scene-2d.medium/plain/teardown | 565.2 µs | 752.9 µs | +19.4% |
| scene-3d/compose | 5.45 ms | 7.79 ms | -35.3% |
| scene-3d/memory/mounted | 1390 KiB | 1390 KiB | +0.6% |
| scene-3d/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| scene-3d/plain | 3.00 ms | 4.63 ms | -24.1% |
| session-cycle.extreme/compose/burst | 109.73 ms | 202.32 ms | +18.7% |
| session-cycle.extreme/compose/cold | 4.4 µs | 6.5 µs | -10.7% |
| session-cycle.extreme/compose/counts | 355.46 ms | 355.46 ms | +5.5% |
| session-cycle.extreme/compose/settle | 2.8 µs | 3.1 µs | +21.4% |
| session-cycle.extreme/compose/steady | 208.26 ms | 261.51 ms | -2.6% |
| session-cycle.extreme/compose/teardown | 2.7 µs | 3.0 µs | +20.5% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| session-cycle.extreme/plain/burst | 130.05 ms | 179.92 ms | +26.0% |
| session-cycle.extreme/plain/cold | 5.5 µs | 7.0 µs | +23.3% |
| session-cycle.extreme/plain/settle | 2.9 µs | 3.2 µs | +33.8% |
| session-cycle.extreme/plain/steady | 218.80 ms | 247.96 ms | -0.9% |
| session-cycle.extreme/plain/teardown | 2.7 µs | 3.1 µs | +15.9% |
| session-cycle.large/compose/burst | 39.90 ms | 68.46 ms | -2.5% |
| session-cycle.large/compose/cold | 4.8 µs | 6.9 µs | +16.5% |
| session-cycle.large/compose/counts | 125.91 ms | 125.91 ms | -5.0% |
| session-cycle.large/compose/settle | 2.2 µs | 2.6 µs | +24.8% |
| session-cycle.large/compose/steady | 71.61 ms | 98.68 ms | -5.8% |
| session-cycle.large/compose/teardown | 2.4 µs | 3.2 µs | +35.9% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 37.34 ms | 56.78 ms | +1.6% |
| session-cycle.large/plain/cold | 4.7 µs | 6.4 µs | +0.9% |
| session-cycle.large/plain/settle | 2.3 µs | 2.6 µs | +7.6% |
| session-cycle.large/plain/steady | 67.63 ms | 87.92 ms | -3.0% |
| session-cycle.large/plain/teardown | 2.2 µs | 2.6 µs | +9.8% |
| session-cycle.medium/compose/burst | 9.13 ms | 14.61 ms | -3.9% |
| session-cycle.medium/compose/cold | 2.5 µs | 3.6 µs | -41.3% |
| session-cycle.medium/compose/counts | 36.95 ms | 36.95 ms | +3.3% |
| session-cycle.medium/compose/settle | 1.1 µs | 1.2 µs | -41.0% |
| session-cycle.medium/compose/steady | 17.05 ms | 22.63 ms | -11.4% |
| session-cycle.medium/compose/teardown | 1.0 µs | 1.1 µs | -40.9% |
| session-cycle.medium/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 12.46 ms | 18.29 ms | -1.8% |
| session-cycle.medium/plain/cold | 2.7 µs | 3.8 µs | -22.5% |
| session-cycle.medium/plain/settle | 1.2 µs | 1.6 µs | -36.4% |
| session-cycle.medium/plain/steady | 13.96 ms | 25.59 ms | -26.3% |
| session-cycle.medium/plain/teardown | 1.1 µs | 1.5 µs | -38.0% |
| spatial-scene.extreme/compose/burst | 82.15 ms | 97.98 ms | -7.7% |
| spatial-scene.extreme/compose/cold | 7.09 ms | 12.97 ms | +7.6% |
| spatial-scene.extreme/compose/counts | 169.76 ms | 169.76 ms | +1.0% |
| spatial-scene.extreme/compose/settle | 1.4 µs | 1.9 µs | -9.9% |
| spatial-scene.extreme/compose/steady | 36.67 ms | 44.18 ms | -0.3% |
| spatial-scene.extreme/compose/teardown | 2.85 ms | 3.53 ms | -5.4% |
| spatial-scene.extreme/memory/mounted | 8326 KiB | 8326 KiB | +0.3% |
| spatial-scene.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.extreme/plain/burst | 39.11 ms | 48.28 ms | -0.9% |
| spatial-scene.extreme/plain/cold | 2.19 ms | 7.52 ms | +2.1% |
| spatial-scene.extreme/plain/settle | 1.4 µs | 1.9 µs | -1.7% |
| spatial-scene.extreme/plain/steady | 55.25 ms | 60.49 ms | +1.1% |
| spatial-scene.extreme/plain/teardown | 1.55 ms | 2.36 ms | +0.2% |
| spatial-scene.large/compose/burst | 26.62 ms | 29.34 ms | -17.2% |
| spatial-scene.large/compose/cold | 2.93 ms | 4.26 ms | +0.9% |
| spatial-scene.large/compose/counts | 61.28 ms | 61.28 ms | -1.6% |
| spatial-scene.large/compose/settle | 1.3 µs | 1.6 µs | -35.0% |
| spatial-scene.large/compose/steady | 15.73 ms | 17.32 ms | +2.0% |
| spatial-scene.large/compose/teardown | 654.1 µs | 802.1 µs | -17.7% |
| spatial-scene.large/memory/mounted | 1905 KiB | 1905 KiB | +0.0% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.large/plain/burst | 11.83 ms | 15.54 ms | -15.8% |
| spatial-scene.large/plain/cold | 926.6 µs | 1.91 ms | -9.9% |
| spatial-scene.large/plain/settle | 1.2 µs | 1.3 µs | -20.2% |
| spatial-scene.large/plain/steady | 19.86 ms | 20.72 ms | +5.1% |
| spatial-scene.large/plain/teardown | 246.5 µs | 364.3 µs | +1.1% |
| spatial-scene.medium/compose/burst | 8.54 ms | 12.01 ms | -28.3% |
| spatial-scene.medium/compose/cold | 851.7 µs | 2.08 ms | -25.4% |
| spatial-scene.medium/compose/counts | 17.26 ms | 17.26 ms | -46.0% |
| spatial-scene.medium/compose/settle | 1.1 µs | 1.9 µs | +11.1% |
| spatial-scene.medium/compose/steady | 5.40 ms | 7.54 ms | -43.5% |
| spatial-scene.medium/compose/teardown | 196.9 µs | 237.0 µs | -32.4% |
| spatial-scene.medium/memory/mounted | 748 KiB | 748 KiB | +1.1% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 3.41 ms | 5.80 ms | -29.9% |
| spatial-scene.medium/plain/cold | 300.3 µs | 647.2 µs | -27.9% |
| spatial-scene.medium/plain/settle | 0.9 µs | 1.1 µs | +9.9% |
| spatial-scene.medium/plain/steady | 5.98 ms | 7.44 ms | -34.3% |
| spatial-scene.medium/plain/teardown | 74.6 µs | 103.0 µs | -32.2% |
| status-panel/compose | 353.6 µs | 399.5 µs | +0.4% |
| status-panel/memory/mounted | 52 KiB | 52 KiB | +0.0% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 163.7 µs | 257.9 µs | +4.9% |
| unwind/compose | 4.59 ms | 5.94 ms | -10.6% |
| unwind/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| unwind/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| unwind/plain | 3.07 ms | 3.94 ms | -2.7% |
| update-batched/compose | 1.94 ms | 2.07 ms | -31.5% |
| update-batched/memory/mounted | 1991 KiB | 1991 KiB | +0.0% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 740.5 µs | 763.7 µs | -27.1% |
| update-fanout/compose | 739.3 µs | 754.3 µs | -55.7% |
| update-fanout/memory/mounted | 1934 KiB | 1934 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 475.2 µs | 490.8 µs | -53.0% |
| update-leaf/compose | 36.3 µs | 40.3 µs | +11.8% |
| update-leaf/memory/mounted | 2963 KiB | 2963 KiB | -0.3% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-leaf/plain | 18.4 µs | 20.6 µs | +32.7% |
| update-repeated/compose | 219.1 µs | 234.7 µs | -15.1% |
| update-repeated/memory/mounted | 10 KiB | 10 KiB | -44.4% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-repeated/plain | 35.5 µs | 36.7 µs | -13.5% |
| virtual-filtered-list.extreme/compose/burst | 447.04 ms | 485.08 ms | -43.1% |
| virtual-filtered-list.extreme/compose/cold | 268.51 ms | 277.46 ms | -42.9% |
| virtual-filtered-list.extreme/compose/counts | 724.34 ms | 724.34 ms | -44.7% |
| virtual-filtered-list.extreme/compose/settle | 2.3 µs | 3.3 µs | +4.7% |
| virtual-filtered-list.extreme/compose/steady | 6.16 ms | 14.69 ms | -53.4% |
| virtual-filtered-list.extreme/compose/teardown | 331.5 µs | 539.9 µs | -41.8% |
| virtual-filtered-list.extreme/memory/mounted | 29182 KiB | 29182 KiB | -0.4% |
| virtual-filtered-list.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| virtual-filtered-list.extreme/plain/burst | 418.34 ms | 432.05 ms | -41.3% |
| virtual-filtered-list.extreme/plain/cold | 265.65 ms | 276.90 ms | -40.6% |
| virtual-filtered-list.extreme/plain/settle | 2.3 µs | 2.6 µs | -7.3% |
| virtual-filtered-list.extreme/plain/steady | 6.23 ms | 10.21 ms | -37.3% |
| virtual-filtered-list.extreme/plain/teardown | 114.7 µs | 1.41 ms | -34.6% |
| virtual-filtered-list.large/compose/burst | 106.25 ms | 112.59 ms | +5.8% |
| virtual-filtered-list.large/compose/cold | 63.67 ms | 76.77 ms | +8.5% |
| virtual-filtered-list.large/compose/counts | 192.47 ms | 192.47 ms | +8.1% |
| virtual-filtered-list.large/compose/settle | 2.2 µs | 2.6 µs | +9.9% |
| virtual-filtered-list.large/compose/steady | 9.18 ms | 12.53 ms | +15.5% |
| virtual-filtered-list.large/compose/teardown | 279.1 µs | 552.4 µs | +3.0% |
| virtual-filtered-list.large/memory/mounted | 6599 KiB | 6599 KiB | +0.1% |
| virtual-filtered-list.large/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| virtual-filtered-list.large/plain/burst | 96.20 ms | 97.42 ms | +6.7% |
| virtual-filtered-list.large/plain/cold | 59.99 ms | 63.99 ms | +8.0% |
| virtual-filtered-list.large/plain/settle | 2.1 µs | 2.7 µs | -3.5% |
| virtual-filtered-list.large/plain/steady | 6.90 ms | 8.19 ms | +9.1% |
| virtual-filtered-list.large/plain/teardown | 95.1 µs | 197.5 µs | +19.1% |
| virtual-filtered-list.medium/compose/burst | 18.65 ms | 21.03 ms | -14.2% |
| virtual-filtered-list.medium/compose/cold | 9.29 ms | 10.64 ms | -6.3% |
| virtual-filtered-list.medium/compose/counts | 43.66 ms | 43.66 ms | -6.7% |
| virtual-filtered-list.medium/compose/settle | 1.3 µs | 3.6 µs | -42.0% |
| virtual-filtered-list.medium/compose/steady | 8.02 ms | 11.38 ms | +9.2% |
| virtual-filtered-list.medium/compose/teardown | 156.4 µs | 196.5 µs | -14.4% |
| virtual-filtered-list.medium/memory/mounted | 1690 KiB | 1690 KiB | +0.0% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| virtual-filtered-list.medium/plain/burst | 15.23 ms | 16.63 ms | -1.6% |
| virtual-filtered-list.medium/plain/cold | 8.82 ms | 10.16 ms | -2.0% |
| virtual-filtered-list.medium/plain/settle | 1.3 µs | 2.0 µs | -44.0% |
| virtual-filtered-list.medium/plain/steady | 5.48 ms | 6.36 ms | +13.7% |
| virtual-filtered-list.medium/plain/teardown | 58.0 µs | 77.2 µs | +4.1% |

## Trends over the last 6 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 6
    line [7066.0, 5543.7, 7237.4, 5686.9, 7152.5, 3484.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [7973.4, 4469.2, 6372.6, 8329.1, 6486.0, 7140.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [10165.4, 9216.8, 9665.2, 9978.1, 9734.6, 9109.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [82802.3, 50581.5, 69828.4, 88769.8, 70657.9, 64308.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.0, 1.4, 0.9, 1.2, 1.1, 1.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [35005.4, 18632.4, 27080.2, 35193.8, 27318.4, 24105.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2433.2, 2448.0, 2047.5, 2462.7, 2150.5, 2393.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [3977.2, 3224.9, 4140.0, 3890.5, 2308.2, 2269.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [5290.3, 4827.2, 5663.1, 4686.6, 3446.3, 3731.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [67246.0, 49519.1, 68492.1, 64174.5, 36431.4, 35580.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 1.5, 1.3, 0.9, 0.7, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [27760.5, 21861.1, 28776.1, 27735.8, 14259.9, 14446.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1322.6, 1369.8, 1473.6, 1235.4, 817.3, 866.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [1323.9, 1003.8, 1015.7, 1393.3, 1350.3, 663.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [1476.2, 1252.8, 1534.1, 2020.1, 1494.5, 1206.9]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [23867.1, 19387.9, 19009.4, 26417.7, 23918.7, 12748.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.6, 0.5, 0.7, 0.6, 0.6, 1.0]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [10761.6, 7884.6, 7858.6, 11580.8, 10732.4, 5078.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [324.9, 265.1, 360.2, 330.2, 364.1, 396.5]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 6
    line [4364.7, 4110.5, 2967.2, 3933.9, 3387.8, 3169.4]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 6
    line [711.2, 800.6, 607.6, 477.6, 634.0, 457.8]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 6
    line [7902.9, 7477.1, 6241.6, 4790.8, 8023.0, 6598.3]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 6
    line [78609.4, 92594.9, 68205.5, 61162.9, 102717.0, 87404.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [1000995.4, 649605.7, 827609.5, 817730.1, 850748.3, 730330.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [577895.2, 378612.6, 488248.8, 479347.6, 508048.6, 418796.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [1654603.7, 1079198.6, 1175097.4, 1250668.3, 1290869.1, 1104561.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.4, 2.3, 2.1, 2.5, 2.7, 3.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [15779.8, 10502.8, 11138.1, 14441.3, 14435.6, 10156.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1548.2, 1027.8, 1454.5, 1218.9, 1300.6, 1440.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [154890.4, 128444.6, 160634.8, 131127.1, 92747.6, 91644.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [85427.7, 67633.1, 88323.0, 75304.4, 50982.4, 50983.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [239021.5, 215132.1, 252864.3, 233980.3, 154574.8, 158490.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.3, 2.6, 2.3, 2.1, 1.4, 1.6]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [12579.7, 10061.1, 11578.2, 12301.5, 7189.3, 7072.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [645.5, 560.0, 667.9, 524.8, 426.5, 419.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [60973.5, 38031.4, 52376.8, 60401.2, 49832.6, 51735.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [34661.7, 22286.8, 27784.8, 34773.5, 27032.4, 29645.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [118514.1, 79511.4, 99478.7, 120244.3, 95518.8, 104134.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 1.7, 2.0, 1.8, 1.8, 1.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [11085.7, 7253.2, 10012.1, 11555.7, 9325.5, 10390.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [321.2, 197.5, 272.8, 300.0, 260.6, 266.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [14803.3, 14614.1, 16726.1, 12786.5, 14954.0, 7729.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [494.7, 460.2, 556.3, 438.8, 498.1, 270.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [24076.5, 20102.2, 26337.7, 16857.9, 22473.3, 10541.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.9, 1.4, 1.4, 1.0, 1.0, 0.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [898.5, 738.2, 915.4, 728.4, 913.1, 480.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [505.0, 483.9, 570.6, 456.2, 552.6, 282.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [9267.5, 7649.3, 8819.0, 7527.5, 4153.5, 4646.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [364.9, 363.0, 352.1, 354.9, 214.0, 213.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [17186.9, 15138.1, 17133.4, 18196.5, 9183.4, 8959.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 1.3, 1.0, 1.0, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [900.6, 740.9, 960.9, 914.2, 562.5, 560.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [293.1, 268.3, 300.4, 261.4, 176.8, 178.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [2903.0, 2205.0, 2099.8, 2974.5, 2556.9, 1658.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [235.7, 151.9, 177.1, 197.7, 205.0, 161.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [6235.9, 4301.7, 4056.7, 5171.3, 5243.2, 2979.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.7, 0.5, 0.6, 0.7, 0.8, 0.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [900.7, 721.7, 726.3, 893.6, 900.0, 463.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [129.6, 93.9, 92.8, 117.3, 114.1, 81.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [43944.8, 49652.7, 47988.8, 29698.3, 43176.2, 39512.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [24318.3, 29383.2, 27673.1, 16670.2, 31766.8, 21022.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [171957.2, 186039.1, 167310.6, 123295.7, 165354.6, 153649.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.5, 2.4, 1.9, 1.4, 2.6, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [55777.6, 53577.7, 50133.5, 39276.8, 46710.4, 50198.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1166.2, 1250.5, 1210.7, 852.8, 1125.1, 1019.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [14223.9, 10112.5, 12562.1, 14156.6, 12318.3, 11792.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [10085.2, 8093.3, 10786.3, 9774.7, 8187.3, 11459.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [61324.7, 43273.8, 49318.3, 59239.5, 50342.9, 54154.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.3, 2.3, 1.3, 1.4, 1.4, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [17757.5, 11250.2, 13808.3, 16812.4, 14226.7, 16035.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [402.0, 334.5, 342.0, 409.0, 328.1, 361.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [6598.0, 5759.0, 5832.8, 7397.0, 8031.5, 4888.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [5533.0, 4973.6, 4379.8, 5367.7, 5532.3, 4337.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [36821.5, 27186.0, 29297.7, 36840.3, 37324.1, 24323.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.0, 0.8, 1.0, 1.0, 0.9, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [8122.5, 6013.4, 6587.9, 8257.8, 8611.3, 5074.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [209.9, 162.9, 178.2, 203.1, 223.5, 169.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [43856.4, 30819.5, 39620.1, 46195.7, 34050.9, 38977.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [35272.0, 22316.5, 25958.4, 25272.5, 22521.0, 26364.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [299395.8, 224918.6, 354874.5, 344164.7, 305465.2, 304375.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.0, 2.3, 2.2, 2.1, 2.1, 2.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [138828.9, 114442.8, 130389.3, 149022.8, 141442.9, 150773.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1113.1, 1008.7, 1135.0, 1142.7, 938.4, 1127.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [14799.5, 16107.6, 15068.8, 9562.3, 14103.5, 14209.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [9959.0, 11012.2, 12054.0, 5995.1, 10893.4, 8360.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [108575.7, 122392.3, 109901.4, 70803.8, 95278.8, 95619.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.4, 2.3, 1.7, 1.2, 2.3, 1.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [54663.7, 53686.1, 49520.9, 35601.7, 50620.8, 46289.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [426.8, 468.9, 421.4, 301.8, 417.1, 381.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [9587.3, 8032.4, 8990.0, 8246.6, 6141.7, 5962.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [7363.0, 4577.9, 5476.0, 5199.7, 2955.3, 3418.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [66811.1, 53620.8, 58818.8, 56716.4, 42587.3, 44764.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.0, 2.4, 1.9, 1.3, 1.2, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [30611.6, 24331.2, 26350.4, 25439.1, 16851.3, 18430.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [343.8, 275.0, 275.3, 250.5, 178.5, 186.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [56918.5, 57816.9, 64861.9, 57298.0, 41668.2, 43647.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [37585.3, 33439.3, 26639.5, 26370.2, 17709.3, 17537.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [299971.8, 290261.6, 275882.9, 246923.8, 188701.7, 180908.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.2, 2.5, 2.6, 2.4, 2.2, 1.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [111100.1, 98602.0, 108843.3, 96709.2, 80918.4, 76932.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1695.6, 1492.8, 1554.0, 1321.7, 1121.2, 1058.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [14579.0, 10613.4, 14545.8, 14630.5, 14294.8, 12525.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [11822.7, 8962.3, 10446.4, 10920.2, 12397.9, 9905.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [106981.6, 68152.6, 84031.0, 81943.8, 92461.0, 68658.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.5, 2.0, 1.2, 1.4, 2.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [32130.3, 24615.2, 26060.1, 29804.4, 29026.2, 24983.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [444.3, 312.1, 398.7, 366.4, 398.2, 319.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [7886.3, 5951.2, 5651.3, 7005.2, 5975.9, 7062.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4741.2, 4034.3, 4349.6, 4621.4, 4139.0, 4123.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [39739.3, 28322.1, 30443.5, 40006.1, 31482.7, 34012.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.9, 1.8, 0.9, 1.2, 1.2, 1.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [13505.6, 10554.5, 10764.4, 14004.6, 11660.6, 11870.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [219.7, 209.5, 176.3, 239.2, 181.0, 215.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [21545.6, 16593.9, 19732.0, 18223.0, 20240.0, 20247.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [108357.4, 97604.6, 94554.7, 68774.7, 105463.9, 93079.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [380852.7, 318600.3, 305469.4, 235747.9, 326134.3, 306238.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.6, 2.6, 2.0, 2.1, 2.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [108117.0, 86268.3, 85563.0, 67830.7, 94100.7, 86092.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [58095.6, 47581.7, 53524.2, 41865.2, 55282.8, 53515.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [12272.4, 8336.9, 9602.7, 10258.2, 8653.9, 8406.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [44369.0, 37505.6, 42657.7, 45583.5, 28770.4, 28986.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [167975.4, 156757.3, 178778.4, 177748.5, 126893.5, 113424.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.9, 2.2, 2.1, 2.1, 1.7, 1.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [59586.7, 47559.2, 52936.9, 56323.7, 38112.9, 36462.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [20125.3, 18784.0, 18141.3, 18008.7, 11747.8, 12361.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [7716.5, 5306.9, 5607.2, 6834.3, 6801.6, 4963.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [21813.3, 15408.9, 18680.9, 19246.9, 18054.5, 15531.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [115027.8, 65603.9, 79817.6, 84277.7, 93806.3, 63815.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.9, 1.1, 1.8, 1.3, 1.5, 2.1]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [43725.5, 23670.9, 26073.3, 34292.7, 37507.0, 24831.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [8434.1, 5180.9, 6439.8, 5700.6, 6849.4, 7715.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [68538.4, 64651.8, 71363.8, 67582.7, 73434.2, 71380.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [30533.7, 18067.7, 24857.5, 26173.7, 23390.4, 24799.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [214046.5, 183672.4, 194654.5, 212861.2, 192775.5, 192873.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.7, 2.8, 2.5, 2.4, 2.2, 2.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [40959.9, 41895.2, 45104.4, 49642.6, 41875.3, 51074.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [12574.4, 12110.7, 12281.4, 13947.6, 11981.9, 12860.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [25138.0, 29117.1, 26084.3, 27208.0, 22278.1, 23787.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [11042.2, 9049.6, 9356.3, 9991.6, 9867.0, 9457.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [93732.8, 86681.3, 82697.6, 91767.0, 79084.2, 79450.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.4, 2.9, 2.0, 1.6, 1.6, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [15319.7, 16098.0, 14467.8, 15851.3, 15552.1, 14989.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2935.6, 4085.6, 3071.7, 3324.2, 3016.4, 2848.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [11385.0, 12950.9, 11111.7, 7729.0, 12240.9, 9202.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4668.4, 5256.4, 5871.1, 3177.0, 5191.4, 4624.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [35454.1, 40535.5, 35093.2, 22790.3, 37201.8, 28456.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.8, 1.7, 1.2, 1.1, 2.1, 1.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [7724.8, 9185.6, 7616.8, 6113.4, 6830.1, 7611.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1145.7, 1272.3, 1097.5, 826.3, 1385.0, 936.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [140397.7, 148326.6, 131611.6, 81796.9, 128068.8, 110792.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [25019.6, 33925.3, 31218.3, 16487.5, 30058.6, 27014.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [373375.2, 386115.4, 369867.2, 235835.5, 339320.5, 315774.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.6, 2.7, 2.1, 1.5, 2.7, 2.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [121050.5, 127031.9, 128855.2, 88021.1, 107979.0, 113656.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [15043.8, 16492.8, 13210.1, 9857.1, 13678.4, 12997.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [41078.1, 34277.5, 38519.9, 43347.7, 37716.2, 39812.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [10292.0, 7577.0, 8738.7, 10809.0, 10632.3, 9326.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [127397.4, 84635.3, 108901.3, 131714.8, 109539.2, 116443.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.6, 2.2, 1.8, 1.8, 1.8, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [43098.3, 26645.0, 36343.2, 42235.9, 34420.2, 41924.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [3211.8, 2923.8, 3086.8, 3432.1, 3239.7, 3070.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [22636.1, 18106.0, 18715.3, 16105.4, 20259.8, 20051.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [6971.5, 6940.3, 6135.0, 3581.2, 5214.3, 4816.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [70724.6, 62309.9, 61495.9, 50995.3, 70898.9, 62593.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.9, 1.0, 1.6, 1.3, 1.7, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [21462.4, 18406.4, 17783.9, 14098.3, 19390.3, 20519.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1468.9, 1088.2, 1098.0, 998.7, 1246.2, 1300.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [35492.8, 38602.6, 34853.2, 34503.4, 24137.3, 23042.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [25381.9, 25373.2, 24411.1, 26921.3, 16595.1, 16327.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [109609.2, 119787.4, 107055.1, 109314.0, 70902.7, 70865.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.2, 3.1, 2.5, 1.8, 1.5, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [4326.5, 4520.8, 4564.6, 4269.4, 2805.8, 2646.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [14348.5, 15324.6, 15509.0, 13026.3, 10207.1, 10376.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [14055.7, 10898.0, 14228.7, 13100.6, 10595.1, 9615.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [9940.6, 12355.7, 14006.6, 13761.2, 7721.3, 7356.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [47881.0, 46492.0, 47396.1, 44780.0, 29172.0, 30652.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.8, 1.7, 1.6, 1.3, 1.3, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [2208.7, 1616.4, 2008.0, 1870.3, 1496.1, 1364.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [4892.3, 4018.5, 4929.6, 4478.3, 3532.1, 3350.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [5473.9, 4110.7, 5427.5, 4373.5, 5080.1, 2794.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4287.2, 4624.6, 4364.6, 3852.2, 4096.7, 2347.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [19123.3, 18176.0, 18997.5, 15044.3, 18674.9, 10296.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.9, 1.2, 1.3, 0.7, 0.9, 0.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [863.8, 726.5, 899.3, 732.0, 872.4, 451.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1391.5, 1238.5, 1467.3, 1201.7, 1425.7, 756.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [35946.3, 27146.4, 29329.0, 24353.0, 34556.2, 32586.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [28235.2, 27816.7, 22586.1, 16003.2, 22804.4, 22148.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [154106.7, 124071.9, 108745.5, 95561.3, 141698.7, 121327.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.4, 1.6, 1.9, 1.6, 1.9, 2.4]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [34056.0, 30224.5, 21788.0, 18348.1, 31071.1, 23273.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [14673.6, 12207.9, 13021.1, 10238.6, 13451.5, 13453.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [17732.3, 15097.1, 15259.6, 16394.6, 10029.1, 10659.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [16897.1, 13038.8, 15023.8, 14164.7, 7750.0, 9261.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [71479.3, 68708.5, 64235.0, 74282.3, 43773.9, 46093.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.2, 2.4, 1.8, 1.9, 1.3, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [18561.6, 12725.0, 14855.1, 17039.3, 7377.7, 7528.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [5599.3, 5261.8, 5232.4, 5032.5, 3577.1, 3634.9]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [5689.1, 5080.1, 4394.3, 3609.1, 5867.0, 4192.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [5193.7, 4689.2, 4341.1, 3796.9, 4646.5, 4812.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [26376.9, 24044.1, 20707.4, 16214.0, 24178.2, 19091.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 0.8, 1.2, 1.1, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [6834.0, 6284.3, 4505.0, 3461.8, 6410.6, 4320.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1516.4, 1367.4, 1346.2, 1065.7, 1469.7, 1322.9]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 6
    line [12197.4, 14827.2, 11431.8, 11755.4, 10694.2, 9409.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [8488.5, 5878.7, 7025.5, 8978.6, 7100.4, 7491.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [19992.7, 17445.9, 18918.7, 20856.9, 16661.2, 16224.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [33878.1, 35074.4, 30162.2, 36223.4, 31923.4, 30405.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.9, 1.9, 1.0, 1.2, 1.0, 1.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [217.2, 231.3, 192.3, 232.7, 187.9, 203.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2387.5, 2847.7, 2186.6, 2630.9, 2126.2, 2564.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [3280.9, 4437.2, 4088.1, 2196.9, 3941.0, 2700.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [7897.4, 8389.0, 8199.7, 4577.1, 7277.8, 5385.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [15822.8, 17748.2, 17092.5, 12308.3, 15882.3, 14572.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.4, 1.0, 0.7, 1.2, 1.7, 1.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [189.5, 217.6, 195.6, 129.9, 247.9, 152.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1237.9, 1247.6, 1095.5, 832.6, 1525.5, 994.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [1527.7, 1183.3, 1470.7, 1150.7, 1461.5, 698.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [2017.3, 1670.7, 2283.9, 2199.8, 1775.2, 891.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [5005.1, 3727.9, 4751.2, 4012.8, 4772.8, 2439.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.6, 0.5, 0.7, 0.6, 0.6, 0.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [192.2, 151.9, 195.4, 169.3, 193.7, 101.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [405.5, 357.7, 409.6, 379.3, 410.0, 212.0]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 6
    line [1388.4, 1121.1, 1165.5, 1246.5, 744.6, 738.8]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 6
    line [2947.2, 2067.9, 2230.9, 2757.4, 2776.5, 1481.1]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 6
    line [4310.0, 2715.8, 3384.8, 4196.1, 3253.8, 3135.6]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 6
    line [2195.4, 2629.4, 2645.7, 1597.5, 2154.0, 1854.7]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 6
    line [62427.3, 55411.9, 59007.2, 55268.0, 37452.3, 32142.3]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 6
    line [3260.2, 2310.3, 2308.4, 2998.5, 3130.1, 1485.3]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 6
    line [3123.4, 2426.1, 3070.7, 3075.5, 1510.8, 1573.2]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 6
    line [3153.5, 2368.2, 3156.9, 2493.3, 3173.9, 1400.1]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 6
    line [23507.6, 25502.7, 24268.1, 23925.0, 13826.7, 14572.5]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 6
    line [8589.5, 10063.8, 8321.7, 5755.2, 9096.4, 7092.4]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 6
    line [210.1, 255.9, 233.8, 154.5, 199.1, 177.5]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 6
    line [12737.8, 7972.3, 14040.4, 8399.4, 13018.7, 5247.9]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 6
    line [1114.2, 1418.0, 1237.9, 833.8, 1092.2, 1052.3]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 6
    line [1383.2, 1315.4, 1053.7, 814.1, 1357.6, 1058.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [30587.6, 27153.8, 21618.8, 17819.1, 28569.3, 24469.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [10856.9, 10168.8, 11266.7, 7203.0, 9615.5, 9452.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [220548.6, 195202.9, 178735.2, 150158.9, 213045.7, 183380.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.5, 2.3, 1.5, 1.8, 2.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [95344.4, 86399.7, 78517.3, 57748.3, 88680.4, 76654.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1440.2, 1108.3, 1017.0, 945.1, 1329.3, 1011.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [28331.7, 29194.4, 23898.9, 15283.2, 21304.2, 27141.7]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [5033.3, 5556.1, 7082.4, 4225.2, 5750.3, 4326.7]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [164944.4, 199293.7, 189399.8, 118589.2, 158304.3, 150997.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.3, 2.2, 1.5, 1.3, 2.2, 1.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [78144.2, 91648.4, 90392.9, 57216.1, 74792.3, 67475.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1131.9, 1340.4, 1154.4, 679.0, 1138.3, 947.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [23453.3, 21799.1, 18220.6, 12056.4, 18087.1, 17677.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [3916.3, 3552.1, 3471.8, 3619.8, 5195.7, 4532.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [157341.3, 144619.5, 120989.0, 101507.4, 150427.7, 121616.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.6, 1.1, 1.6, 1.3, 1.5, 1.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [68137.6, 66827.8, 52448.9, 42684.5, 69240.1, 53603.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1127.7, 851.7, 786.2, 667.7, 1018.8, 850.2]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 6
    line [9311.5, 7812.6, 5289.2, 4995.3, 8422.7, 5446.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [150273.0, 112911.0, 121416.5, 93176.6, 92457.5, 109726.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4.7, 4.1, 5.3, 4.0, 5.0, 4.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [372778.1, 373769.6, 336406.2, 234608.4, 336859.0, 355456.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.2, 2.0, 2.6, 2.3, 2.3, 2.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [195514.6, 187714.9, 176753.5, 161930.8, 213758.4, 208260.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2.7, 2.2, 2.6, 2.0, 2.3, 2.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [47787.7, 38098.6, 35356.9, 27495.4, 40907.3, 39896.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4.7, 3.8, 4.3, 3.0, 4.1, 4.8]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [137328.3, 128306.1, 108640.8, 93306.7, 132590.1, 125910.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.9, 2.1, 1.5, 1.7, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [73648.7, 75887.3, 69815.8, 56668.8, 76011.0, 71612.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2.2, 1.9, 2.3, 1.5, 1.8, 2.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [11026.1, 16918.2, 15521.5, 9797.7, 9508.7, 9134.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [3.4, 4.1, 3.8, 2.1, 4.3, 2.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [38312.0, 43711.1, 41478.9, 27276.0, 35788.9, 36953.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.6, 2.3, 1.4, 1.0, 1.9, 1.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [22879.8, 21158.9, 20669.5, 11234.5, 19247.9, 17048.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1.6, 2.2, 1.3, 1.1, 1.7, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [144191.5, 140514.2, 134485.0, 130261.5, 89013.0, 82147.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [11248.1, 10707.8, 10302.5, 10359.6, 6592.8, 7093.9]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [260366.7, 236326.5, 235406.5, 250096.9, 168151.4, 169761.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.2, 2.7, 2.7, 1.9, 1.6, 1.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [59382.1, 47163.0, 56325.0, 59974.6, 36771.8, 36674.9]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [4749.9, 5546.4, 3865.7, 3720.6, 3017.4, 2854.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [34412.2, 36085.4, 37382.1, 20706.1, 32140.0, 26623.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4669.2, 3198.3, 3252.0, 1930.5, 2902.6, 2928.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [68108.7, 71660.9, 75806.4, 42217.4, 62298.3, 61281.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.9, 1.4, 1.1, 2.0, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [18186.3, 18219.7, 19870.3, 12513.3, 15413.1, 15726.8]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [905.4, 849.6, 808.8, 547.8, 794.9, 654.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [13158.0, 8429.4, 10848.0, 11569.4, 11911.3, 8539.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [1280.2, 858.7, 1042.4, 1156.7, 1141.5, 851.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [30461.1, 22198.7, 24478.9, 31175.6, 31943.1, 17261.9]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 1.0, 1.5, 0.8, 1.0, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [9951.3, 7008.1, 7229.8, 9958.0, 9552.2, 5399.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [295.6, 232.2, 265.3, 275.9, 291.4, 196.9]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 6
    line [648.8, 451.0, 532.3, 625.2, 352.1, 353.6]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 6
    line [5245.3, 3804.5, 4306.4, 3519.8, 5135.7, 4590.1]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 6
    line [2780.0, 2903.7, 1969.5, 1580.4, 2830.6, 1939.5]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 6
    line [1566.5, 1082.5, 1636.5, 1120.3, 1667.0, 739.3]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 6
    line [38.4, 45.2, 34.0, 42.4, 32.4, 36.3]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 6
    line [260.3, 256.5, 213.5, 172.8, 258.1, 219.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [755372.8, 643335.3, 840593.0, 677052.9, 785834.6, 447036.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [450019.9, 386255.9, 516199.7, 409422.1, 470173.7, 268513.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [1211615.7, 1025435.3, 1382544.8, 1109463.6, 1309554.5, 724338.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 2.4, 2.5, 2.5, 2.2, 2.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [13279.0, 8339.0, 11562.3, 8141.6, 13210.6, 6162.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [544.4, 463.4, 584.8, 444.6, 569.7, 331.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [121470.1, 79686.1, 103625.3, 127661.2, 100448.7, 106251.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [74703.0, 46699.4, 60701.8, 74330.6, 58665.5, 63669.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [217228.4, 134954.8, 180781.0, 223302.7, 178084.1, 192467.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.5, 2.4, 2.2, 1.8, 2.0, 2.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [13239.5, 6151.5, 9835.8, 11064.6, 7944.4, 9176.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [343.3, 199.6, 274.7, 328.3, 270.9, 279.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [21378.5, 26026.2, 24174.5, 15497.0, 21738.3, 18653.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [10758.2, 12413.2, 12867.8, 7685.3, 9918.1, 9292.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [50886.2, 58244.0, 54192.1, 36278.0, 46768.7, 43658.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.8, 2.2, 1.0, 1.2, 2.3, 1.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [10427.3, 9883.8, 9577.1, 5530.9, 7339.8, 8018.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [178.1, 212.9, 196.0, 127.1, 182.7, 156.4]
```
