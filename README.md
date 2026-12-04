# Compose performance

Latest: `2a6887419ee84d786cccf977b01c1352c8bfb559` on 2026-12-04T113823Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 7.15 ms | 7.36 ms | +25.8% |
| animate-many/memory/mounted | 2230 KiB | 2230 KiB | -0.7% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animate-many/plain | 1.67 ms | 1.71 ms | +29.1% |
| animated-navigation.extreme/compose/burst | 6.49 ms | 6.75 ms | -22.1% |
| animated-navigation.extreme/compose/cold | 9.73 ms | 12.38 ms | -2.4% |
| animated-navigation.extreme/compose/counts | 70.66 ms | 70.66 ms | -20.4% |
| animated-navigation.extreme/compose/settle | 1.1 µs | 1.4 µs | -7.0% |
| animated-navigation.extreme/compose/steady | 27.32 ms | 27.72 ms | -22.4% |
| animated-navigation.extreme/compose/teardown | 2.15 ms | 3.64 ms | -12.7% |
| animated-navigation.extreme/memory/mounted | 7109 KiB | 7109 KiB | +0.1% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.extreme/plain/burst | 1.09 ms | 1.21 ms | -22.3% |
| animated-navigation.extreme/plain/cold | 4.08 ms | 7.26 ms | -5.6% |
| animated-navigation.extreme/plain/settle | 0.6 µs | 1.4 µs | -13.9% |
| animated-navigation.extreme/plain/steady | 14.04 ms | 14.23 ms | -22.0% |
| animated-navigation.extreme/plain/teardown | 3.00 ms | 3.92 ms | -17.4% |
| animated-navigation.large/compose/burst | 2.31 ms | 2.46 ms | -40.7% |
| animated-navigation.large/compose/cold | 3.45 ms | 5.49 ms | -26.5% |
| animated-navigation.large/compose/counts | 36.43 ms | 36.43 ms | -43.2% |
| animated-navigation.large/compose/settle | 0.7 µs | 0.8 µs | -25.8% |
| animated-navigation.large/compose/steady | 14.26 ms | 14.78 ms | -48.6% |
| animated-navigation.large/compose/teardown | 817.3 µs | 1.36 ms | -33.8% |
| animated-navigation.large/memory/mounted | 3554 KiB | 3554 KiB | +0.0% |
| animated-navigation.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| animated-navigation.large/plain/burst | 385.3 µs | 412.4 µs | -43.9% |
| animated-navigation.large/plain/cold | 1.54 ms | 2.54 ms | -31.3% |
| animated-navigation.large/plain/settle | 0.4 µs | 0.5 µs | -26.3% |
| animated-navigation.large/plain/steady | 5.19 ms | 5.30 ms | -41.9% |
| animated-navigation.large/plain/teardown | 858.8 µs | 1.00 ms | -27.3% |
| animated-navigation.medium/compose/burst | 1.35 ms | 1.46 ms | -3.1% |
| animated-navigation.medium/compose/cold | 1.49 ms | 2.95 ms | -26.0% |
| animated-navigation.medium/compose/counts | 23.92 ms | 23.92 ms | -9.5% |
| animated-navigation.medium/compose/settle | 0.6 µs | 1.0 µs | +3.5% |
| animated-navigation.medium/compose/steady | 10.73 ms | 11.15 ms | -7.3% |
| animated-navigation.medium/compose/teardown | 364.1 µs | 461.4 µs | +10.3% |
| animated-navigation.medium/memory/mounted | 1175 KiB | 1175 KiB | +0.0% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.medium/plain/burst | 214.2 µs | 268.4 µs | -0.7% |
| animated-navigation.medium/plain/cold | 564.7 µs | 1.47 ms | +4.7% |
| animated-navigation.medium/plain/settle | 0.5 µs | 0.8 µs | +19.0% |
| animated-navigation.medium/plain/steady | 2.57 ms | 2.62 ms | -2.0% |
| animated-navigation.medium/plain/teardown | 206.2 µs | 321.7 µs | +8.2% |
| branch-swap/compose | 3.39 ms | 4.93 ms | -13.9% |
| branch-swap/memory/mounted | 24 KiB | 24 KiB | +0.0% |
| branch-swap/memory/teardown | 8 KiB | 8 KiB | — |
| branch-swap/plain | 2.50 ms | 3.24 ms | -17.3% |
| cold-mount-100/compose | 634.0 µs | 908.9 µs | +32.7% |
| cold-mount-100/memory/mounted | 2404 KiB | 2404 KiB | +0.7% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 680.0 µs | 876.5 µs | -5.1% |
| cold-mount-1000/compose | 8.02 ms | 9.53 ms | +67.5% |
| cold-mount-1000/memory/mounted | 23552 KiB | 23552 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 8 KiB | 8 KiB | — |
| cold-mount-1000/plain | 5.66 ms | 8.65 ms | +45.4% |
| cold-mount-10000/compose | 102.72 ms | 122.01 ms | +67.9% |
| cold-mount-10000/memory/mounted | 237233 KiB | 237233 KiB | -0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-10000/plain | 78.13 ms | 97.10 ms | +132.3% |
| data-grid.extreme/compose/burst | 850.75 ms | 862.85 ms | +4.0% |
| data-grid.extreme/compose/cold | 508.05 ms | 529.53 ms | +6.0% |
| data-grid.extreme/compose/counts | 1290.87 ms | 1290.87 ms | +3.2% |
| data-grid.extreme/compose/settle | 2.7 µs | 2.9 µs | +9.4% |
| data-grid.extreme/compose/steady | 14.44 ms | 21.51 ms | -0.0% |
| data-grid.extreme/compose/teardown | 1.30 ms | 1.79 ms | +6.7% |
| data-grid.extreme/memory/mounted | 30541 KiB | 30541 KiB | -0.0% |
| data-grid.extreme/memory/teardown | 9 KiB | 9 KiB | -43.8% |
| data-grid.extreme/plain/burst | 771.92 ms | 784.75 ms | +8.5% |
| data-grid.extreme/plain/cold | 488.38 ms | 504.93 ms | +11.1% |
| data-grid.extreme/plain/settle | 2.3 µs | 3.0 µs | +0.4% |
| data-grid.extreme/plain/steady | 19.18 ms | 27.62 ms | +2.8% |
| data-grid.extreme/plain/teardown | 478.0 µs | 1.13 ms | +6.0% |
| data-grid.large/compose/burst | 92.75 ms | 96.74 ms | -29.3% |
| data-grid.large/compose/cold | 50.98 ms | 54.43 ms | -32.3% |
| data-grid.large/compose/counts | 154.57 ms | 154.57 ms | -33.9% |
| data-grid.large/compose/settle | 1.4 µs | 2.4 µs | -32.0% |
| data-grid.large/compose/steady | 7.19 ms | 8.50 ms | -41.6% |
| data-grid.large/compose/teardown | 426.5 µs | 783.9 µs | -18.7% |
| data-grid.large/memory/mounted | 7136 KiB | 7136 KiB | -0.1% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.large/plain/burst | 77.30 ms | 82.56 ms | -33.4% |
| data-grid.large/plain/cold | 46.77 ms | 49.94 ms | -33.3% |
| data-grid.large/plain/settle | 1.6 µs | 2.3 µs | -24.8% |
| data-grid.large/plain/steady | 6.80 ms | 10.33 ms | -32.4% |
| data-grid.large/plain/teardown | 159.7 µs | 277.2 µs | -28.8% |
| data-grid.medium/compose/burst | 49.83 ms | 55.70 ms | -17.5% |
| data-grid.medium/compose/cold | 27.03 ms | 29.10 ms | -22.3% |
| data-grid.medium/compose/counts | 95.52 ms | 95.52 ms | -20.6% |
| data-grid.medium/compose/settle | 1.8 µs | 2.5 µs | +4.5% |
| data-grid.medium/compose/steady | 9.33 ms | 13.06 ms | -19.3% |
| data-grid.medium/compose/teardown | 260.6 µs | 310.7 µs | -13.1% |
| data-grid.medium/memory/mounted | 3727 KiB | 3727 KiB | -0.2% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.medium/plain/burst | 41.55 ms | 43.94 ms | -21.6% |
| data-grid.medium/plain/cold | 25.55 ms | 26.82 ms | -21.9% |
| data-grid.medium/plain/settle | 1.9 µs | 2.4 µs | -1.6% |
| data-grid.medium/plain/steady | 7.08 ms | 8.77 ms | +6.3% |
| data-grid.medium/plain/teardown | 82.8 µs | 243.5 µs | -18.5% |
| dense-dashboard.extreme/compose/burst | 14.95 ms | 20.29 ms | +17.0% |
| dense-dashboard.extreme/compose/cold | 498.1 µs | 1.18 ms | +13.5% |
| dense-dashboard.extreme/compose/counts | 22.47 ms | 22.47 ms | +33.3% |
| dense-dashboard.extreme/compose/settle | 1.0 µs | 1.4 µs | +5.3% |
| dense-dashboard.extreme/compose/steady | 913.1 µs | 949.6 µs | +25.4% |
| dense-dashboard.extreme/compose/teardown | 552.6 µs | 631.3 µs | +21.1% |
| dense-dashboard.extreme/memory/mounted | 1346 KiB | 1346 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 6.00 ms | 9.46 ms | +8.6% |
| dense-dashboard.extreme/plain/cold | 213.9 µs | 439.7 µs | +27.6% |
| dense-dashboard.extreme/plain/settle | 0.7 µs | 0.9 µs | +16.3% |
| dense-dashboard.extreme/plain/steady | 136.8 µs | 147.7 µs | +21.0% |
| dense-dashboard.extreme/plain/teardown | 210.6 µs | 256.4 µs | +25.7% |
| dense-dashboard.large/compose/burst | 4.15 ms | 6.61 ms | -44.8% |
| dense-dashboard.large/compose/cold | 214.0 µs | 389.9 µs | -39.7% |
| dense-dashboard.large/compose/counts | 9.18 ms | 9.18 ms | -49.5% |
| dense-dashboard.large/compose/settle | 1.0 µs | 1.6 µs | +8.6% |
| dense-dashboard.large/compose/steady | 562.5 µs | 596.4 µs | -38.5% |
| dense-dashboard.large/compose/teardown | 176.8 µs | 293.1 µs | -32.4% |
| dense-dashboard.large/memory/mounted | 715 KiB | 715 KiB | +1.1% |
| dense-dashboard.large/memory/teardown | 8 KiB | 8 KiB | — |
| dense-dashboard.large/plain/burst | 1.69 ms | 2.95 ms | -42.3% |
| dense-dashboard.large/plain/cold | 85.8 µs | 191.7 µs | -36.8% |
| dense-dashboard.large/plain/settle | 1.0 µs | 1.0 µs | +39.1% |
| dense-dashboard.large/plain/steady | 93.4 µs | 120.6 µs | -31.5% |
| dense-dashboard.large/plain/teardown | 75.7 µs | 135.6 µs | -20.8% |
| dense-dashboard.medium/compose/burst | 2.56 ms | 4.33 ms | -14.0% |
| dense-dashboard.medium/compose/cold | 205.0 µs | 388.4 µs | +3.7% |
| dense-dashboard.medium/compose/counts | 5.24 ms | 5.24 ms | +1.4% |
| dense-dashboard.medium/compose/settle | 0.8 µs | 0.9 µs | +11.9% |
| dense-dashboard.medium/compose/steady | 900.0 µs | 1.06 ms | +0.7% |
| dense-dashboard.medium/compose/teardown | 114.1 µs | 150.1 µs | -2.7% |
| dense-dashboard.medium/memory/mounted | 346 KiB | 346 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 1 KiB | 1 KiB | — |
| dense-dashboard.medium/plain/burst | 1.39 ms | 2.34 ms | +0.6% |
| dense-dashboard.medium/plain/cold | 84.9 µs | 200.3 µs | -24.1% |
| dense-dashboard.medium/plain/settle | 0.5 µs | 0.6 µs | +3.8% |
| dense-dashboard.medium/plain/steady | 135.4 µs | 149.0 µs | +1.0% |
| dense-dashboard.medium/plain/teardown | 52.1 µs | 62.0 µs | +20.6% |
| entities-identity-churn-10.extreme/compose/burst | 43.18 ms | 48.68 ms | +45.4% |
| entities-identity-churn-10.extreme/compose/cold | 31.77 ms | 41.34 ms | +90.6% |
| entities-identity-churn-10.extreme/compose/counts | 165.35 ms | 165.35 ms | +34.1% |
| entities-identity-churn-10.extreme/compose/settle | 2.6 µs | 3.9 µs | +77.9% |
| entities-identity-churn-10.extreme/compose/steady | 46.71 ms | 64.30 ms | +18.9% |
| entities-identity-churn-10.extreme/compose/teardown | 1.13 ms | 1.74 ms | +31.9% |
| entities-identity-churn-10.extreme/memory/mounted | 4620 KiB | 4620 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-10.extreme/plain/burst | 16.55 ms | 24.49 ms | +54.0% |
| entities-identity-churn-10.extreme/plain/cold | 7.09 ms | 19.98 ms | +12.8% |
| entities-identity-churn-10.extreme/plain/settle | 1.7 µs | 2.4 µs | +29.9% |
| entities-identity-churn-10.extreme/plain/steady | 25.62 ms | 32.90 ms | +0.2% |
| entities-identity-churn-10.extreme/plain/teardown | 320.4 µs | 430.4 µs | +5.6% |
| entities-identity-churn-10.large/compose/burst | 12.32 ms | 18.00 ms | -13.0% |
| entities-identity-churn-10.large/compose/cold | 8.19 ms | 14.24 ms | -16.2% |
| entities-identity-churn-10.large/compose/counts | 50.34 ms | 50.34 ms | -15.0% |
| entities-identity-churn-10.large/compose/settle | 1.4 µs | 1.9 µs | -4.2% |
| entities-identity-churn-10.large/compose/steady | 14.23 ms | 19.34 ms | -15.4% |
| entities-identity-churn-10.large/compose/teardown | 328.1 µs | 359.1 µs | -19.8% |
| entities-identity-churn-10.large/memory/mounted | 1891 KiB | 1891 KiB | -0.4% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.large/plain/burst | 4.15 ms | 7.80 ms | -13.6% |
| entities-identity-churn-10.large/plain/cold | 2.30 ms | 4.15 ms | -35.9% |
| entities-identity-churn-10.large/plain/settle | 1.1 µs | 2.1 µs | +10.2% |
| entities-identity-churn-10.large/plain/steady | 8.85 ms | 11.14 ms | -18.7% |
| entities-identity-churn-10.large/plain/teardown | 109.6 µs | 127.9 µs | -9.2% |
| entities-identity-churn-10.medium/compose/burst | 8.03 ms | 12.04 ms | +8.6% |
| entities-identity-churn-10.medium/compose/cold | 5.53 ms | 9.41 ms | +3.1% |
| entities-identity-churn-10.medium/compose/counts | 37.32 ms | 37.32 ms | +1.3% |
| entities-identity-churn-10.medium/compose/settle | 0.9 µs | 1.3 µs | -5.2% |
| entities-identity-churn-10.medium/compose/steady | 8.61 ms | 12.04 ms | +4.3% |
| entities-identity-churn-10.medium/compose/teardown | 223.5 µs | 623.5 µs | +10.1% |
| entities-identity-churn-10.medium/memory/mounted | 1016 KiB | 1016 KiB | -1.6% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| entities-identity-churn-10.medium/plain/burst | 2.54 ms | 4.90 ms | -2.0% |
| entities-identity-churn-10.medium/plain/cold | 1.82 ms | 2.88 ms | +42.7% |
| entities-identity-churn-10.medium/plain/settle | 0.7 µs | 1.2 µs | +6.0% |
| entities-identity-churn-10.medium/plain/steady | 5.31 ms | 6.42 ms | +4.5% |
| entities-identity-churn-10.medium/plain/teardown | 56.5 µs | 135.2 µs | +0.1% |
| entities-identity-churn-50.extreme/compose/burst | 34.05 ms | 51.50 ms | -26.3% |
| entities-identity-churn-50.extreme/compose/cold | 22.52 ms | 42.41 ms | -10.9% |
| entities-identity-churn-50.extreme/compose/counts | 305.47 ms | 305.47 ms | -11.2% |
| entities-identity-churn-50.extreme/compose/settle | 2.1 µs | 2.5 µs | -1.4% |
| entities-identity-churn-50.extreme/compose/steady | 141.44 ms | 153.94 ms | -5.1% |
| entities-identity-churn-50.extreme/compose/teardown | 938.4 µs | 1.97 ms | -17.9% |
| entities-identity-churn-50.extreme/memory/mounted | 4610 KiB | 4610 KiB | +0.0% |
| entities-identity-churn-50.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 14.81 ms | 29.08 ms | -15.7% |
| entities-identity-churn-50.extreme/plain/cold | 6.21 ms | 20.14 ms | -51.7% |
| entities-identity-churn-50.extreme/plain/settle | 2.1 µs | 2.7 µs | +21.6% |
| entities-identity-churn-50.extreme/plain/steady | 52.41 ms | 66.25 ms | -21.8% |
| entities-identity-churn-50.extreme/plain/teardown | 343.5 µs | 771.5 µs | -15.8% |
| entities-identity-churn-50.large/compose/burst | 14.10 ms | 24.87 ms | +47.5% |
| entities-identity-churn-50.large/compose/cold | 10.89 ms | 20.81 ms | +81.7% |
| entities-identity-churn-50.large/compose/counts | 95.28 ms | 95.28 ms | +34.6% |
| entities-identity-churn-50.large/compose/settle | 2.3 µs | 3.3 µs | +92.1% |
| entities-identity-churn-50.large/compose/steady | 50.62 ms | 63.62 ms | +42.2% |
| entities-identity-churn-50.large/compose/teardown | 417.1 µs | 509.8 µs | +38.2% |
| entities-identity-churn-50.large/memory/mounted | 1999 KiB | 1999 KiB | +0.0% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.large/plain/burst | 4.68 ms | 13.27 ms | +32.0% |
| entities-identity-churn-50.large/plain/cold | 3.38 ms | 6.28 ms | +80.6% |
| entities-identity-churn-50.large/plain/settle | 1.5 µs | 1.9 µs | +37.8% |
| entities-identity-churn-50.large/plain/steady | 20.09 ms | 29.29 ms | +32.1% |
| entities-identity-churn-50.large/plain/teardown | 103.9 µs | 184.1 µs | +18.4% |
| entities-identity-churn-50.medium/compose/burst | 6.14 ms | 8.32 ms | -25.5% |
| entities-identity-churn-50.medium/compose/cold | 2.96 ms | 6.27 ms | -43.2% |
| entities-identity-churn-50.medium/compose/counts | 42.59 ms | 42.59 ms | -24.9% |
| entities-identity-churn-50.medium/compose/settle | 1.2 µs | 1.3 µs | -9.5% |
| entities-identity-churn-50.medium/compose/steady | 16.85 ms | 20.67 ms | -33.8% |
| entities-identity-churn-50.medium/compose/teardown | 178.5 µs | 294.4 µs | -28.7% |
| entities-identity-churn-50.medium/memory/mounted | 1114 KiB | 1114 KiB | +0.0% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 1.88 ms | 3.41 ms | -34.6% |
| entities-identity-churn-50.medium/plain/cold | 838.6 µs | 3.18 ms | -40.7% |
| entities-identity-churn-50.medium/plain/settle | 1.1 µs | 1.2 µs | +31.1% |
| entities-identity-churn-50.medium/plain/steady | 6.91 ms | 9.85 ms | -40.8% |
| entities-identity-churn-50.medium/plain/teardown | 53.1 µs | 87.9 µs | -22.6% |
| entities-identity-churn.extreme/compose/burst | 41.67 ms | 53.44 ms | -27.3% |
| entities-identity-churn.extreme/compose/cold | 17.71 ms | 33.53 ms | -32.8% |
| entities-identity-churn.extreme/compose/counts | 188.70 ms | 188.70 ms | -23.6% |
| entities-identity-churn.extreme/compose/settle | 2.2 µs | 2.5 µs | -7.6% |
| entities-identity-churn.extreme/compose/steady | 80.92 ms | 87.87 ms | -16.3% |
| entities-identity-churn.extreme/compose/teardown | 1.12 ms | 2.13 ms | -15.2% |
| entities-identity-churn.extreme/memory/mounted | 4986 KiB | 4986 KiB | +0.2% |
| entities-identity-churn.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entities-identity-churn.extreme/plain/burst | 16.53 ms | 20.91 ms | -8.9% |
| entities-identity-churn.extreme/plain/cold | 5.09 ms | 14.35 ms | -47.0% |
| entities-identity-churn.extreme/plain/settle | 1.8 µs | 2.2 µs | -23.3% |
| entities-identity-churn.extreme/plain/steady | 41.39 ms | 49.31 ms | -10.6% |
| entities-identity-churn.extreme/plain/teardown | 454.7 µs | 948.3 µs | -2.5% |
| entities-identity-churn.large/compose/burst | 14.29 ms | 21.11 ms | -2.3% |
| entities-identity-churn.large/compose/cold | 12.40 ms | 18.95 ms | +13.5% |
| entities-identity-churn.large/compose/counts | 92.46 ms | 92.46 ms | +12.8% |
| entities-identity-churn.large/compose/settle | 1.4 µs | 5.7 µs | +11.5% |
| entities-identity-churn.large/compose/steady | 29.03 ms | 38.88 ms | -2.6% |
| entities-identity-churn.large/compose/teardown | 398.2 µs | 472.9 µs | +8.7% |
| entities-identity-churn.large/memory/mounted | 1878 KiB | 1878 KiB | +0.0% |
| entities-identity-churn.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.large/plain/burst | 4.52 ms | 9.60 ms | -4.6% |
| entities-identity-churn.large/plain/cold | 2.64 ms | 4.53 ms | -33.3% |
| entities-identity-churn.large/plain/settle | 1.0 µs | 1.5 µs | +5.5% |
| entities-identity-churn.large/plain/steady | 14.39 ms | 21.48 ms | +0.2% |
| entities-identity-churn.large/plain/teardown | 113.0 µs | 141.6 µs | -5.6% |
| entities-identity-churn.medium/compose/burst | 5.98 ms | 8.36 ms | -14.7% |
| entities-identity-churn.medium/compose/cold | 4.14 ms | 8.95 ms | -10.4% |
| entities-identity-churn.medium/compose/counts | 31.48 ms | 31.48 ms | -21.3% |
| entities-identity-churn.medium/compose/settle | 1.2 µs | 1.5 µs | -1.7% |
| entities-identity-churn.medium/compose/steady | 11.66 ms | 16.94 ms | -16.7% |
| entities-identity-churn.medium/compose/teardown | 181.0 µs | 206.9 µs | -24.3% |
| entities-identity-churn.medium/memory/mounted | 1078 KiB | 1078 KiB | +0.0% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.medium/plain/burst | 2.08 ms | 3.54 ms | -24.7% |
| entities-identity-churn.medium/plain/cold | 1.10 ms | 2.32 ms | -11.1% |
| entities-identity-churn.medium/plain/settle | 0.7 µs | 0.8 µs | -22.1% |
| entities-identity-churn.medium/plain/steady | 5.39 ms | 8.51 ms | -19.6% |
| entities-identity-churn.medium/plain/teardown | 49.3 µs | 67.4 µs | -19.0% |
| entities-integrated.extreme/compose/burst | 20.24 ms | 31.66 ms | +11.1% |
| entities-integrated.extreme/compose/cold | 105.46 ms | 142.59 ms | +53.3% |
| entities-integrated.extreme/compose/counts | 326.13 ms | 326.13 ms | +38.3% |
| entities-integrated.extreme/compose/settle | 2.1 µs | 2.4 µs | +2.6% |
| entities-integrated.extreme/compose/steady | 94.10 ms | 116.69 ms | +38.7% |
| entities-integrated.extreme/compose/teardown | 55.28 ms | 59.13 ms | +32.0% |
| entities-integrated.extreme/memory/mounted | 42593 KiB | 42593 KiB | -2.8% |
| entities-integrated.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entities-integrated.extreme/plain/burst | 6.03 ms | 8.36 ms | +2.1% |
| entities-integrated.extreme/plain/cold | 32.62 ms | 46.34 ms | +81.9% |
| entities-integrated.extreme/plain/settle | 1.6 µs | 2.1 µs | +10.2% |
| entities-integrated.extreme/plain/steady | 24.79 ms | 40.31 ms | +13.3% |
| entities-integrated.extreme/plain/teardown | 24.19 ms | 30.18 ms | +21.0% |
| entities-integrated.large/compose/burst | 8.65 ms | 13.80 ms | -15.6% |
| entities-integrated.large/compose/cold | 28.77 ms | 46.10 ms | -36.9% |
| entities-integrated.large/compose/counts | 126.89 ms | 126.89 ms | -28.6% |
| entities-integrated.large/compose/settle | 1.7 µs | 2.1 µs | -19.3% |
| entities-integrated.large/compose/steady | 38.11 ms | 47.75 ms | -32.3% |
| entities-integrated.large/compose/teardown | 11.75 ms | 17.19 ms | -34.8% |
| entities-integrated.large/memory/mounted | 18085 KiB | 18085 KiB | +0.0% |
| entities-integrated.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.large/plain/burst | 2.18 ms | 2.96 ms | -33.0% |
| entities-integrated.large/plain/cold | 10.39 ms | 15.42 ms | +3.4% |
| entities-integrated.large/plain/settle | 1.3 µs | 2.6 µs | -7.0% |
| entities-integrated.large/plain/steady | 10.67 ms | 14.62 ms | -24.6% |
| entities-integrated.large/plain/teardown | 5.06 ms | 6.12 ms | -21.1% |
| entities-integrated.medium/compose/burst | 6.80 ms | 13.15 ms | -0.5% |
| entities-integrated.medium/compose/cold | 18.05 ms | 25.71 ms | -6.2% |
| entities-integrated.medium/compose/counts | 93.81 ms | 93.81 ms | +11.3% |
| entities-integrated.medium/compose/settle | 1.5 µs | 2.0 µs | +14.1% |
| entities-integrated.medium/compose/steady | 37.51 ms | 42.47 ms | +9.4% |
| entities-integrated.medium/compose/teardown | 6.85 ms | 9.59 ms | +20.2% |
| entities-integrated.medium/memory/mounted | 9835 KiB | 9835 KiB | -0.1% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.medium/plain/burst | 2.31 ms | 3.19 ms | +8.9% |
| entities-integrated.medium/plain/cold | 5.76 ms | 16.33 ms | +9.5% |
| entities-integrated.medium/plain/settle | 1.1 µs | 1.6 µs | +37.4% |
| entities-integrated.medium/plain/steady | 10.31 ms | 16.40 ms | -6.5% |
| entities-integrated.medium/plain/teardown | 2.57 ms | 3.22 ms | +35.8% |
| entities-relevance-saturated.extreme/compose/burst | 73.43 ms | 91.45 ms | +8.7% |
| entities-relevance-saturated.extreme/compose/cold | 23.39 ms | 35.40 ms | -10.6% |
| entities-relevance-saturated.extreme/compose/counts | 192.78 ms | 192.78 ms | -9.4% |
| entities-relevance-saturated.extreme/compose/settle | 2.2 µs | 3.7 µs | -7.5% |
| entities-relevance-saturated.extreme/compose/steady | 41.88 ms | 80.79 ms | -15.6% |
| entities-relevance-saturated.extreme/compose/teardown | 11.98 ms | 12.56 ms | -14.1% |
| entities-relevance-saturated.extreme/memory/mounted | 13175 KiB | 13175 KiB | +0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 15.55 ms | 25.58 ms | -8.3% |
| entities-relevance-saturated.extreme/plain/cold | 7.70 ms | 17.72 ms | -16.1% |
| entities-relevance-saturated.extreme/plain/settle | 2.2 µs | 3.0 µs | +6.7% |
| entities-relevance-saturated.extreme/plain/steady | 75.48 ms | 98.81 ms | -24.3% |
| entities-relevance-saturated.extreme/plain/teardown | 3.55 ms | 4.05 ms | -4.7% |
| entities-relevance-saturated.large/compose/burst | 22.28 ms | 32.96 ms | -18.1% |
| entities-relevance-saturated.large/compose/cold | 9.87 ms | 18.78 ms | -1.2% |
| entities-relevance-saturated.large/compose/counts | 79.08 ms | 79.08 ms | -13.8% |
| entities-relevance-saturated.large/compose/settle | 1.6 µs | 2.6 µs | -0.6% |
| entities-relevance-saturated.large/compose/steady | 15.55 ms | 26.43 ms | -1.9% |
| entities-relevance-saturated.large/compose/teardown | 3.02 ms | 3.55 ms | -9.3% |
| entities-relevance-saturated.large/memory/mounted | 5289 KiB | 5289 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 9 KiB | 9 KiB | — |
| entities-relevance-saturated.large/plain/burst | 5.28 ms | 11.60 ms | -13.0% |
| entities-relevance-saturated.large/plain/cold | 3.13 ms | 10.64 ms | -9.2% |
| entities-relevance-saturated.large/plain/settle | 1.4 µs | 2.0 µs | -8.8% |
| entities-relevance-saturated.large/plain/steady | 27.87 ms | 31.99 ms | -22.6% |
| entities-relevance-saturated.large/plain/teardown | 1.14 ms | 1.42 ms | +10.3% |
| entities-relevance-saturated.medium/compose/burst | 12.24 ms | 20.52 ms | +58.4% |
| entities-relevance-saturated.medium/compose/cold | 5.19 ms | 10.71 ms | +63.4% |
| entities-relevance-saturated.medium/compose/counts | 37.20 ms | 37.20 ms | +63.2% |
| entities-relevance-saturated.medium/compose/settle | 2.1 µs | 10.1 µs | +85.7% |
| entities-relevance-saturated.medium/compose/steady | 6.83 ms | 9.88 ms | +11.7% |
| entities-relevance-saturated.medium/compose/teardown | 1.38 ms | 1.57 ms | +67.6% |
| entities-relevance-saturated.medium/memory/mounted | 2635 KiB | 2635 KiB | -0.0% |
| entities-relevance-saturated.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.medium/plain/burst | 2.97 ms | 4.21 ms | +70.4% |
| entities-relevance-saturated.medium/plain/cold | 1.59 ms | 5.16 ms | +12.0% |
| entities-relevance-saturated.medium/plain/settle | 1.7 µs | 2.5 µs | +48.1% |
| entities-relevance-saturated.medium/plain/steady | 13.68 ms | 20.95 ms | +27.2% |
| entities-relevance-saturated.medium/plain/teardown | 651.5 µs | 811.9 µs | +142.4% |
| entities-relevance-sweep.extreme/compose/burst | 128.07 ms | 170.00 ms | +56.6% |
| entities-relevance-sweep.extreme/compose/cold | 30.06 ms | 64.91 ms | +82.3% |
| entities-relevance-sweep.extreme/compose/counts | 339.32 ms | 339.32 ms | +43.9% |
| entities-relevance-sweep.extreme/compose/settle | 2.7 µs | 3.2 µs | +83.7% |
| entities-relevance-sweep.extreme/compose/steady | 107.98 ms | 150.12 ms | +22.7% |
| entities-relevance-sweep.extreme/compose/teardown | 13.68 ms | 15.93 ms | +38.8% |
| entities-relevance-sweep.extreme/memory/mounted | 13203 KiB | 13203 KiB | +0.0% |
| entities-relevance-sweep.extreme/memory/teardown | 16 KiB | 16 KiB | — |
| entities-relevance-sweep.extreme/plain/burst | 31.04 ms | 44.30 ms | +34.4% |
| entities-relevance-sweep.extreme/plain/cold | 8.80 ms | 22.82 ms | +36.6% |
| entities-relevance-sweep.extreme/plain/settle | 2.6 µs | 3.6 µs | +73.7% |
| entities-relevance-sweep.extreme/plain/steady | 25.77 ms | 52.29 ms | +5.2% |
| entities-relevance-sweep.extreme/plain/teardown | 3.85 ms | 4.84 ms | +104.2% |
| entities-relevance-sweep.large/compose/burst | 37.72 ms | 46.63 ms | -13.0% |
| entities-relevance-sweep.large/compose/cold | 10.63 ms | 22.38 ms | -1.6% |
| entities-relevance-sweep.large/compose/counts | 109.54 ms | 109.54 ms | -16.8% |
| entities-relevance-sweep.large/compose/settle | 1.8 µs | 2.3 µs | +2.8% |
| entities-relevance-sweep.large/compose/steady | 34.42 ms | 44.56 ms | -18.5% |
| entities-relevance-sweep.large/compose/teardown | 3.24 ms | 3.55 ms | -5.6% |
| entities-relevance-sweep.large/memory/mounted | 5298 KiB | 5298 KiB | -0.3% |
| entities-relevance-sweep.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-sweep.large/plain/burst | 8.93 ms | 13.43 ms | -22.5% |
| entities-relevance-sweep.large/plain/cold | 3.56 ms | 13.53 ms | -4.4% |
| entities-relevance-sweep.large/plain/settle | 1.5 µs | 1.9 µs | +0.7% |
| entities-relevance-sweep.large/plain/steady | 8.90 ms | 15.77 ms | -23.7% |
| entities-relevance-sweep.large/plain/teardown | 1.06 ms | 1.57 ms | -0.5% |
| entities-relevance-sweep.medium/compose/burst | 20.26 ms | 26.68 ms | +25.8% |
| entities-relevance-sweep.medium/compose/cold | 5.21 ms | 10.40 ms | +45.6% |
| entities-relevance-sweep.medium/compose/counts | 70.90 ms | 70.90 ms | +39.0% |
| entities-relevance-sweep.medium/compose/settle | 1.7 µs | 2.0 µs | +31.2% |
| entities-relevance-sweep.medium/compose/steady | 19.39 ms | 27.27 ms | +37.5% |
| entities-relevance-sweep.medium/compose/teardown | 1.25 ms | 1.84 ms | +24.8% |
| entities-relevance-sweep.medium/memory/mounted | 2653 KiB | 2653 KiB | +0.3% |
| entities-relevance-sweep.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 5.07 ms | 11.68 ms | +16.2% |
| entities-relevance-sweep.medium/plain/cold | 1.81 ms | 6.07 ms | +65.6% |
| entities-relevance-sweep.medium/plain/settle | 1.0 µs | 1.9 µs | -17.6% |
| entities-relevance-sweep.medium/plain/steady | 5.17 ms | 9.93 ms | +43.2% |
| entities-relevance-sweep.medium/plain/teardown | 520.1 µs | 628.8 µs | +73.3% |
| entity-labels-sparse.extreme/compose/burst | 24.14 ms | 27.80 ms | -30.0% |
| entity-labels-sparse.extreme/compose/cold | 16.60 ms | 24.91 ms | -38.4% |
| entity-labels-sparse.extreme/compose/counts | 70.90 ms | 70.90 ms | -35.1% |
| entity-labels-sparse.extreme/compose/settle | 1.5 µs | 2.0 µs | -18.8% |
| entity-labels-sparse.extreme/compose/steady | 2.81 ms | 3.31 ms | -34.3% |
| entity-labels-sparse.extreme/compose/teardown | 10.21 ms | 11.48 ms | -21.6% |
| entity-labels-sparse.extreme/memory/mounted | 12988 KiB | 12988 KiB | +0.1% |
| entity-labels-sparse.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.extreme/plain/burst | 6.91 ms | 12.13 ms | -31.2% |
| entity-labels-sparse.extreme/plain/cold | 6.91 ms | 11.19 ms | -14.2% |
| entity-labels-sparse.extreme/plain/settle | 1.3 µs | 1.7 µs | +35.2% |
| entity-labels-sparse.extreme/plain/steady | 875.2 µs | 1.20 ms | -3.6% |
| entity-labels-sparse.extreme/plain/teardown | 5.54 ms | 6.47 ms | -5.2% |
| entity-labels-sparse.large/compose/burst | 10.60 ms | 13.58 ms | -19.1% |
| entity-labels-sparse.large/compose/cold | 7.72 ms | 11.52 ms | -43.9% |
| entity-labels-sparse.large/compose/counts | 29.17 ms | 29.17 ms | -34.9% |
| entity-labels-sparse.large/compose/settle | 1.3 µs | 1.5 µs | -5.3% |
| entity-labels-sparse.large/compose/steady | 1.50 ms | 1.57 ms | -20.0% |
| entity-labels-sparse.large/compose/teardown | 3.53 ms | 4.04 ms | -21.1% |
| entity-labels-sparse.large/memory/mounted | 6744 KiB | 6744 KiB | +0.0% |
| entity-labels-sparse.large/memory/teardown | 1 KiB | 1 KiB | — |
| entity-labels-sparse.large/plain/burst | 3.02 ms | 5.26 ms | -38.6% |
| entity-labels-sparse.large/plain/cold | 2.21 ms | 4.79 ms | -44.3% |
| entity-labels-sparse.large/plain/settle | 1.1 µs | 1.4 µs | +25.0% |
| entity-labels-sparse.large/plain/steady | 340.2 µs | 397.7 µs | -25.2% |
| entity-labels-sparse.large/plain/teardown | 1.65 ms | 2.20 ms | -13.0% |
| entity-labels-sparse.medium/compose/burst | 5.08 ms | 7.21 ms | +16.2% |
| entity-labels-sparse.medium/compose/cold | 4.10 ms | 7.23 ms | +6.3% |
| entity-labels-sparse.medium/compose/counts | 18.67 ms | 18.67 ms | +24.1% |
| entity-labels-sparse.medium/compose/settle | 0.9 µs | 1.4 µs | +16.3% |
| entity-labels-sparse.medium/compose/steady | 872.4 µs | 984.3 µs | +19.2% |
| entity-labels-sparse.medium/compose/teardown | 1.43 ms | 1.98 ms | +18.6% |
| entity-labels-sparse.medium/memory/mounted | 2986 KiB | 2986 KiB | +0.3% |
| entity-labels-sparse.medium/memory/teardown | 8 KiB | 8 KiB | — |
| entity-labels-sparse.medium/plain/burst | 1.42 ms | 1.92 ms | -20.0% |
| entity-labels-sparse.medium/plain/cold | 2.11 ms | 2.84 ms | +50.0% |
| entity-labels-sparse.medium/plain/settle | 0.6 µs | 0.7 µs | +8.5% |
| entity-labels-sparse.medium/plain/steady | 212.6 µs | 261.8 µs | +24.1% |
| entity-labels-sparse.medium/plain/teardown | 481.9 µs | 610.3 µs | -1.0% |
| entity-labels.extreme/compose/burst | 34.56 ms | 41.41 ms | +41.9% |
| entity-labels.extreme/compose/cold | 22.80 ms | 31.59 ms | +42.5% |
| entity-labels.extreme/compose/counts | 141.70 ms | 141.70 ms | +48.3% |
| entity-labels.extreme/compose/settle | 1.9 µs | 2.2 µs | +19.2% |
| entity-labels.extreme/compose/steady | 31.07 ms | 33.58 ms | +69.3% |
| entity-labels.extreme/compose/teardown | 13.45 ms | 14.89 ms | +31.4% |
| entity-labels.extreme/memory/mounted | 13484 KiB | 13484 KiB | -0.1% |
| entity-labels.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| entity-labels.extreme/plain/burst | 10.07 ms | 12.42 ms | +39.1% |
| entity-labels.extreme/plain/cold | 9.54 ms | 15.12 ms | +99.5% |
| entity-labels.extreme/plain/settle | 1.0 µs | 1.5 µs | -9.0% |
| entity-labels.extreme/plain/steady | 922.4 µs | 1.01 ms | +30.9% |
| entity-labels.extreme/plain/teardown | 5.66 ms | 6.21 ms | +9.4% |
| entity-labels.large/compose/burst | 10.03 ms | 11.93 ms | -38.8% |
| entity-labels.large/compose/cold | 7.75 ms | 10.85 ms | -45.3% |
| entity-labels.large/compose/counts | 43.77 ms | 43.77 ms | -41.1% |
| entity-labels.large/compose/settle | 1.3 µs | 1.4 µs | -35.2% |
| entity-labels.large/compose/steady | 7.38 ms | 9.41 ms | -56.7% |
| entity-labels.large/compose/teardown | 3.58 ms | 3.96 ms | -28.9% |
| entity-labels.large/memory/mounted | 7022 KiB | 7022 KiB | +0.1% |
| entity-labels.large/memory/teardown | 8 KiB | 8 KiB | — |
| entity-labels.large/plain/burst | 2.60 ms | 4.60 ms | -31.9% |
| entity-labels.large/plain/cold | 2.65 ms | 4.23 ms | -48.3% |
| entity-labels.large/plain/settle | 1.1 µs | 1.2 µs | +25.8% |
| entity-labels.large/plain/steady | 349.3 µs | 382.4 µs | -25.4% |
| entity-labels.large/plain/teardown | 1.60 ms | 2.04 ms | -13.3% |
| entity-labels.medium/compose/burst | 5.87 ms | 7.68 ms | +62.6% |
| entity-labels.medium/compose/cold | 4.65 ms | 7.42 ms | +22.4% |
| entity-labels.medium/compose/counts | 24.18 ms | 24.18 ms | +49.1% |
| entity-labels.medium/compose/settle | 1.1 µs | 1.5 µs | +2.1% |
| entity-labels.medium/compose/steady | 6.41 ms | 7.84 ms | +85.2% |
| entity-labels.medium/compose/teardown | 1.47 ms | 1.66 ms | +37.9% |
| entity-labels.medium/memory/mounted | 3107 KiB | 3107 KiB | -0.5% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.41 ms | 2.99 ms | +37.8% |
| entity-labels.medium/plain/cold | 2.22 ms | 3.17 ms | +93.1% |
| entity-labels.medium/plain/settle | 0.6 µs | 0.8 µs | -32.2% |
| entity-labels.medium/plain/steady | 218.9 µs | 243.3 µs | +46.1% |
| entity-labels.medium/plain/teardown | 485.1 µs | 813.8 µs | +15.3% |
| events/compose | 10.69 ms | 14.27 ms | -9.0% |
| events/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 9.08 ms | 10.37 ms | -16.7% |
| inspector.extreme/compose/burst | 7.10 ms | 7.86 ms | -20.9% |
| inspector.extreme/compose/cold | 16.66 ms | 24.83 ms | -20.1% |
| inspector.extreme/compose/counts | 31.92 ms | 31.92 ms | -11.9% |
| inspector.extreme/compose/settle | 1.0 µs | 1.3 µs | -15.1% |
| inspector.extreme/compose/steady | 187.9 µs | 250.0 µs | -19.3% |
| inspector.extreme/compose/teardown | 2.13 ms | 2.43 ms | -19.2% |
| inspector.extreme/memory/mounted | 18489 KiB | 18489 KiB | -0.0% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| inspector.extreme/plain/burst | 1.32 ms | 1.89 ms | -22.4% |
| inspector.extreme/plain/cold | 6.35 ms | 11.49 ms | -16.6% |
| inspector.extreme/plain/settle | 0.7 µs | 1.0 µs | -2.9% |
| inspector.extreme/plain/steady | 64.4 µs | 94.6 µs | -8.9% |
| inspector.extreme/plain/teardown | 5.26 ms | 5.46 ms | -10.7% |
| inspector.large/compose/burst | 3.94 ms | 5.29 ms | +79.4% |
| inspector.large/compose/cold | 7.28 ms | 13.16 ms | +59.0% |
| inspector.large/compose/counts | 15.88 ms | 15.88 ms | +29.0% |
| inspector.large/compose/settle | 1.7 µs | 2.2 µs | +49.1% |
| inspector.large/compose/steady | 247.9 µs | 297.0 µs | +90.8% |
| inspector.large/compose/teardown | 1.53 ms | 1.80 ms | +83.2% |
| inspector.large/memory/mounted | 6582 KiB | 6582 KiB | -0.1% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 630.5 µs | 873.9 µs | +39.0% |
| inspector.large/plain/cold | 3.34 ms | 6.63 ms | +66.1% |
| inspector.large/plain/settle | 0.6 µs | 0.9 µs | +21.5% |
| inspector.large/plain/steady | 73.4 µs | 94.9 µs | +40.1% |
| inspector.large/plain/teardown | 1.63 ms | 2.05 ms | +22.8% |
| inspector.medium/compose/burst | 1.46 ms | 1.68 ms | +27.0% |
| inspector.medium/compose/cold | 1.78 ms | 3.63 ms | -19.3% |
| inspector.medium/compose/counts | 4.77 ms | 4.77 ms | +18.9% |
| inspector.medium/compose/settle | 0.6 µs | 0.7 µs | +0.0% |
| inspector.medium/compose/steady | 193.7 µs | 213.9 µs | +14.4% |
| inspector.medium/compose/teardown | 410.0 µs | 522.4 µs | +8.1% |
| inspector.medium/memory/mounted | 1880 KiB | 1880 KiB | +0.0% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 243.1 µs | 292.9 µs | +28.5% |
| inspector.medium/plain/cold | 1.07 ms | 2.57 ms | +3.6% |
| inspector.medium/plain/settle | 0.5 µs | 0.6 µs | +36.0% |
| inspector.medium/plain/steady | 62.2 µs | 70.9 µs | +20.0% |
| inspector.medium/plain/teardown | 352.0 µs | 445.4 µs | +15.1% |
| keyed-append/compose | 744.6 µs | 890.1 µs | -40.3% |
| keyed-append/memory/mounted | 2438 KiB | 2438 KiB | +0.0% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-append/plain | 1.12 ms | 1.51 ms | -24.8% |
| keyed-insert/compose | 2.78 ms | 3.31 ms | +0.7% |
| keyed-insert/memory/mounted | 2442 KiB | 2442 KiB | +0.0% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-insert/plain | 1.72 ms | 1.93 ms | +0.5% |
| keyed-prepend/compose | 3.25 ms | 3.64 ms | -22.5% |
| keyed-prepend/memory/mounted | 2438 KiB | 2438 KiB | +0.0% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-prepend/plain | 1.44 ms | 1.66 ms | -24.4% |
| keyed-remove/compose | 2.15 ms | 2.37 ms | +34.8% |
| keyed-remove/memory/mounted | 2437 KiB | 2437 KiB | -0.3% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-remove/plain | 1.40 ms | 1.84 ms | +19.7% |
| keyed-replace/compose | 37.45 ms | 43.31 ms | -32.2% |
| keyed-replace/memory/mounted | 2481 KiB | 2481 KiB | +0.0% |
| keyed-replace/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| keyed-replace/plain | 20.73 ms | 26.08 ms | -37.3% |
| keyed-reverse/compose | 3.13 ms | 3.52 ms | +4.4% |
| keyed-reverse/memory/mounted | 2433 KiB | 2433 KiB | -0.3% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 1.42 ms | 1.47 ms | +0.6% |
| keyed-rotate/compose | 1.51 ms | 1.67 ms | -50.9% |
| keyed-rotate/memory/mounted | 2425 KiB | 2425 KiB | -0.7% |
| keyed-rotate/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-rotate/plain | 960.6 µs | 1.02 ms | -36.1% |
| keyed-shuffle/compose | 3.17 ms | 3.38 ms | +27.3% |
| keyed-shuffle/memory/mounted | 2441 KiB | 2441 KiB | +0.3% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.51 ms | 1.63 ms | +32.1% |
| mount-cycles/compose | 13.83 ms | 19.96 ms | -42.2% |
| mount-cycles/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| mount-cycles/plain | 11.47 ms | 13.75 ms | -35.7% |
| mount-dispose/compose | 9.10 ms | 12.81 ms | +58.1% |
| mount-dispose/memory/mounted | 0 KiB | 0 KiB | — |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 7.09 ms | 10.63 ms | +34.4% |
| ordered-window-scroll/compose | 199.1 µs | 251.5 µs | +28.8% |
| ordered-window-scroll/memory/mounted | 1191 KiB | 1191 KiB | -0.7% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/compose | 13.02 ms | 13.67 ms | +55.0% |
| projection-keyed-append-500/memory/mounted | 3410 KiB | 3410 KiB | +0.0% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/plain | 2.25 ms | 3.27 ms | +6.5% |
| projection-observe-100/compose | 1.09 ms | 1.78 ms | +31.0% |
| projection-observe-100/memory/mounted | 66 KiB | 66 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 1.36 ms | 1.43 ms | +66.8% |
| projection-selection-500/memory/mounted | 4334 KiB | 4334 KiB | -0.2% |
| projection-selection-500/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| projection-selection-500/plain | 177.2 µs | 191.5 µs | +45.0% |
| scene-2d.extreme/compose/burst | 28.57 ms | 50.13 ms | +60.3% |
| scene-2d.extreme/compose/cold | 9.62 ms | 18.92 ms | +33.5% |
| scene-2d.extreme/compose/counts | 213.05 ms | 213.05 ms | +41.9% |
| scene-2d.extreme/compose/settle | 1.8 µs | 2.3 µs | +20.6% |
| scene-2d.extreme/compose/steady | 88.68 ms | 105.26 ms | +53.6% |
| scene-2d.extreme/compose/teardown | 1.33 ms | 1.61 ms | +40.6% |
| scene-2d.extreme/memory/mounted | 10298 KiB | 10298 KiB | -0.0% |
| scene-2d.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| scene-2d.extreme/plain/burst | 9.24 ms | 19.44 ms | +68.8% |
| scene-2d.extreme/plain/cold | 1.57 ms | 6.45 ms | +61.9% |
| scene-2d.extreme/plain/settle | 1.9 µs | 2.5 µs | +70.7% |
| scene-2d.extreme/plain/steady | 52.78 ms | 58.31 ms | +57.6% |
| scene-2d.extreme/plain/teardown | 573.6 µs | 1.05 ms | +52.7% |
| scene-2d.large/compose/burst | 21.30 ms | 31.08 ms | +39.4% |
| scene-2d.large/compose/cold | 5.75 ms | 8.15 ms | +36.1% |
| scene-2d.large/compose/counts | 158.30 ms | 158.30 ms | +33.5% |
| scene-2d.large/compose/settle | 2.2 µs | 3.0 µs | +74.0% |
| scene-2d.large/compose/steady | 74.79 ms | 80.95 ms | +30.7% |
| scene-2d.large/compose/teardown | 1.14 ms | 1.42 ms | +67.6% |
| scene-2d.large/memory/mounted | 4338 KiB | 4338 KiB | +0.2% |
| scene-2d.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.large/plain/burst | 8.81 ms | 13.48 ms | +39.0% |
| scene-2d.large/plain/cold | 1.42 ms | 6.07 ms | +56.8% |
| scene-2d.large/plain/settle | 1.9 µs | 2.4 µs | +68.0% |
| scene-2d.large/plain/steady | 41.47 ms | 47.23 ms | +22.4% |
| scene-2d.large/plain/teardown | 520.6 µs | 730.0 µs | +63.8% |
| scene-2d.medium/compose/burst | 18.09 ms | 24.66 ms | +50.0% |
| scene-2d.medium/compose/cold | 5.20 ms | 5.80 ms | +43.5% |
| scene-2d.medium/compose/counts | 150.43 ms | 150.43 ms | +48.2% |
| scene-2d.medium/compose/settle | 1.5 µs | 2.0 µs | +17.7% |
| scene-2d.medium/compose/steady | 69.24 ms | 73.70 ms | +62.2% |
| scene-2d.medium/compose/teardown | 1.02 ms | 1.12 ms | +52.6% |
| scene-2d.medium/memory/mounted | 2415 KiB | 2415 KiB | -0.3% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 6.95 ms | 9.86 ms | +30.3% |
| scene-2d.medium/plain/cold | 1.43 ms | 2.99 ms | +55.8% |
| scene-2d.medium/plain/settle | 1.3 µs | 2.0 µs | +17.1% |
| scene-2d.medium/plain/steady | 38.46 ms | 44.18 ms | +47.3% |
| scene-2d.medium/plain/teardown | 473.5 µs | 685.6 µs | +60.3% |
| scene-3d/compose | 8.42 ms | 11.96 ms | +68.6% |
| scene-3d/memory/mounted | 1382 KiB | 1382 KiB | -0.6% |
| scene-3d/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| scene-3d/plain | 3.96 ms | 4.70 ms | +73.3% |
| session-cycle.extreme/compose/burst | 92.46 ms | 135.21 ms | -0.8% |
| session-cycle.extreme/compose/cold | 5.0 µs | 6.7 µs | +25.3% |
| session-cycle.extreme/compose/counts | 336.86 ms | 336.86 ms | +43.6% |
| session-cycle.extreme/compose/settle | 2.3 µs | 3.0 µs | -3.0% |
| session-cycle.extreme/compose/steady | 213.76 ms | 251.50 ms | +32.0% |
| session-cycle.extreme/compose/teardown | 2.3 µs | 2.7 µs | +15.4% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | -80.0% |
| session-cycle.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| session-cycle.extreme/plain/burst | 103.25 ms | 159.01 ms | -11.4% |
| session-cycle.extreme/plain/cold | 4.5 µs | 6.3 µs | +4.5% |
| session-cycle.extreme/plain/settle | 2.2 µs | 2.7 µs | -15.4% |
| session-cycle.extreme/plain/steady | 220.77 ms | 243.22 ms | +56.2% |
| session-cycle.extreme/plain/teardown | 2.3 µs | 2.7 µs | -6.3% |
| session-cycle.large/compose/burst | 40.91 ms | 64.93 ms | +48.8% |
| session-cycle.large/compose/cold | 4.1 µs | 5.4 µs | +35.4% |
| session-cycle.large/compose/counts | 132.59 ms | 132.59 ms | +42.1% |
| session-cycle.large/compose/settle | 1.7 µs | 2.1 µs | +14.1% |
| session-cycle.large/compose/steady | 76.01 ms | 93.96 ms | +34.1% |
| session-cycle.large/compose/teardown | 1.8 µs | 2.2 µs | +16.0% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 36.77 ms | 68.53 ms | -4.0% |
| session-cycle.large/plain/cold | 4.6 µs | 7.2 µs | +27.6% |
| session-cycle.large/plain/settle | 2.1 µs | 2.8 µs | +23.3% |
| session-cycle.large/plain/steady | 69.74 ms | 90.27 ms | +36.6% |
| session-cycle.large/plain/teardown | 2.0 µs | 2.4 µs | +2.5% |
| session-cycle.medium/compose/burst | 9.51 ms | 20.35 ms | -2.9% |
| session-cycle.medium/compose/cold | 4.3 µs | 6.9 µs | +102.3% |
| session-cycle.medium/compose/counts | 35.79 ms | 35.79 ms | +31.2% |
| session-cycle.medium/compose/settle | 1.9 µs | 4.4 µs | +88.5% |
| session-cycle.medium/compose/steady | 19.25 ms | 28.66 ms | +71.3% |
| session-cycle.medium/compose/teardown | 1.7 µs | 2.1 µs | +55.6% |
| session-cycle.medium/memory/mounted | 1 KiB | 1 KiB | — |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 12.69 ms | 19.65 ms | +160.1% |
| session-cycle.medium/plain/cold | 3.4 µs | 5.0 µs | +96.1% |
| session-cycle.medium/plain/settle | 1.9 µs | 2.2 µs | +90.1% |
| session-cycle.medium/plain/steady | 18.93 ms | 25.63 ms | +76.0% |
| session-cycle.medium/plain/teardown | 1.8 µs | 2.4 µs | +77.7% |
| spatial-scene.extreme/compose/burst | 89.01 ms | 96.13 ms | -31.7% |
| spatial-scene.extreme/compose/cold | 6.59 ms | 10.58 ms | -36.4% |
| spatial-scene.extreme/compose/counts | 168.15 ms | 168.15 ms | -32.8% |
| spatial-scene.extreme/compose/settle | 1.6 µs | 2.1 µs | -16.1% |
| spatial-scene.extreme/compose/steady | 36.77 ms | 42.83 ms | -38.7% |
| spatial-scene.extreme/compose/teardown | 3.02 ms | 3.50 ms | -18.9% |
| spatial-scene.extreme/memory/mounted | 8302 KiB | 8302 KiB | +33.6% |
| spatial-scene.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| spatial-scene.extreme/plain/burst | 39.48 ms | 52.65 ms | -27.1% |
| spatial-scene.extreme/plain/cold | 2.14 ms | 6.53 ms | -36.1% |
| spatial-scene.extreme/plain/settle | 1.4 µs | 2.2 µs | -38.2% |
| spatial-scene.extreme/plain/steady | 54.63 ms | 66.24 ms | -31.9% |
| spatial-scene.extreme/plain/teardown | 1.55 ms | 2.33 ms | +7.5% |
| spatial-scene.large/compose/burst | 32.14 ms | 35.61 ms | +55.2% |
| spatial-scene.large/compose/cold | 2.90 ms | 4.82 ms | +50.4% |
| spatial-scene.large/compose/counts | 62.30 ms | 62.30 ms | +47.6% |
| spatial-scene.large/compose/settle | 2.0 µs | 2.7 µs | +79.1% |
| spatial-scene.large/compose/steady | 15.41 ms | 17.14 ms | +23.2% |
| spatial-scene.large/compose/teardown | 794.9 µs | 1.32 ms | +45.1% |
| spatial-scene.large/memory/mounted | 1905 KiB | 1905 KiB | +0.0% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| spatial-scene.large/plain/burst | 14.06 ms | 19.50 ms | +52.9% |
| spatial-scene.large/plain/cold | 1.03 ms | 2.09 ms | +61.6% |
| spatial-scene.large/plain/settle | 1.5 µs | 2.7 µs | +28.2% |
| spatial-scene.large/plain/steady | 18.89 ms | 19.85 ms | +14.7% |
| spatial-scene.large/plain/teardown | 243.8 µs | 358.0 µs | +11.4% |
| spatial-scene.medium/compose/burst | 11.91 ms | 16.22 ms | +3.0% |
| spatial-scene.medium/compose/cold | 1.14 ms | 2.19 ms | -1.3% |
| spatial-scene.medium/compose/counts | 31.94 ms | 31.94 ms | +2.5% |
| spatial-scene.medium/compose/settle | 1.0 µs | 1.7 µs | +19.5% |
| spatial-scene.medium/compose/steady | 9.55 ms | 10.71 ms | -4.1% |
| spatial-scene.medium/compose/teardown | 291.4 µs | 312.2 µs | +5.6% |
| spatial-scene.medium/memory/mounted | 740 KiB | 740 KiB | -2.1% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 4.87 ms | 7.03 ms | +15.1% |
| spatial-scene.medium/plain/cold | 416.4 µs | 782.0 µs | +6.5% |
| spatial-scene.medium/plain/settle | 0.8 µs | 1.0 µs | +28.5% |
| spatial-scene.medium/plain/steady | 9.10 ms | 9.81 ms | -0.4% |
| spatial-scene.medium/plain/teardown | 110.0 µs | 160.2 µs | -2.1% |
| status-panel/compose | 352.1 µs | 355.8 µs | -43.7% |
| status-panel/memory/mounted | 52 KiB | 52 KiB | +18.2% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 156.0 µs | 212.3 µs | -36.3% |
| unwind/compose | 5.14 ms | 6.93 ms | +45.9% |
| unwind/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| unwind/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| unwind/plain | 3.16 ms | 4.97 ms | +45.5% |
| update-batched/compose | 2.83 ms | 3.04 ms | +79.1% |
| update-batched/memory/mounted | 1991 KiB | 1991 KiB | +0.0% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 1.02 ms | 1.08 ms | +77.3% |
| update-fanout/compose | 1.67 ms | 2.09 ms | +48.8% |
| update-fanout/memory/mounted | 1934 KiB | 1934 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 1.01 ms | 1.06 ms | +50.3% |
| update-leaf/compose | 32.4 µs | 41.0 µs | -23.4% |
| update-leaf/memory/mounted | 2971 KiB | 2971 KiB | +0.3% |
| update-leaf/memory/teardown | 8 KiB | 8 KiB | — |
| update-leaf/plain | 13.9 µs | 16.5 µs | -25.4% |
| update-repeated/compose | 258.1 µs | 274.8 µs | +49.4% |
| update-repeated/memory/mounted | 18 KiB | 18 KiB | +0.0% |
| update-repeated/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-repeated/plain | 41.0 µs | 42.6 µs | +46.4% |
| virtual-filtered-list.extreme/compose/burst | 785.83 ms | 817.72 ms | +16.1% |
| virtual-filtered-list.extreme/compose/cold | 470.17 ms | 482.49 ms | +14.8% |
| virtual-filtered-list.extreme/compose/counts | 1309.55 ms | 1309.55 ms | +18.0% |
| virtual-filtered-list.extreme/compose/settle | 2.2 µs | 2.9 µs | -12.2% |
| virtual-filtered-list.extreme/compose/steady | 13.21 ms | 14.38 ms | +62.3% |
| virtual-filtered-list.extreme/compose/teardown | 569.7 µs | 1.00 ms | +28.1% |
| virtual-filtered-list.extreme/memory/mounted | 29310 KiB | 29310 KiB | +0.4% |
| virtual-filtered-list.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.extreme/plain/burst | 713.01 ms | 742.93 ms | +13.5% |
| virtual-filtered-list.extreme/plain/cold | 447.40 ms | 456.51 ms | +12.3% |
| virtual-filtered-list.extreme/plain/settle | 2.5 µs | 3.1 µs | -10.2% |
| virtual-filtered-list.extreme/plain/steady | 9.95 ms | 12.76 ms | +13.0% |
| virtual-filtered-list.extreme/plain/teardown | 175.5 µs | 219.2 µs | +21.5% |
| virtual-filtered-list.large/compose/burst | 100.45 ms | 105.15 ms | -21.3% |
| virtual-filtered-list.large/compose/cold | 58.67 ms | 67.16 ms | -21.1% |
| virtual-filtered-list.large/compose/counts | 178.08 ms | 178.08 ms | -20.2% |
| virtual-filtered-list.large/compose/settle | 2.0 µs | 2.6 µs | +14.7% |
| virtual-filtered-list.large/compose/steady | 7.94 ms | 21.50 ms | -28.2% |
| virtual-filtered-list.large/compose/teardown | 270.9 µs | 302.9 µs | -17.5% |
| virtual-filtered-list.large/memory/mounted | 6591 KiB | 6591 KiB | -0.1% |
| virtual-filtered-list.large/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| virtual-filtered-list.large/plain/burst | 90.19 ms | 93.93 ms | -22.3% |
| virtual-filtered-list.large/plain/cold | 55.56 ms | 58.07 ms | -22.9% |
| virtual-filtered-list.large/plain/settle | 2.2 µs | 2.4 µs | -7.5% |
| virtual-filtered-list.large/plain/steady | 6.32 ms | 9.10 ms | -16.6% |
| virtual-filtered-list.large/plain/teardown | 79.8 µs | 118.2 µs | -30.2% |
| virtual-filtered-list.medium/compose/burst | 21.74 ms | 27.59 ms | +40.3% |
| virtual-filtered-list.medium/compose/cold | 9.92 ms | 13.18 ms | +29.1% |
| virtual-filtered-list.medium/compose/counts | 46.77 ms | 46.77 ms | +28.9% |
| virtual-filtered-list.medium/compose/settle | 2.3 µs | 4.4 µs | +95.8% |
| virtual-filtered-list.medium/compose/steady | 7.34 ms | 12.86 ms | +32.7% |
| virtual-filtered-list.medium/compose/teardown | 182.7 µs | 310.8 µs | +43.7% |
| virtual-filtered-list.medium/memory/mounted | 1690 KiB | 1690 KiB | -0.5% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| virtual-filtered-list.medium/plain/burst | 15.47 ms | 17.42 ms | +26.2% |
| virtual-filtered-list.medium/plain/cold | 9.00 ms | 9.81 ms | +23.6% |
| virtual-filtered-list.medium/plain/settle | 2.4 µs | 2.6 µs | +131.7% |
| virtual-filtered-list.medium/plain/steady | 4.82 ms | 8.37 ms | +24.5% |
| virtual-filtered-list.medium/plain/teardown | 55.7 µs | 84.6 µs | +28.5% |

## Trends over the last 5 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 5
    line [7066.0, 5543.7, 7237.4, 5686.9, 7152.5]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [7973.4, 4469.2, 6372.6, 8329.1, 6486.0]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [10165.4, 9216.8, 9665.2, 9978.1, 9734.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [82802.3, 50581.5, 69828.4, 88769.8, 70657.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.0, 1.4, 0.9, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [35005.4, 18632.4, 27080.2, 35193.8, 27318.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2433.2, 2448.0, 2047.5, 2462.7, 2150.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [3977.2, 3224.9, 4140.0, 3890.5, 2308.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [5290.3, 4827.2, 5663.1, 4686.6, 3446.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [67246.0, 49519.1, 68492.1, 64174.5, 36431.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 1.5, 1.3, 0.9, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [27760.5, 21861.1, 28776.1, 27735.8, 14259.9]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1322.6, 1369.8, 1473.6, 1235.4, 817.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [1323.9, 1003.8, 1015.7, 1393.3, 1350.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [1476.2, 1252.8, 1534.1, 2020.1, 1494.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [23867.1, 19387.9, 19009.4, 26417.7, 23918.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.6, 0.5, 0.7, 0.6, 0.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [10761.6, 7884.6, 7858.6, 11580.8, 10732.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [324.9, 265.1, 360.2, 330.2, 364.1]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 5
    line [4364.7, 4110.5, 2967.2, 3933.9, 3387.8]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 5
    line [711.2, 800.6, 607.6, 477.6, 634.0]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 5
    line [7902.9, 7477.1, 6241.6, 4790.8, 8023.0]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 5
    line [78609.4, 92594.9, 68205.5, 61162.9, 102717.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [1000995.4, 649605.7, 827609.5, 817730.1, 850748.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [577895.2, 378612.6, 488248.8, 479347.6, 508048.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [1654603.7, 1079198.6, 1175097.4, 1250668.3, 1290869.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.4, 2.3, 2.1, 2.5, 2.7]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [15779.8, 10502.8, 11138.1, 14441.3, 14435.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1548.2, 1027.8, 1454.5, 1218.9, 1300.6]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [154890.4, 128444.6, 160634.8, 131127.1, 92747.6]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [85427.7, 67633.1, 88323.0, 75304.4, 50982.4]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [239021.5, 215132.1, 252864.3, 233980.3, 154574.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.3, 2.6, 2.3, 2.1, 1.4]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [12579.7, 10061.1, 11578.2, 12301.5, 7189.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [645.5, 560.0, 667.9, 524.8, 426.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [60973.5, 38031.4, 52376.8, 60401.2, 49832.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [34661.7, 22286.8, 27784.8, 34773.5, 27032.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [118514.1, 79511.4, 99478.7, 120244.3, 95518.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 1.7, 2.0, 1.8, 1.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [11085.7, 7253.2, 10012.1, 11555.7, 9325.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [321.2, 197.5, 272.8, 300.0, 260.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [14803.3, 14614.1, 16726.1, 12786.5, 14954.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [494.7, 460.2, 556.3, 438.8, 498.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [24076.5, 20102.2, 26337.7, 16857.9, 22473.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.9, 1.4, 1.4, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [898.5, 738.2, 915.4, 728.4, 913.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [505.0, 483.9, 570.6, 456.2, 552.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [9267.5, 7649.3, 8819.0, 7527.5, 4153.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [364.9, 363.0, 352.1, 354.9, 214.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [17186.9, 15138.1, 17133.4, 18196.5, 9183.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 1.3, 1.0, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [900.6, 740.9, 960.9, 914.2, 562.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [293.1, 268.3, 300.4, 261.4, 176.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [2903.0, 2205.0, 2099.8, 2974.5, 2556.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [235.7, 151.9, 177.1, 197.7, 205.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [6235.9, 4301.7, 4056.7, 5171.3, 5243.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.7, 0.5, 0.6, 0.7, 0.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [900.7, 721.7, 726.3, 893.6, 900.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [129.6, 93.9, 92.8, 117.3, 114.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [43944.8, 49652.7, 47988.8, 29698.3, 43176.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [24318.3, 29383.2, 27673.1, 16670.2, 31766.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [171957.2, 186039.1, 167310.6, 123295.7, 165354.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.5, 2.4, 1.9, 1.4, 2.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [55777.6, 53577.7, 50133.5, 39276.8, 46710.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1166.2, 1250.5, 1210.7, 852.8, 1125.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [14223.9, 10112.5, 12562.1, 14156.6, 12318.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [10085.2, 8093.3, 10786.3, 9774.7, 8187.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [61324.7, 43273.8, 49318.3, 59239.5, 50342.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.3, 2.3, 1.3, 1.4, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [17757.5, 11250.2, 13808.3, 16812.4, 14226.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [402.0, 334.5, 342.0, 409.0, 328.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [6598.0, 5759.0, 5832.8, 7397.0, 8031.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [5533.0, 4973.6, 4379.8, 5367.7, 5532.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [36821.5, 27186.0, 29297.7, 36840.3, 37324.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.0, 0.8, 1.0, 1.0, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [8122.5, 6013.4, 6587.9, 8257.8, 8611.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [209.9, 162.9, 178.2, 203.1, 223.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [43856.4, 30819.5, 39620.1, 46195.7, 34050.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [35272.0, 22316.5, 25958.4, 25272.5, 22521.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [299395.8, 224918.6, 354874.5, 344164.7, 305465.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.0, 2.3, 2.2, 2.1, 2.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [138828.9, 114442.8, 130389.3, 149022.8, 141442.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1113.1, 1008.7, 1135.0, 1142.7, 938.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [14799.5, 16107.6, 15068.8, 9562.3, 14103.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [9959.0, 11012.2, 12054.0, 5995.1, 10893.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [108575.7, 122392.3, 109901.4, 70803.8, 95278.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.4, 2.3, 1.7, 1.2, 2.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [54663.7, 53686.1, 49520.9, 35601.7, 50620.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [426.8, 468.9, 421.4, 301.8, 417.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [9587.3, 8032.4, 8990.0, 8246.6, 6141.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [7363.0, 4577.9, 5476.0, 5199.7, 2955.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [66811.1, 53620.8, 58818.8, 56716.4, 42587.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.0, 2.4, 1.9, 1.3, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [30611.6, 24331.2, 26350.4, 25439.1, 16851.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [343.8, 275.0, 275.3, 250.5, 178.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [56918.5, 57816.9, 64861.9, 57298.0, 41668.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [37585.3, 33439.3, 26639.5, 26370.2, 17709.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [299971.8, 290261.6, 275882.9, 246923.8, 188701.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.2, 2.5, 2.6, 2.4, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [111100.1, 98602.0, 108843.3, 96709.2, 80918.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1695.6, 1492.8, 1554.0, 1321.7, 1121.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [14579.0, 10613.4, 14545.8, 14630.5, 14294.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [11822.7, 8962.3, 10446.4, 10920.2, 12397.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [106981.6, 68152.6, 84031.0, 81943.8, 92461.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.5, 2.0, 1.2, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [32130.3, 24615.2, 26060.1, 29804.4, 29026.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [444.3, 312.1, 398.7, 366.4, 398.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [7886.3, 5951.2, 5651.3, 7005.2, 5975.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4741.2, 4034.3, 4349.6, 4621.4, 4139.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [39739.3, 28322.1, 30443.5, 40006.1, 31482.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.9, 1.8, 0.9, 1.2, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [13505.6, 10554.5, 10764.4, 14004.6, 11660.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [219.7, 209.5, 176.3, 239.2, 181.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [21545.6, 16593.9, 19732.0, 18223.0, 20240.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [108357.4, 97604.6, 94554.7, 68774.7, 105463.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [380852.7, 318600.3, 305469.4, 235747.9, 326134.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.6, 2.6, 2.0, 2.1]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [108117.0, 86268.3, 85563.0, 67830.7, 94100.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [58095.6, 47581.7, 53524.2, 41865.2, 55282.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [12272.4, 8336.9, 9602.7, 10258.2, 8653.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [44369.0, 37505.6, 42657.7, 45583.5, 28770.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [167975.4, 156757.3, 178778.4, 177748.5, 126893.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.9, 2.2, 2.1, 2.1, 1.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [59586.7, 47559.2, 52936.9, 56323.7, 38112.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [20125.3, 18784.0, 18141.3, 18008.7, 11747.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [7716.5, 5306.9, 5607.2, 6834.3, 6801.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [21813.3, 15408.9, 18680.9, 19246.9, 18054.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [115027.8, 65603.9, 79817.6, 84277.7, 93806.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.9, 1.1, 1.8, 1.3, 1.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [43725.5, 23670.9, 26073.3, 34292.7, 37507.0]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [8434.1, 5180.9, 6439.8, 5700.6, 6849.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [68538.4, 64651.8, 71363.8, 67582.7, 73434.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [30533.7, 18067.7, 24857.5, 26173.7, 23390.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [214046.5, 183672.4, 194654.5, 212861.2, 192775.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.7, 2.8, 2.5, 2.4, 2.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [40959.9, 41895.2, 45104.4, 49642.6, 41875.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [12574.4, 12110.7, 12281.4, 13947.6, 11981.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [25138.0, 29117.1, 26084.3, 27208.0, 22278.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [11042.2, 9049.6, 9356.3, 9991.6, 9867.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [93732.8, 86681.3, 82697.6, 91767.0, 79084.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.4, 2.9, 2.0, 1.6, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [15319.7, 16098.0, 14467.8, 15851.3, 15552.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2935.6, 4085.6, 3071.7, 3324.2, 3016.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [11385.0, 12950.9, 11111.7, 7729.0, 12240.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4668.4, 5256.4, 5871.1, 3177.0, 5191.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [35454.1, 40535.5, 35093.2, 22790.3, 37201.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.8, 1.7, 1.2, 1.1, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [7724.8, 9185.6, 7616.8, 6113.4, 6830.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1145.7, 1272.3, 1097.5, 826.3, 1385.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [140397.7, 148326.6, 131611.6, 81796.9, 128068.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [25019.6, 33925.3, 31218.3, 16487.5, 30058.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [373375.2, 386115.4, 369867.2, 235835.5, 339320.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.6, 2.7, 2.1, 1.5, 2.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [121050.5, 127031.9, 128855.2, 88021.1, 107979.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [15043.8, 16492.8, 13210.1, 9857.1, 13678.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [41078.1, 34277.5, 38519.9, 43347.7, 37716.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [10292.0, 7577.0, 8738.7, 10809.0, 10632.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [127397.4, 84635.3, 108901.3, 131714.8, 109539.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.6, 2.2, 1.8, 1.8, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [43098.3, 26645.0, 36343.2, 42235.9, 34420.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [3211.8, 2923.8, 3086.8, 3432.1, 3239.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [22636.1, 18106.0, 18715.3, 16105.4, 20259.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [6971.5, 6940.3, 6135.0, 3581.2, 5214.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [70724.6, 62309.9, 61495.9, 50995.3, 70898.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.9, 1.0, 1.6, 1.3, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [21462.4, 18406.4, 17783.9, 14098.3, 19390.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1468.9, 1088.2, 1098.0, 998.7, 1246.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [35492.8, 38602.6, 34853.2, 34503.4, 24137.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [25381.9, 25373.2, 24411.1, 26921.3, 16595.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [109609.2, 119787.4, 107055.1, 109314.0, 70902.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.2, 3.1, 2.5, 1.8, 1.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [4326.5, 4520.8, 4564.6, 4269.4, 2805.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [14348.5, 15324.6, 15509.0, 13026.3, 10207.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [14055.7, 10898.0, 14228.7, 13100.6, 10595.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [9940.6, 12355.7, 14006.6, 13761.2, 7721.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [47881.0, 46492.0, 47396.1, 44780.0, 29172.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.8, 1.7, 1.6, 1.3, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [2208.7, 1616.4, 2008.0, 1870.3, 1496.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [4892.3, 4018.5, 4929.6, 4478.3, 3532.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [5473.9, 4110.7, 5427.5, 4373.5, 5080.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4287.2, 4624.6, 4364.6, 3852.2, 4096.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [19123.3, 18176.0, 18997.5, 15044.3, 18674.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.9, 1.2, 1.3, 0.7, 0.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [863.8, 726.5, 899.3, 732.0, 872.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1391.5, 1238.5, 1467.3, 1201.7, 1425.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [35946.3, 27146.4, 29329.0, 24353.0, 34556.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [28235.2, 27816.7, 22586.1, 16003.2, 22804.4]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [154106.7, 124071.9, 108745.5, 95561.3, 141698.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.4, 1.6, 1.9, 1.6, 1.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [34056.0, 30224.5, 21788.0, 18348.1, 31071.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [14673.6, 12207.9, 13021.1, 10238.6, 13451.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [17732.3, 15097.1, 15259.6, 16394.6, 10029.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [16897.1, 13038.8, 15023.8, 14164.7, 7750.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [71479.3, 68708.5, 64235.0, 74282.3, 43773.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.2, 2.4, 1.8, 1.9, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [18561.6, 12725.0, 14855.1, 17039.3, 7377.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [5599.3, 5261.8, 5232.4, 5032.5, 3577.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [5689.1, 5080.1, 4394.3, 3609.1, 5867.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [5193.7, 4689.2, 4341.1, 3796.9, 4646.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [26376.9, 24044.1, 20707.4, 16214.0, 24178.2]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 0.8, 1.2, 1.1, 1.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [6834.0, 6284.3, 4505.0, 3461.8, 6410.6]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1516.4, 1367.4, 1346.2, 1065.7, 1469.7]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 5
    line [12197.4, 14827.2, 11431.8, 11755.4, 10694.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [8488.5, 5878.7, 7025.5, 8978.6, 7100.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [19992.7, 17445.9, 18918.7, 20856.9, 16661.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [33878.1, 35074.4, 30162.2, 36223.4, 31923.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.9, 1.9, 1.0, 1.2, 1.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [217.2, 231.3, 192.3, 232.7, 187.9]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2387.5, 2847.7, 2186.6, 2630.9, 2126.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [3280.9, 4437.2, 4088.1, 2196.9, 3941.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [7897.4, 8389.0, 8199.7, 4577.1, 7277.8]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [15822.8, 17748.2, 17092.5, 12308.3, 15882.3]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.4, 1.0, 0.7, 1.2, 1.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [189.5, 217.6, 195.6, 129.9, 247.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1237.9, 1247.6, 1095.5, 832.6, 1525.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [1527.7, 1183.3, 1470.7, 1150.7, 1461.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [2017.3, 1670.7, 2283.9, 2199.8, 1775.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [5005.1, 3727.9, 4751.2, 4012.8, 4772.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.6, 0.5, 0.7, 0.6, 0.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [192.2, 151.9, 195.4, 169.3, 193.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [405.5, 357.7, 409.6, 379.3, 410.0]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 5
    line [1388.4, 1121.1, 1165.5, 1246.5, 744.6]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 5
    line [2947.2, 2067.9, 2230.9, 2757.4, 2776.5]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 5
    line [4310.0, 2715.8, 3384.8, 4196.1, 3253.8]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 5
    line [2195.4, 2629.4, 2645.7, 1597.5, 2154.0]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 5
    line [62427.3, 55411.9, 59007.2, 55268.0, 37452.3]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 5
    line [3260.2, 2310.3, 2308.4, 2998.5, 3130.1]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 5
    line [3123.4, 2426.1, 3070.7, 3075.5, 1510.8]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 5
    line [3153.5, 2368.2, 3156.9, 2493.3, 3173.9]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 5
    line [23507.6, 25502.7, 24268.1, 23925.0, 13826.7]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 5
    line [8589.5, 10063.8, 8321.7, 5755.2, 9096.4]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 5
    line [210.1, 255.9, 233.8, 154.5, 199.1]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 5
    line [12737.8, 7972.3, 14040.4, 8399.4, 13018.7]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 5
    line [1114.2, 1418.0, 1237.9, 833.8, 1092.2]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 5
    line [1383.2, 1315.4, 1053.7, 814.1, 1357.6]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [30587.6, 27153.8, 21618.8, 17819.1, 28569.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [10856.9, 10168.8, 11266.7, 7203.0, 9615.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [220548.6, 195202.9, 178735.2, 150158.9, 213045.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.5, 2.3, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [95344.4, 86399.7, 78517.3, 57748.3, 88680.4]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1440.2, 1108.3, 1017.0, 945.1, 1329.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [28331.7, 29194.4, 23898.9, 15283.2, 21304.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [5033.3, 5556.1, 7082.4, 4225.2, 5750.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [164944.4, 199293.7, 189399.8, 118589.2, 158304.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.3, 2.2, 1.5, 1.3, 2.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [78144.2, 91648.4, 90392.9, 57216.1, 74792.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1131.9, 1340.4, 1154.4, 679.0, 1138.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [23453.3, 21799.1, 18220.6, 12056.4, 18087.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [3916.3, 3552.1, 3471.8, 3619.8, 5195.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [157341.3, 144619.5, 120989.0, 101507.4, 150427.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.6, 1.1, 1.6, 1.3, 1.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [68137.6, 66827.8, 52448.9, 42684.5, 69240.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1127.7, 851.7, 786.2, 667.7, 1018.8]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 5
    line [9311.5, 7812.6, 5289.2, 4995.3, 8422.7]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [150273.0, 112911.0, 121416.5, 93176.6, 92457.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4.7, 4.1, 5.3, 4.0, 5.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [372778.1, 373769.6, 336406.2, 234608.4, 336859.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.2, 2.0, 2.6, 2.3, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [195514.6, 187714.9, 176753.5, 161930.8, 213758.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2.7, 2.2, 2.6, 2.0, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [47787.7, 38098.6, 35356.9, 27495.4, 40907.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4.7, 3.8, 4.3, 3.0, 4.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [137328.3, 128306.1, 108640.8, 93306.7, 132590.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.9, 2.1, 1.5, 1.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [73648.7, 75887.3, 69815.8, 56668.8, 76011.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2.2, 1.9, 2.3, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [11026.1, 16918.2, 15521.5, 9797.7, 9508.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [3.4, 4.1, 3.8, 2.1, 4.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [38312.0, 43711.1, 41478.9, 27276.0, 35788.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.6, 2.3, 1.4, 1.0, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [22879.8, 21158.9, 20669.5, 11234.5, 19247.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1.6, 2.2, 1.3, 1.1, 1.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [144191.5, 140514.2, 134485.0, 130261.5, 89013.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [11248.1, 10707.8, 10302.5, 10359.6, 6592.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [260366.7, 236326.5, 235406.5, 250096.9, 168151.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.2, 2.7, 2.7, 1.9, 1.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [59382.1, 47163.0, 56325.0, 59974.6, 36771.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [4749.9, 5546.4, 3865.7, 3720.6, 3017.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [34412.2, 36085.4, 37382.1, 20706.1, 32140.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4669.2, 3198.3, 3252.0, 1930.5, 2902.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [68108.7, 71660.9, 75806.4, 42217.4, 62298.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.9, 1.4, 1.1, 2.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [18186.3, 18219.7, 19870.3, 12513.3, 15413.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [905.4, 849.6, 808.8, 547.8, 794.9]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [13158.0, 8429.4, 10848.0, 11569.4, 11911.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [1280.2, 858.7, 1042.4, 1156.7, 1141.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [30461.1, 22198.7, 24478.9, 31175.6, 31943.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 1.0, 1.5, 0.8, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [9951.3, 7008.1, 7229.8, 9958.0, 9552.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [295.6, 232.2, 265.3, 275.9, 291.4]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 5
    line [648.8, 451.0, 532.3, 625.2, 352.1]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 5
    line [5245.3, 3804.5, 4306.4, 3519.8, 5135.7]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 5
    line [2780.0, 2903.7, 1969.5, 1580.4, 2830.6]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 5
    line [1566.5, 1082.5, 1636.5, 1120.3, 1667.0]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 5
    line [38.4, 45.2, 34.0, 42.4, 32.4]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 5
    line [260.3, 256.5, 213.5, 172.8, 258.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [755372.8, 643335.3, 840593.0, 677052.9, 785834.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [450019.9, 386255.9, 516199.7, 409422.1, 470173.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [1211615.7, 1025435.3, 1382544.8, 1109463.6, 1309554.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 2.4, 2.5, 2.5, 2.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [13279.0, 8339.0, 11562.3, 8141.6, 13210.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [544.4, 463.4, 584.8, 444.6, 569.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [121470.1, 79686.1, 103625.3, 127661.2, 100448.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [74703.0, 46699.4, 60701.8, 74330.6, 58665.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [217228.4, 134954.8, 180781.0, 223302.7, 178084.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.5, 2.4, 2.2, 1.8, 2.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [13239.5, 6151.5, 9835.8, 11064.6, 7944.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [343.3, 199.6, 274.7, 328.3, 270.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [21378.5, 26026.2, 24174.5, 15497.0, 21738.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [10758.2, 12413.2, 12867.8, 7685.3, 9918.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [50886.2, 58244.0, 54192.1, 36278.0, 46768.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.8, 2.2, 1.0, 1.2, 2.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [10427.3, 9883.8, 9577.1, 5530.9, 7339.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [178.1, 212.9, 196.0, 127.1, 182.7]
```
