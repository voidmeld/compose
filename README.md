# Compose performance

Latest: `1c92579d27238e2b82753a4ed7b01b8b9bed186b` on 2026-12-09T061730Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 4.82 ms | 4.90 ms | +6.6% |
| animate-many/memory/mounted | 2081 KiB | 2081 KiB | -0.6% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 1.30 ms | 1.33 ms | -7.8% |
| animated-navigation.extreme/compose/burst | 4.76 ms | 4.92 ms | -15.1% |
| animated-navigation.extreme/compose/cold | 7.41 ms | 9.49 ms | -20.1% |
| animated-navigation.extreme/compose/counts | 43.16 ms | 43.16 ms | -27.1% |
| animated-navigation.extreme/compose/settle | 0.8 µs | 1.6 µs | -5.1% |
| animated-navigation.extreme/compose/steady | 15.79 ms | 16.11 ms | -30.5% |
| animated-navigation.extreme/compose/teardown | 1.70 ms | 1.92 ms | -28.5% |
| animated-navigation.extreme/memory/mounted | 6501 KiB | 6501 KiB | -0.2% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.extreme/plain/burst | 762.8 µs | 807.1 µs | -30.7% |
| animated-navigation.extreme/plain/cold | 2.88 ms | 5.70 ms | -32.5% |
| animated-navigation.extreme/plain/settle | 0.5 µs | 1.0 µs | -41.2% |
| animated-navigation.extreme/plain/steady | 10.17 ms | 10.73 ms | -27.5% |
| animated-navigation.extreme/plain/teardown | 2.69 ms | 3.30 ms | -13.0% |
| animated-navigation.large/compose/burst | 1.80 ms | 1.90 ms | -46.7% |
| animated-navigation.large/compose/cold | 4.35 ms | 5.76 ms | -25.6% |
| animated-navigation.large/compose/counts | 28.89 ms | 28.89 ms | -46.3% |
| animated-navigation.large/compose/settle | 0.8 µs | 1.1 µs | +2.6% |
| animated-navigation.large/compose/steady | 11.56 ms | 11.92 ms | -50.7% |
| animated-navigation.large/compose/teardown | 915.6 µs | 1.16 ms | -31.0% |
| animated-navigation.large/memory/mounted | 3245 KiB | 3245 KiB | -0.1% |
| animated-navigation.large/memory/teardown | 1 KiB | 1 KiB | — |
| animated-navigation.large/plain/burst | 366.0 µs | 441.2 µs | -47.0% |
| animated-navigation.large/plain/cold | 1.35 ms | 3.67 ms | -39.0% |
| animated-navigation.large/plain/settle | 0.5 µs | 0.7 µs | -12.7% |
| animated-navigation.large/plain/steady | 4.84 ms | 5.76 ms | -46.5% |
| animated-navigation.large/plain/teardown | 1.06 ms | 1.18 ms | +0.3% |
| animated-navigation.medium/compose/burst | 918.7 µs | 944.1 µs | -3.8% |
| animated-navigation.medium/compose/cold | 1.56 ms | 2.43 ms | +19.0% |
| animated-navigation.medium/compose/counts | 17.08 ms | 17.08 ms | -1.2% |
| animated-navigation.medium/compose/settle | 0.5 µs | 0.7 µs | +1.9% |
| animated-navigation.medium/compose/steady | 6.77 ms | 6.87 ms | -8.6% |
| animated-navigation.medium/compose/teardown | 383.4 µs | 488.8 µs | +30.4% |
| animated-navigation.medium/memory/mounted | 1075 KiB | 1075 KiB | +0.1% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.medium/plain/burst | 188.1 µs | 257.1 µs | +0.6% |
| animated-navigation.medium/plain/cold | 763.3 µs | 1.58 ms | +60.7% |
| animated-navigation.medium/plain/settle | 0.5 µs | 1.4 µs | +24.4% |
| animated-navigation.medium/plain/steady | 2.16 ms | 2.34 ms | -0.3% |
| animated-navigation.medium/plain/teardown | 199.3 µs | 411.3 µs | +23.1% |
| branch-swap/compose | 2.72 ms | 4.22 ms | -8.7% |
| branch-swap/memory/mounted | 15 KiB | 15 KiB | +0.0% |
| branch-swap/memory/teardown | 1 KiB | 1 KiB | — |
| branch-swap/plain | 2.30 ms | 3.46 ms | -2.7% |
| cold-mount-100/compose | 478.6 µs | 753.3 µs | -36.2% |
| cold-mount-100/memory/mounted | 2455 KiB | 2455 KiB | +2.5% |
| cold-mount-100/memory/teardown | 1 KiB | 1 KiB | — |
| cold-mount-100/plain | 443.5 µs | 816.6 µs | -21.6% |
| cold-mount-1000/compose | 3.82 ms | 8.17 ms | -29.2% |
| cold-mount-1000/memory/mounted | 24052 KiB | 24052 KiB | +2.1% |
| cold-mount-1000/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| cold-mount-1000/plain | 3.61 ms | 4.63 ms | -16.9% |
| cold-mount-10000/compose | 87.72 ms | 98.42 ms | +9.5% |
| cold-mount-10000/memory/mounted | 245505 KiB | 245505 KiB | +3.5% |
| cold-mount-10000/memory/teardown | 1 KiB | 1 KiB | — |
| cold-mount-10000/plain | 87.44 ms | 94.37 ms | +146.0% |
| data-grid.extreme/compose/burst | 709.02 ms | 803.06 ms | +6.7% |
| data-grid.extreme/compose/cold | 429.27 ms | 484.05 ms | +12.3% |
| data-grid.extreme/compose/counts | 1144.38 ms | 1144.38 ms | +5.2% |
| data-grid.extreme/compose/settle | 2.6 µs | 3.0 µs | +5.2% |
| data-grid.extreme/compose/steady | 12.57 ms | 20.75 ms | +14.4% |
| data-grid.extreme/compose/teardown | 1.40 ms | 2.56 ms | +19.6% |
| data-grid.extreme/memory/mounted | 30351 KiB | 30351 KiB | +0.1% |
| data-grid.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| data-grid.extreme/plain/burst | 651.99 ms | 727.88 ms | +8.7% |
| data-grid.extreme/plain/cold | 402.82 ms | 452.16 ms | +9.4% |
| data-grid.extreme/plain/settle | 2.3 µs | 3.1 µs | -13.4% |
| data-grid.extreme/plain/steady | 13.86 ms | 15.61 ms | -1.5% |
| data-grid.extreme/plain/teardown | 474.6 µs | 1.24 ms | +8.2% |
| data-grid.large/compose/burst | 101.05 ms | 112.28 ms | -27.0% |
| data-grid.large/compose/cold | 55.72 ms | 62.42 ms | -25.5% |
| data-grid.large/compose/counts | 162.85 ms | 162.85 ms | -30.4% |
| data-grid.large/compose/settle | 2.6 µs | 3.9 µs | +11.2% |
| data-grid.large/compose/steady | 8.14 ms | 13.35 ms | -38.4% |
| data-grid.large/compose/teardown | 623.2 µs | 1.04 ms | +1.5% |
| data-grid.large/memory/mounted | 7037 KiB | 7037 KiB | +0.4% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.large/plain/burst | 79.83 ms | 91.22 ms | -28.8% |
| data-grid.large/plain/cold | 48.64 ms | 64.14 ms | -31.2% |
| data-grid.large/plain/settle | 2.9 µs | 3.5 µs | +32.8% |
| data-grid.large/plain/steady | 6.88 ms | 12.26 ms | -40.0% |
| data-grid.large/plain/teardown | 194.6 µs | 238.4 µs | -0.0% |
| data-grid.medium/compose/burst | 43.60 ms | 46.06 ms | -13.4% |
| data-grid.medium/compose/cold | 23.60 ms | 26.69 ms | -11.3% |
| data-grid.medium/compose/counts | 84.38 ms | 84.38 ms | -12.2% |
| data-grid.medium/compose/settle | 1.6 µs | 2.2 µs | +9.6% |
| data-grid.medium/compose/steady | 8.02 ms | 13.20 ms | -6.7% |
| data-grid.medium/compose/teardown | 266.1 µs | 336.8 µs | -10.2% |
| data-grid.medium/memory/mounted | 3660 KiB | 3660 KiB | -0.1% |
| data-grid.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| data-grid.medium/plain/burst | 36.20 ms | 38.35 ms | -13.1% |
| data-grid.medium/plain/cold | 21.78 ms | 22.17 ms | -14.8% |
| data-grid.medium/plain/settle | 1.5 µs | 3.8 µs | -27.6% |
| data-grid.medium/plain/steady | 5.21 ms | 7.45 ms | -4.9% |
| data-grid.medium/plain/teardown | 94.3 µs | 141.0 µs | +18.2% |
| dense-dashboard.extreme/compose/burst | 12.93 ms | 17.78 ms | -0.1% |
| dense-dashboard.extreme/compose/cold | 468.2 µs | 808.6 µs | -1.6% |
| dense-dashboard.extreme/compose/counts | 20.10 ms | 20.10 ms | -5.0% |
| dense-dashboard.extreme/compose/settle | 1.2 µs | 1.5 µs | +8.1% |
| dense-dashboard.extreme/compose/steady | 872.3 µs | 900.8 µs | +4.9% |
| dense-dashboard.extreme/compose/teardown | 501.0 µs | 553.6 µs | -1.7% |
| dense-dashboard.extreme/memory/mounted | 1312 KiB | 1312 KiB | +2.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.extreme/plain/burst | 6.52 ms | 9.46 ms | +17.9% |
| dense-dashboard.extreme/plain/cold | 197.7 µs | 777.1 µs | -1.3% |
| dense-dashboard.extreme/plain/settle | 0.8 µs | 1.1 µs | -28.9% |
| dense-dashboard.extreme/plain/steady | 113.8 µs | 120.3 µs | -8.0% |
| dense-dashboard.extreme/plain/teardown | 180.3 µs | 255.0 µs | -16.7% |
| dense-dashboard.large/compose/burst | 7.37 ms | 15.74 ms | -13.2% |
| dense-dashboard.large/compose/cold | 495.0 µs | 863.6 µs | +38.5% |
| dense-dashboard.large/compose/counts | 12.14 ms | 12.14 ms | -34.0% |
| dense-dashboard.large/compose/settle | 0.8 µs | 6.8 µs | -16.6% |
| dense-dashboard.large/compose/steady | 650.0 µs | 1.28 ms | -35.7% |
| dense-dashboard.large/compose/teardown | 222.0 µs | 594.5 µs | -25.1% |
| dense-dashboard.large/memory/mounted | 689 KiB | 689 KiB | +0.6% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.large/plain/burst | 2.48 ms | 3.66 ms | -20.4% |
| dense-dashboard.large/plain/cold | 102.0 µs | 451.8 µs | -26.8% |
| dense-dashboard.large/plain/settle | 0.5 µs | 0.9 µs | -16.0% |
| dense-dashboard.large/plain/steady | 87.2 µs | 90.9 µs | -36.2% |
| dense-dashboard.large/plain/teardown | 84.0 µs | 125.8 µs | -20.3% |
| dense-dashboard.medium/compose/burst | 2.54 ms | 3.24 ms | +18.2% |
| dense-dashboard.medium/compose/cold | 163.8 µs | 426.3 µs | +1.4% |
| dense-dashboard.medium/compose/counts | 5.54 ms | 5.54 ms | +5.4% |
| dense-dashboard.medium/compose/settle | 0.6 µs | 0.7 µs | +14.3% |
| dense-dashboard.medium/compose/steady | 845.0 µs | 879.2 µs | +5.6% |
| dense-dashboard.medium/compose/teardown | 99.8 µs | 120.4 µs | -0.4% |
| dense-dashboard.medium/memory/mounted | 335 KiB | 335 KiB | +2.8% |
| dense-dashboard.medium/memory/teardown | 1 KiB | 1 KiB | — |
| dense-dashboard.medium/plain/burst | 1.07 ms | 2.17 ms | +20.2% |
| dense-dashboard.medium/plain/cold | 69.8 µs | 180.3 µs | -34.3% |
| dense-dashboard.medium/plain/settle | 0.6 µs | 0.9 µs | +23.9% |
| dense-dashboard.medium/plain/steady | 112.8 µs | 124.5 µs | +2.6% |
| dense-dashboard.medium/plain/teardown | 39.9 µs | 63.1 µs | -0.6% |
| entities-identity-churn-10.extreme/compose/burst | 39.94 ms | 53.07 ms | +17.9% |
| entities-identity-churn-10.extreme/compose/cold | 26.70 ms | 37.97 ms | +51.1% |
| entities-identity-churn-10.extreme/compose/counts | 141.35 ms | 141.35 ms | +24.4% |
| entities-identity-churn-10.extreme/compose/settle | 1.8 µs | 2.3 µs | -5.7% |
| entities-identity-churn-10.extreme/compose/steady | 37.89 ms | 54.63 ms | +35.4% |
| entities-identity-churn-10.extreme/compose/teardown | 1.03 ms | 2.07 ms | +30.7% |
| entities-identity-churn-10.extreme/memory/mounted | 4493 KiB | 4493 KiB | +0.3% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 13.06 ms | 19.90 ms | +25.1% |
| entities-identity-churn-10.extreme/plain/cold | 8.68 ms | 17.59 ms | +28.9% |
| entities-identity-churn-10.extreme/plain/settle | 1.5 µs | 1.7 µs | -3.3% |
| entities-identity-churn-10.extreme/plain/steady | 23.63 ms | 28.62 ms | +38.3% |
| entities-identity-churn-10.extreme/plain/teardown | 297.0 µs | 366.9 µs | +28.5% |
| entities-identity-churn-10.large/compose/burst | 9.82 ms | 11.46 ms | -30.7% |
| entities-identity-churn-10.large/compose/cold | 6.66 ms | 10.81 ms | -25.1% |
| entities-identity-churn-10.large/compose/counts | 42.09 ms | 42.09 ms | -27.5% |
| entities-identity-churn-10.large/compose/settle | 1.1 µs | 1.1 µs | -39.0% |
| entities-identity-churn-10.large/compose/steady | 11.95 ms | 15.51 ms | -18.4% |
| entities-identity-churn-10.large/compose/teardown | 294.8 µs | 323.1 µs | -28.1% |
| entities-identity-churn-10.large/memory/mounted | 1816 KiB | 1816 KiB | +0.7% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.large/plain/burst | 3.33 ms | 4.47 ms | -32.3% |
| entities-identity-churn-10.large/plain/cold | 1.68 ms | 4.58 ms | -44.3% |
| entities-identity-churn-10.large/plain/settle | 1.1 µs | 1.2 µs | +15.8% |
| entities-identity-churn-10.large/plain/steady | 7.05 ms | 8.52 ms | -20.8% |
| entities-identity-churn-10.large/plain/teardown | 82.6 µs | 119.5 µs | -17.8% |
| entities-identity-churn-10.medium/compose/burst | 6.46 ms | 9.03 ms | -2.4% |
| entities-identity-churn-10.medium/compose/cold | 4.79 ms | 9.42 ms | -5.1% |
| entities-identity-churn-10.medium/compose/counts | 28.58 ms | 28.58 ms | +3.1% |
| entities-identity-churn-10.medium/compose/settle | 0.8 µs | 1.1 µs | +8.3% |
| entities-identity-churn-10.medium/compose/steady | 6.18 ms | 9.20 ms | -0.4% |
| entities-identity-churn-10.medium/compose/teardown | 182.7 µs | 203.6 µs | -6.9% |
| entities-identity-churn-10.medium/memory/mounted | 982 KiB | 982 KiB | +2.0% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 2.15 ms | 2.69 ms | -3.8% |
| entities-identity-churn-10.medium/plain/cold | 1.07 ms | 2.18 ms | -2.5% |
| entities-identity-churn-10.medium/plain/settle | 0.7 µs | 1.1 µs | -10.6% |
| entities-identity-churn-10.medium/plain/steady | 3.99 ms | 6.26 ms | +2.6% |
| entities-identity-churn-10.medium/plain/teardown | 45.1 µs | 63.1 µs | -3.2% |
| entities-identity-churn-50.extreme/compose/burst | 35.59 ms | 47.79 ms | -15.4% |
| entities-identity-churn-50.extreme/compose/cold | 25.96 ms | 43.29 ms | -19.3% |
| entities-identity-churn-50.extreme/compose/counts | 269.20 ms | 269.20 ms | -9.8% |
| entities-identity-churn-50.extreme/compose/settle | 2.4 µs | 2.8 µs | +14.7% |
| entities-identity-churn-50.extreme/compose/steady | 126.81 ms | 145.72 ms | -4.3% |
| entities-identity-churn-50.extreme/compose/teardown | 1.07 ms | 4.70 ms | -19.4% |
| entities-identity-churn-50.extreme/memory/mounted | 4496 KiB | 4496 KiB | +0.7% |
| entities-identity-churn-50.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 14.38 ms | 16.96 ms | +0.5% |
| entities-identity-churn-50.extreme/plain/cold | 9.85 ms | 15.61 ms | +18.8% |
| entities-identity-churn-50.extreme/plain/settle | 2.0 µs | 2.7 µs | +4.4% |
| entities-identity-churn-50.extreme/plain/steady | 52.91 ms | 68.31 ms | -6.3% |
| entities-identity-churn-50.extreme/plain/teardown | 397.5 µs | 437.3 µs | +27.0% |
| entities-identity-churn-50.large/compose/burst | 13.00 ms | 22.13 ms | +36.4% |
| entities-identity-churn-50.large/compose/cold | 9.90 ms | 13.01 ms | +46.2% |
| entities-identity-churn-50.large/compose/counts | 93.22 ms | 93.22 ms | +34.7% |
| entities-identity-churn-50.large/compose/settle | 1.3 µs | 1.8 µs | +3.2% |
| entities-identity-churn-50.large/compose/steady | 46.72 ms | 57.11 ms | +49.3% |
| entities-identity-churn-50.large/compose/teardown | 381.5 µs | 403.4 µs | +40.5% |
| entities-identity-churn-50.large/memory/mounted | 1930 KiB | 1930 KiB | +1.4% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.large/plain/burst | 4.47 ms | 6.25 ms | +16.4% |
| entities-identity-churn-50.large/plain/cold | 3.49 ms | 7.46 ms | +90.3% |
| entities-identity-churn-50.large/plain/settle | 1.1 µs | 1.9 µs | +1.0% |
| entities-identity-churn-50.large/plain/steady | 17.39 ms | 27.60 ms | +30.8% |
| entities-identity-churn-50.large/plain/teardown | 104.5 µs | 142.0 µs | +19.1% |
| entities-identity-churn-50.medium/compose/burst | 6.84 ms | 24.81 ms | -32.1% |
| entities-identity-churn-50.medium/compose/cold | 3.97 ms | 10.43 ms | -27.1% |
| entities-identity-churn-50.medium/compose/counts | 36.66 ms | 36.66 ms | -41.4% |
| entities-identity-churn-50.medium/compose/settle | 1.2 µs | 2.3 µs | -24.1% |
| entities-identity-churn-50.medium/compose/steady | 16.68 ms | 29.57 ms | -37.0% |
| entities-identity-churn-50.medium/compose/teardown | 182.3 µs | 543.8 µs | -40.7% |
| entities-identity-churn-50.medium/memory/mounted | 1075 KiB | 1075 KiB | +0.8% |
| entities-identity-churn-50.medium/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| entities-identity-churn-50.medium/plain/burst | 1.84 ms | 3.12 ms | -49.5% |
| entities-identity-churn-50.medium/plain/cold | 1.04 ms | 4.29 ms | -29.5% |
| entities-identity-churn-50.medium/plain/settle | 0.9 µs | 1.5 µs | -25.6% |
| entities-identity-churn-50.medium/plain/steady | 7.19 ms | 9.42 ms | -37.9% |
| entities-identity-churn-50.medium/plain/teardown | 47.0 µs | 79.3 µs | -36.1% |
| entities-identity-churn.extreme/compose/burst | 40.96 ms | 73.52 ms | -23.7% |
| entities-identity-churn.extreme/compose/cold | 21.63 ms | 38.12 ms | -44.4% |
| entities-identity-churn.extreme/compose/counts | 193.09 ms | 193.09 ms | -22.7% |
| entities-identity-churn.extreme/compose/settle | 2.4 µs | 3.2 µs | +18.0% |
| entities-identity-churn.extreme/compose/steady | 65.59 ms | 82.54 ms | -29.8% |
| entities-identity-churn.extreme/compose/teardown | 1.24 ms | 1.40 ms | -18.5% |
| entities-identity-churn.extreme/memory/mounted | 4830 KiB | 4830 KiB | +0.6% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.extreme/plain/burst | 15.29 ms | 22.38 ms | -10.8% |
| entities-identity-churn.extreme/plain/cold | 9.95 ms | 13.71 ms | +10.9% |
| entities-identity-churn.extreme/plain/settle | 2.3 µs | 10.2 µs | +33.9% |
| entities-identity-churn.extreme/plain/steady | 29.26 ms | 34.27 ms | -31.3% |
| entities-identity-churn.extreme/plain/teardown | 367.4 µs | 489.3 µs | -21.0% |
| entities-identity-churn.large/compose/burst | 12.11 ms | 16.22 ms | +6.3% |
| entities-identity-churn.large/compose/cold | 8.93 ms | 13.48 ms | -12.0% |
| entities-identity-churn.large/compose/counts | 82.87 ms | 82.87 ms | +10.7% |
| entities-identity-churn.large/compose/settle | 1.6 µs | 2.1 µs | +21.1% |
| entities-identity-churn.large/compose/steady | 23.65 ms | 33.81 ms | -4.7% |
| entities-identity-churn.large/compose/teardown | 346.0 µs | 395.4 µs | -4.0% |
| entities-identity-churn.large/memory/mounted | 1799 KiB | 1799 KiB | +0.4% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.large/plain/burst | 4.14 ms | 8.22 ms | -11.4% |
| entities-identity-churn.large/plain/cold | 3.62 ms | 6.60 ms | +56.6% |
| entities-identity-churn.large/plain/settle | 1.4 µs | 1.8 µs | +68.4% |
| entities-identity-churn.large/plain/steady | 13.11 ms | 19.42 ms | +5.5% |
| entities-identity-churn.large/plain/teardown | 94.8 µs | 116.8 µs | +5.4% |
| entities-identity-churn.medium/compose/burst | 5.47 ms | 8.49 ms | -25.8% |
| entities-identity-churn.medium/compose/cold | 3.30 ms | 5.76 ms | -19.0% |
| entities-identity-churn.medium/compose/counts | 28.98 ms | 28.98 ms | -15.4% |
| entities-identity-churn.medium/compose/settle | 1.0 µs | 1.5 µs | -20.8% |
| entities-identity-churn.medium/compose/steady | 9.89 ms | 12.40 ms | -10.5% |
| entities-identity-churn.medium/compose/teardown | 173.3 µs | 572.7 µs | -22.2% |
| entities-identity-churn.medium/memory/mounted | 1033 KiB | 1033 KiB | -0.6% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| entities-identity-churn.medium/plain/burst | 1.70 ms | 2.99 ms | -32.0% |
| entities-identity-churn.medium/plain/cold | 826.1 µs | 2.45 ms | -51.6% |
| entities-identity-churn.medium/plain/settle | 1.0 µs | 1.2 µs | +12.4% |
| entities-identity-churn.medium/plain/steady | 4.70 ms | 6.64 ms | -27.1% |
| entities-identity-churn.medium/plain/teardown | 48.3 µs | 61.3 µs | -13.8% |
| entities-integrated.extreme/compose/burst | 18.13 ms | 19.95 ms | +100.7% |
| entities-integrated.extreme/compose/cold | 82.28 ms | 108.52 ms | +19.2% |
| entities-integrated.extreme/compose/counts | 294.26 ms | 294.26 ms | +45.5% |
| entities-integrated.extreme/compose/settle | 2.1 µs | 3.0 µs | +16.7% |
| entities-integrated.extreme/compose/steady | 80.75 ms | 106.85 ms | +45.0% |
| entities-integrated.extreme/compose/teardown | 53.38 ms | 55.38 ms | +32.6% |
| entities-integrated.extreme/memory/mounted | 45340 KiB | 45340 KiB | +1.6% |
| entities-integrated.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entities-integrated.extreme/plain/burst | 6.10 ms | 8.66 ms | +76.3% |
| entities-integrated.extreme/plain/cold | 17.28 ms | 38.35 ms | -0.8% |
| entities-integrated.extreme/plain/settle | 1.7 µs | 1.9 µs | +28.2% |
| entities-integrated.extreme/plain/steady | 20.42 ms | 26.45 ms | +23.3% |
| entities-integrated.extreme/plain/teardown | 21.25 ms | 23.65 ms | +17.9% |
| entities-integrated.large/compose/burst | 5.76 ms | 10.27 ms | -40.7% |
| entities-integrated.large/compose/cold | 34.79 ms | 46.69 ms | -6.6% |
| entities-integrated.large/compose/counts | 116.73 ms | 116.73 ms | -33.6% |
| entities-integrated.large/compose/settle | 1.7 µs | 2.1 µs | -11.1% |
| entities-integrated.large/compose/steady | 32.65 ms | 66.27 ms | -38.7% |
| entities-integrated.large/compose/teardown | 13.38 ms | 17.88 ms | -23.1% |
| entities-integrated.large/memory/mounted | 18699 KiB | 18699 KiB | +1.8% |
| entities-integrated.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.large/plain/burst | 2.05 ms | 3.14 ms | -35.6% |
| entities-integrated.large/plain/cold | 10.18 ms | 17.52 ms | -8.1% |
| entities-integrated.large/plain/settle | 1.2 µs | 9.4 µs | -11.8% |
| entities-integrated.large/plain/steady | 10.14 ms | 18.84 ms | -25.4% |
| entities-integrated.large/plain/teardown | 5.68 ms | 6.02 ms | -3.3% |
| entities-integrated.medium/compose/burst | 5.63 ms | 7.93 ms | -0.4% |
| entities-integrated.medium/compose/cold | 16.38 ms | 29.31 ms | -0.7% |
| entities-integrated.medium/compose/counts | 76.74 ms | 76.74 ms | +0.7% |
| entities-integrated.medium/compose/settle | 1.2 µs | 1.7 µs | -10.2% |
| entities-integrated.medium/compose/steady | 26.72 ms | 32.48 ms | -0.4% |
| entities-integrated.medium/compose/teardown | 6.32 ms | 7.11 ms | +1.4% |
| entities-integrated.medium/memory/mounted | 10113 KiB | 10113 KiB | +1.3% |
| entities-integrated.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.medium/plain/burst | 1.79 ms | 4.02 ms | -0.1% |
| entities-integrated.medium/plain/cold | 6.53 ms | 13.66 ms | +6.6% |
| entities-integrated.medium/plain/settle | 0.8 µs | 1.3 µs | -9.3% |
| entities-integrated.medium/plain/steady | 7.56 ms | 10.57 ms | -19.1% |
| entities-integrated.medium/plain/teardown | 1.89 ms | 3.10 ms | -13.3% |
| entities-relevance-saturated.extreme/compose/burst | 64.69 ms | 84.58 ms | -7.3% |
| entities-relevance-saturated.extreme/compose/cold | 20.14 ms | 41.99 ms | -12.6% |
| entities-relevance-saturated.extreme/compose/counts | 155.51 ms | 155.51 ms | -27.2% |
| entities-relevance-saturated.extreme/compose/settle | 2.1 µs | 2.9 µs | -7.3% |
| entities-relevance-saturated.extreme/compose/steady | 41.68 ms | 52.47 ms | +0.3% |
| entities-relevance-saturated.extreme/compose/teardown | 10.85 ms | 12.03 ms | -13.1% |
| entities-relevance-saturated.extreme/memory/mounted | 13484 KiB | 13484 KiB | +0.8% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.extreme/plain/burst | 14.88 ms | 22.48 ms | -8.4% |
| entities-relevance-saturated.extreme/plain/cold | 5.90 ms | 15.90 ms | -24.6% |
| entities-relevance-saturated.extreme/plain/settle | 1.9 µs | 2.7 µs | -21.2% |
| entities-relevance-saturated.extreme/plain/steady | 82.47 ms | 103.33 ms | +10.3% |
| entities-relevance-saturated.extreme/plain/teardown | 1.97 ms | 3.22 ms | -41.8% |
| entities-relevance-saturated.large/compose/burst | 21.21 ms | 29.90 ms | -9.6% |
| entities-relevance-saturated.large/compose/cold | 7.71 ms | 17.44 ms | -14.6% |
| entities-relevance-saturated.large/compose/counts | 68.83 ms | 68.83 ms | -12.2% |
| entities-relevance-saturated.large/compose/settle | 1.5 µs | 1.8 µs | -9.2% |
| entities-relevance-saturated.large/compose/steady | 12.71 ms | 19.37 ms | -5.8% |
| entities-relevance-saturated.large/compose/teardown | 2.45 ms | 2.87 ms | -15.5% |
| entities-relevance-saturated.large/memory/mounted | 5410 KiB | 5410 KiB | +1.0% |
| entities-relevance-saturated.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.large/plain/burst | 5.52 ms | 10.90 ms | -17.8% |
| entities-relevance-saturated.large/plain/cold | 2.94 ms | 7.62 ms | -7.3% |
| entities-relevance-saturated.large/plain/settle | 1.4 µs | 1.6 µs | +26.2% |
| entities-relevance-saturated.large/plain/steady | 22.62 ms | 29.79 ms | -19.9% |
| entities-relevance-saturated.large/plain/teardown | 853.1 µs | 1.19 ms | -9.9% |
| entities-relevance-saturated.medium/compose/burst | 9.62 ms | 16.33 ms | +40.7% |
| entities-relevance-saturated.medium/compose/cold | 5.48 ms | 8.91 ms | +103.9% |
| entities-relevance-saturated.medium/compose/counts | 27.77 ms | 27.77 ms | +38.9% |
| entities-relevance-saturated.medium/compose/settle | 1.0 µs | 1.4 µs | +29.8% |
| entities-relevance-saturated.medium/compose/steady | 7.08 ms | 11.04 ms | +54.2% |
| entities-relevance-saturated.medium/compose/teardown | 944.9 µs | 1.51 ms | +48.1% |
| entities-relevance-saturated.medium/memory/mounted | 2699 KiB | 2699 KiB | +1.0% |
| entities-relevance-saturated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.medium/plain/burst | 2.21 ms | 4.42 ms | +51.0% |
| entities-relevance-saturated.medium/plain/cold | 2.00 ms | 3.12 ms | +47.9% |
| entities-relevance-saturated.medium/plain/settle | 0.9 µs | 1.8 µs | +66.2% |
| entities-relevance-saturated.medium/plain/steady | 13.30 ms | 20.00 ms | +40.1% |
| entities-relevance-saturated.medium/plain/teardown | 299.4 µs | 494.9 µs | +18.0% |
| entities-relevance-sweep.extreme/compose/burst | 117.84 ms | 153.20 ms | +74.1% |
| entities-relevance-sweep.extreme/compose/cold | 23.81 ms | 55.62 ms | +1.5% |
| entities-relevance-sweep.extreme/compose/counts | 303.29 ms | 303.29 ms | +39.4% |
| entities-relevance-sweep.extreme/compose/settle | 2.0 µs | 2.6 µs | -7.6% |
| entities-relevance-sweep.extreme/compose/steady | 90.83 ms | 134.00 ms | +19.8% |
| entities-relevance-sweep.extreme/compose/teardown | 11.90 ms | 12.83 ms | +18.9% |
| entities-relevance-sweep.extreme/memory/mounted | 13770 KiB | 13770 KiB | +1.0% |
| entities-relevance-sweep.extreme/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| entities-relevance-sweep.extreme/plain/burst | 26.89 ms | 59.96 ms | +75.3% |
| entities-relevance-sweep.extreme/plain/cold | 8.74 ms | 25.11 ms | -10.8% |
| entities-relevance-sweep.extreme/plain/settle | 1.9 µs | 2.7 µs | +11.9% |
| entities-relevance-sweep.extreme/plain/steady | 23.99 ms | 37.20 ms | +23.7% |
| entities-relevance-sweep.extreme/plain/teardown | 3.75 ms | 6.31 ms | +5.4% |
| entities-relevance-sweep.large/compose/burst | 37.79 ms | 42.45 ms | -13.0% |
| entities-relevance-sweep.large/compose/cold | 10.17 ms | 20.36 ms | -3.8% |
| entities-relevance-sweep.large/compose/counts | 103.25 ms | 103.25 ms | -13.3% |
| entities-relevance-sweep.large/compose/settle | 2.0 µs | 2.4 µs | -5.1% |
| entities-relevance-sweep.large/compose/steady | 36.10 ms | 48.44 ms | -7.3% |
| entities-relevance-sweep.large/compose/teardown | 2.98 ms | 3.36 ms | -8.6% |
| entities-relevance-sweep.large/memory/mounted | 5531 KiB | 5531 KiB | +1.1% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.large/plain/burst | 6.69 ms | 12.56 ms | -26.2% |
| entities-relevance-sweep.large/plain/cold | 2.82 ms | 9.55 ms | -20.7% |
| entities-relevance-sweep.large/plain/settle | 1.5 µs | 1.7 µs | -21.1% |
| entities-relevance-sweep.large/plain/steady | 7.48 ms | 10.68 ms | -28.2% |
| entities-relevance-sweep.large/plain/teardown | 701.3 µs | 1.26 ms | -44.2% |
| entities-relevance-sweep.medium/compose/burst | 17.16 ms | 25.66 ms | +40.6% |
| entities-relevance-sweep.medium/compose/cold | 5.11 ms | 7.11 ms | +58.0% |
| entities-relevance-sweep.medium/compose/counts | 56.12 ms | 56.12 ms | +34.7% |
| entities-relevance-sweep.medium/compose/settle | 1.6 µs | 2.0 µs | +35.8% |
| entities-relevance-sweep.medium/compose/steady | 16.03 ms | 21.44 ms | +38.2% |
| entities-relevance-sweep.medium/compose/teardown | 1.07 ms | 1.40 ms | +17.3% |
| entities-relevance-sweep.medium/memory/mounted | 2773 KiB | 2773 KiB | +1.3% |
| entities-relevance-sweep.medium/memory/teardown | 9 KiB | 9 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 3.43 ms | 7.29 ms | +22.1% |
| entities-relevance-sweep.medium/plain/cold | 1.24 ms | 5.14 ms | -4.2% |
| entities-relevance-sweep.medium/plain/settle | 1.2 µs | 1.6 µs | +94.3% |
| entities-relevance-sweep.medium/plain/steady | 4.60 ms | 8.47 ms | +62.8% |
| entities-relevance-sweep.medium/plain/teardown | 326.5 µs | 658.9 µs | +5.6% |
| entity-labels-sparse.extreme/compose/burst | 21.21 ms | 28.07 ms | -27.2% |
| entity-labels-sparse.extreme/compose/cold | 18.52 ms | 28.38 ms | -34.3% |
| entity-labels-sparse.extreme/compose/counts | 78.27 ms | 78.27 ms | -24.9% |
| entity-labels-sparse.extreme/compose/settle | 1.9 µs | 2.6 µs | +5.6% |
| entity-labels-sparse.extreme/compose/steady | 2.59 ms | 3.03 ms | -35.6% |
| entity-labels-sparse.extreme/compose/teardown | 9.99 ms | 11.27 ms | -22.7% |
| entity-labels-sparse.extreme/memory/mounted | 12715 KiB | 12715 KiB | +1.5% |
| entity-labels-sparse.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entity-labels-sparse.extreme/plain/burst | 6.50 ms | 8.85 ms | -35.1% |
| entity-labels-sparse.extreme/plain/cold | 7.81 ms | 11.47 ms | -15.0% |
| entity-labels-sparse.extreme/plain/settle | 1.0 µs | 1.5 µs | -19.1% |
| entity-labels-sparse.extreme/plain/steady | 703.3 µs | 790.8 µs | -23.7% |
| entity-labels-sparse.extreme/plain/teardown | 4.89 ms | 5.64 ms | -21.5% |
| entity-labels-sparse.large/compose/burst | 9.35 ms | 12.74 ms | -32.3% |
| entity-labels-sparse.large/compose/cold | 8.13 ms | 13.20 ms | -18.7% |
| entity-labels-sparse.large/compose/counts | 29.59 ms | 29.59 ms | -27.5% |
| entity-labels-sparse.large/compose/settle | 1.2 µs | 1.9 µs | -14.7% |
| entity-labels-sparse.large/compose/steady | 1.14 ms | 1.21 ms | -42.6% |
| entity-labels-sparse.large/compose/teardown | 3.36 ms | 4.45 ms | -26.6% |
| entity-labels-sparse.large/memory/mounted | 6593 KiB | 6593 KiB | +1.5% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.large/plain/burst | 2.63 ms | 4.16 ms | -32.2% |
| entity-labels-sparse.large/plain/cold | 3.25 ms | 6.81 ms | -26.4% |
| entity-labels-sparse.large/plain/settle | 0.7 µs | 0.8 µs | -6.7% |
| entity-labels-sparse.large/plain/steady | 299.4 µs | 368.7 µs | -33.3% |
| entity-labels-sparse.large/plain/teardown | 1.43 ms | 1.68 ms | -17.1% |
| entity-labels-sparse.medium/compose/burst | 4.56 ms | 7.42 ms | +9.0% |
| entity-labels-sparse.medium/compose/cold | 3.44 ms | 5.82 ms | -23.5% |
| entity-labels-sparse.medium/compose/counts | 15.07 ms | 15.07 ms | -4.4% |
| entity-labels-sparse.medium/compose/settle | 0.7 µs | 0.9 µs | -37.5% |
| entity-labels-sparse.medium/compose/steady | 716.3 µs | 747.1 µs | -13.2% |
| entity-labels-sparse.medium/compose/teardown | 1.17 ms | 1.60 ms | -10.1% |
| entity-labels-sparse.medium/memory/mounted | 2911 KiB | 2911 KiB | +1.2% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.medium/plain/burst | 1.15 ms | 1.98 ms | -10.1% |
| entity-labels-sparse.medium/plain/cold | 1.20 ms | 3.85 ms | -39.4% |
| entity-labels-sparse.medium/plain/settle | 0.6 µs | 2.4 µs | -45.0% |
| entity-labels-sparse.medium/plain/steady | 161.3 µs | 176.5 µs | -22.2% |
| entity-labels-sparse.medium/plain/teardown | 403.4 µs | 510.2 µs | -22.2% |
| entity-labels.extreme/compose/burst | 26.94 ms | 34.17 ms | +55.6% |
| entity-labels.extreme/compose/cold | 21.68 ms | 32.46 ms | +21.5% |
| entity-labels.extreme/compose/counts | 90.28 ms | 90.28 ms | +16.3% |
| entity-labels.extreme/compose/settle | 2.2 µs | 2.7 µs | +32.8% |
| entity-labels.extreme/compose/steady | 15.27 ms | 20.94 ms | +1.4% |
| entity-labels.extreme/compose/teardown | 12.03 ms | 13.24 ms | +34.0% |
| entity-labels.extreme/memory/mounted | 13419 KiB | 13419 KiB | +1.5% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.extreme/plain/burst | 6.09 ms | 8.80 ms | +16.7% |
| entity-labels.extreme/plain/cold | 7.03 ms | 8.92 ms | +40.1% |
| entity-labels.extreme/plain/settle | 1.4 µs | 1.6 µs | +86.2% |
| entity-labels.extreme/plain/steady | 784.9 µs | 1.06 ms | +59.9% |
| entity-labels.extreme/plain/teardown | 5.02 ms | 5.39 ms | +32.8% |
| entity-labels.large/compose/burst | 11.31 ms | 14.12 ms | -28.5% |
| entity-labels.large/compose/cold | 9.99 ms | 13.67 ms | -25.1% |
| entity-labels.large/compose/counts | 48.27 ms | 48.27 ms | -26.5% |
| entity-labels.large/compose/settle | 1.8 µs | 9.9 µs | +69.4% |
| entity-labels.large/compose/steady | 6.58 ms | 10.38 ms | -59.4% |
| entity-labels.large/compose/teardown | 4.22 ms | 4.90 ms | -9.5% |
| entity-labels.large/memory/mounted | 6960 KiB | 6960 KiB | +1.2% |
| entity-labels.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entity-labels.large/plain/burst | 2.99 ms | 5.17 ms | -40.8% |
| entity-labels.large/plain/cold | 3.76 ms | 7.15 ms | +15.3% |
| entity-labels.large/plain/settle | 0.8 µs | 1.2 µs | +1.3% |
| entity-labels.large/plain/steady | 288.3 µs | 356.7 µs | -35.5% |
| entity-labels.large/plain/teardown | 1.30 ms | 1.75 ms | -32.1% |
| entity-labels.medium/compose/burst | 3.90 ms | 5.53 ms | +13.5% |
| entity-labels.medium/compose/cold | 3.82 ms | 5.31 ms | +20.1% |
| entity-labels.medium/compose/counts | 17.12 ms | 17.12 ms | +26.0% |
| entity-labels.medium/compose/settle | 1.0 µs | 1.4 µs | +28.7% |
| entity-labels.medium/compose/steady | 3.13 ms | 3.96 ms | -5.6% |
| entity-labels.medium/compose/teardown | 1.23 ms | 1.92 ms | +8.6% |
| entity-labels.medium/memory/mounted | 3078 KiB | 3078 KiB | +0.9% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.medium/plain/burst | 1.03 ms | 1.87 ms | -9.4% |
| entity-labels.medium/plain/cold | 1.56 ms | 3.33 ms | +14.1% |
| entity-labels.medium/plain/settle | 0.9 µs | 1.1 µs | +96.4% |
| entity-labels.medium/plain/steady | 151.4 µs | 183.8 µs | +21.3% |
| entity-labels.medium/plain/teardown | 445.9 µs | 592.9 µs | +40.5% |
| events/compose | 8.98 ms | 9.48 ms | -22.6% |
| events/memory/mounted | 0 KiB | 0 KiB | — |
| events/memory/teardown | 1 KiB | 1 KiB | — |
| events/plain | 8.06 ms | 10.45 ms | -16.9% |
| inspector.extreme/compose/burst | 5.64 ms | 6.77 ms | -19.7% |
| inspector.extreme/compose/cold | 12.86 ms | 17.71 ms | -23.2% |
| inspector.extreme/compose/counts | 25.70 ms | 25.70 ms | -19.5% |
| inspector.extreme/compose/settle | 1.3 µs | 1.7 µs | -8.4% |
| inspector.extreme/compose/steady | 171.7 µs | 191.6 µs | -16.2% |
| inspector.extreme/compose/teardown | 2.07 ms | 2.80 ms | -17.8% |
| inspector.extreme/memory/mounted | 18663 KiB | 18663 KiB | +0.8% |
| inspector.extreme/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| inspector.extreme/plain/burst | 1.02 ms | 1.20 ms | -28.8% |
| inspector.extreme/plain/cold | 5.45 ms | 8.99 ms | -21.3% |
| inspector.extreme/plain/settle | 1.0 µs | 1.2 µs | +16.9% |
| inspector.extreme/plain/steady | 70.7 µs | 98.7 µs | -5.9% |
| inspector.extreme/plain/teardown | 4.52 ms | 5.36 ms | -10.8% |
| inspector.large/compose/burst | 3.20 ms | 3.49 ms | +58.0% |
| inspector.large/compose/cold | 7.17 ms | 10.08 ms | +85.3% |
| inspector.large/compose/counts | 13.28 ms | 13.28 ms | +66.3% |
| inspector.large/compose/settle | 0.7 µs | 1.0 µs | +43.4% |
| inspector.large/compose/steady | 190.9 µs | 211.5 µs | +75.7% |
| inspector.large/compose/teardown | 942.6 µs | 1.27 ms | +66.1% |
| inspector.large/memory/mounted | 6660 KiB | 6660 KiB | +1.2% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 539.3 µs | 599.0 µs | +49.7% |
| inspector.large/plain/cold | 2.94 ms | 4.86 ms | +81.9% |
| inspector.large/plain/settle | 0.5 µs | 0.6 µs | +35.2% |
| inspector.large/plain/steady | 51.0 µs | 59.6 µs | +41.0% |
| inspector.large/plain/teardown | 1.31 ms | 1.42 ms | +17.3% |
| inspector.medium/compose/burst | 1.15 ms | 1.24 ms | +5.7% |
| inspector.medium/compose/cold | 2.04 ms | 3.17 ms | -12.3% |
| inspector.medium/compose/counts | 3.90 ms | 3.90 ms | -27.1% |
| inspector.medium/compose/settle | 0.5 µs | 1.4 µs | -25.3% |
| inspector.medium/compose/steady | 168.0 µs | 189.7 µs | -2.9% |
| inspector.medium/compose/teardown | 335.0 µs | 494.2 µs | -19.9% |
| inspector.medium/memory/mounted | 1915 KiB | 1915 KiB | +1.8% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 183.8 µs | 250.3 µs | -18.6% |
| inspector.medium/plain/cold | 1.06 ms | 2.39 ms | -5.8% |
| inspector.medium/plain/settle | 0.3 µs | 0.6 µs | -39.9% |
| inspector.medium/plain/steady | 46.9 µs | 54.2 µs | -17.2% |
| inspector.medium/plain/teardown | 276.5 µs | 324.5 µs | -26.8% |
| keyed-append/compose | 677.4 µs | 896.6 µs | -45.3% |
| keyed-append/memory/mounted | 2312 KiB | 2312 KiB | +2.4% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-append/plain | 951.9 µs | 1.34 ms | -38.2% |
| keyed-insert/compose | 1.97 ms | 2.50 ms | -6.0% |
| keyed-insert/memory/mounted | 2312 KiB | 2312 KiB | +2.8% |
| keyed-insert/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-insert/plain | 1.29 ms | 1.60 ms | -18.0% |
| keyed-prepend/compose | 2.46 ms | 2.81 ms | -23.4% |
| keyed-prepend/memory/mounted | 2312 KiB | 2312 KiB | +3.2% |
| keyed-prepend/memory/teardown | 8 KiB | 8 KiB | — |
| keyed-prepend/plain | 1.28 ms | 1.75 ms | -23.2% |
| keyed-remove/compose | 1.93 ms | 2.42 ms | +65.6% |
| keyed-remove/memory/mounted | 2309 KiB | 2309 KiB | +2.5% |
| keyed-remove/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-remove/plain | 1.36 ms | 1.65 ms | +48.2% |
| keyed-replace/compose | 40.94 ms | 68.66 ms | -28.4% |
| keyed-replace/memory/mounted | 2364 KiB | 2364 KiB | +2.4% |
| keyed-replace/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| keyed-replace/plain | 20.83 ms | 28.60 ms | -29.5% |
| keyed-reverse/compose | 2.56 ms | 3.78 ms | +4.9% |
| keyed-reverse/memory/mounted | 2324 KiB | 2324 KiB | +3.2% |
| keyed-reverse/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-reverse/plain | 1.08 ms | 1.16 ms | -1.0% |
| keyed-rotate/compose | 1.64 ms | 1.74 ms | -51.4% |
| keyed-rotate/memory/mounted | 2324 KiB | 2324 KiB | +3.1% |
| keyed-rotate/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-rotate/plain | 857.7 µs | 879.1 µs | -38.7% |
| keyed-shuffle/compose | 2.52 ms | 2.58 ms | +12.8% |
| keyed-shuffle/memory/mounted | 2324 KiB | 2324 KiB | +3.2% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.11 ms | 1.21 ms | -16.4% |
| mount-cycles/compose | 17.49 ms | 23.07 ms | -26.6% |
| mount-cycles/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | — |
| mount-cycles/plain | 12.59 ms | 15.62 ms | -33.5% |
| mount-dispose/compose | 6.71 ms | 10.62 ms | +39.3% |
| mount-dispose/memory/mounted | 2 KiB | 2 KiB | +100.0% |
| mount-dispose/memory/teardown | 9 KiB | 9 KiB | — |
| mount-dispose/plain | 6.03 ms | 8.09 ms | +51.3% |
| ordered-window-scroll/compose | 212.7 µs | 234.7 µs | +65.3% |
| ordered-window-scroll/memory/mounted | 1172 KiB | 1172 KiB | -0.6% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/compose | 7.36 ms | 9.13 ms | -13.1% |
| projection-keyed-append-500/memory/mounted | 3418 KiB | 3418 KiB | +1.7% |
| projection-keyed-append-500/memory/teardown | 8 KiB | 8 KiB | — |
| projection-keyed-append-500/plain | 1.89 ms | 2.47 ms | -27.1% |
| projection-observe-100/compose | 1.27 ms | 1.75 ms | +86.6% |
| projection-observe-100/memory/mounted | 66 KiB | 66 KiB | -10.8% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 911.5 µs | 1.03 ms | +23.0% |
| projection-selection-500/memory/mounted | 4396 KiB | 4396 KiB | +1.5% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/plain | 125.1 µs | 141.3 µs | +19.2% |
| scene-2d.extreme/compose/burst | 20.74 ms | 30.46 ms | +25.7% |
| scene-2d.extreme/compose/cold | 7.20 ms | 15.41 ms | +27.4% |
| scene-2d.extreme/compose/counts | 161.61 ms | 161.61 ms | +38.1% |
| scene-2d.extreme/compose/settle | 2.1 µs | 10.3 µs | +47.2% |
| scene-2d.extreme/compose/steady | 63.56 ms | 72.92 ms | +29.3% |
| scene-2d.extreme/compose/teardown | 978.6 µs | 1.16 ms | +37.3% |
| scene-2d.extreme/memory/mounted | 10246 KiB | 10246 KiB | +0.8% |
| scene-2d.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| scene-2d.extreme/plain/burst | 6.23 ms | 16.13 ms | +16.9% |
| scene-2d.extreme/plain/cold | 1.12 ms | 2.13 ms | +11.8% |
| scene-2d.extreme/plain/settle | 2.0 µs | 2.6 µs | +257.5% |
| scene-2d.extreme/plain/steady | 33.52 ms | 37.18 ms | +16.3% |
| scene-2d.extreme/plain/teardown | 501.5 µs | 739.6 µs | +39.6% |
| scene-2d.large/compose/burst | 25.93 ms | 30.86 ms | +44.5% |
| scene-2d.large/compose/cold | 5.58 ms | 12.68 ms | +73.7% |
| scene-2d.large/compose/counts | 161.54 ms | 161.54 ms | +61.6% |
| scene-2d.large/compose/settle | 1.3 µs | 1.6 µs | -10.5% |
| scene-2d.large/compose/steady | 73.82 ms | 79.55 ms | +54.8% |
| scene-2d.large/compose/teardown | 959.0 µs | 1.77 ms | +36.8% |
| scene-2d.large/memory/mounted | 4269 KiB | 4269 KiB | +1.4% |
| scene-2d.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.large/plain/burst | 9.05 ms | 11.37 ms | +82.4% |
| scene-2d.large/plain/cold | 1.29 ms | 2.31 ms | +5.0% |
| scene-2d.large/plain/settle | 1.1 µs | 1.5 µs | +55.6% |
| scene-2d.large/plain/steady | 42.27 ms | 45.90 ms | +40.5% |
| scene-2d.large/plain/teardown | 423.1 µs | 489.0 µs | +34.3% |
| scene-2d.medium/compose/burst | 16.44 ms | 19.81 ms | +9.6% |
| scene-2d.medium/compose/cold | 2.64 ms | 5.42 ms | +12.9% |
| scene-2d.medium/compose/counts | 103.86 ms | 103.86 ms | +25.5% |
| scene-2d.medium/compose/settle | 1.7 µs | 14.5 µs | +26.4% |
| scene-2d.medium/compose/steady | 42.73 ms | 46.60 ms | +17.6% |
| scene-2d.medium/compose/teardown | 808.0 µs | 1.30 ms | +10.5% |
| scene-2d.medium/memory/mounted | 2347 KiB | 2347 KiB | +1.6% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 4.02 ms | 5.21 ms | +2.9% |
| scene-2d.medium/plain/cold | 1.62 ms | 1.91 ms | +86.0% |
| scene-2d.medium/plain/settle | 1.2 µs | 1.7 µs | +34.1% |
| scene-2d.medium/plain/steady | 26.95 ms | 29.98 ms | +15.5% |
| scene-2d.medium/plain/teardown | 383.7 µs | 571.6 µs | +37.8% |
| scene-3d/compose | 4.96 ms | 5.80 ms | +8.2% |
| scene-3d/memory/mounted | 1341 KiB | 1341 KiB | -0.7% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | — |
| scene-3d/plain | 2.53 ms | 3.18 ms | +37.2% |
| session-cycle.extreme/compose/burst | 127.67 ms | 160.53 ms | +77.7% |
| session-cycle.extreme/compose/cold | 3.4 µs | 5.4 µs | -27.2% |
| session-cycle.extreme/compose/counts | 302.64 ms | 302.64 ms | +19.1% |
| session-cycle.extreme/compose/settle | 2.3 µs | 3.5 µs | -1.5% |
| session-cycle.extreme/compose/steady | 126.03 ms | 228.16 ms | -20.1% |
| session-cycle.extreme/compose/teardown | 1.9 µs | 2.7 µs | -12.3% |
| session-cycle.extreme/memory/mounted | 10 KiB | 10 KiB | -99.5% |
| session-cycle.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.extreme/plain/burst | 102.54 ms | 123.19 ms | -2.2% |
| session-cycle.extreme/plain/cold | 4.7 µs | 8.5 µs | +2.8% |
| session-cycle.extreme/plain/settle | 2.7 µs | 3.1 µs | +9.8% |
| session-cycle.extreme/plain/steady | 165.35 ms | 201.72 ms | +11.5% |
| session-cycle.extreme/plain/teardown | 2.5 µs | 2.8 µs | -6.1% |
| session-cycle.large/compose/burst | 41.43 ms | 55.53 ms | +12.4% |
| session-cycle.large/compose/cold | 4.3 µs | 6.0 µs | +6.2% |
| session-cycle.large/compose/counts | 95.82 ms | 95.82 ms | +25.1% |
| session-cycle.large/compose/settle | 2.2 µs | 3.1 µs | +15.3% |
| session-cycle.large/compose/steady | 54.64 ms | 74.28 ms | +24.1% |
| session-cycle.large/compose/teardown | 2.4 µs | 3.6 µs | +4.5% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.large/memory/teardown | 9 KiB | 9 KiB | — |
| session-cycle.large/plain/burst | 34.30 ms | 45.67 ms | +2.9% |
| session-cycle.large/plain/cold | 3.5 µs | 4.5 µs | -9.1% |
| session-cycle.large/plain/settle | 2.0 µs | 3.3 µs | +3.8% |
| session-cycle.large/plain/steady | 53.79 ms | 67.33 ms | +10.2% |
| session-cycle.large/plain/teardown | 1.8 µs | 1.9 µs | -4.0% |
| session-cycle.medium/compose/burst | 13.67 ms | 17.23 ms | +79.6% |
| session-cycle.medium/compose/cold | 3.0 µs | 3.4 µs | +21.1% |
| session-cycle.medium/compose/counts | 32.16 ms | 32.16 ms | +44.9% |
| session-cycle.medium/compose/settle | 1.3 µs | 1.9 µs | +22.5% |
| session-cycle.medium/compose/steady | 17.99 ms | 29.49 ms | +30.8% |
| session-cycle.medium/compose/teardown | 1.3 µs | 1.6 µs | +14.6% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | — |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/plain/burst | 10.71 ms | 16.91 ms | +70.2% |
| session-cycle.medium/plain/cold | 2.6 µs | 3.9 µs | -3.0% |
| session-cycle.medium/plain/settle | 1.2 µs | 3.3 µs | -0.8% |
| session-cycle.medium/plain/steady | 13.26 ms | 24.07 ms | +1.3% |
| session-cycle.medium/plain/teardown | 1.1 µs | 1.5 µs | -2.7% |
| spatial-scene.extreme/compose/burst | 117.59 ms | 170.08 ms | -11.2% |
| spatial-scene.extreme/compose/cold | 9.74 ms | 15.21 ms | -21.4% |
| spatial-scene.extreme/compose/counts | 199.90 ms | 199.90 ms | -17.0% |
| spatial-scene.extreme/compose/settle | 2.4 µs | 3.2 µs | +21.7% |
| spatial-scene.extreme/compose/steady | 37.74 ms | 49.35 ms | -32.6% |
| spatial-scene.extreme/compose/teardown | 4.34 ms | 5.50 ms | +13.4% |
| spatial-scene.extreme/memory/mounted | 8083 KiB | 8083 KiB | +10.8% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.extreme/plain/burst | 41.82 ms | 60.09 ms | -24.3% |
| spatial-scene.extreme/plain/cold | 3.03 ms | 7.86 ms | -22.0% |
| spatial-scene.extreme/plain/settle | 2.8 µs | 3.3 µs | +25.6% |
| spatial-scene.extreme/plain/steady | 54.00 ms | 60.94 ms | -34.1% |
| spatial-scene.extreme/plain/teardown | 1.79 ms | 3.07 ms | +8.7% |
| spatial-scene.large/compose/burst | 29.23 ms | 33.08 ms | +41.3% |
| spatial-scene.large/compose/cold | 2.71 ms | 5.91 ms | +20.9% |
| spatial-scene.large/compose/counts | 53.28 ms | 53.28 ms | +37.5% |
| spatial-scene.large/compose/settle | 1.0 µs | 1.3 µs | -10.9% |
| spatial-scene.large/compose/steady | 14.13 ms | 15.49 ms | +37.7% |
| spatial-scene.large/compose/teardown | 689.6 µs | 811.1 µs | +45.1% |
| spatial-scene.large/memory/mounted | 1847 KiB | 1847 KiB | -0.8% |
| spatial-scene.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.large/plain/burst | 9.95 ms | 12.70 ms | +39.1% |
| spatial-scene.large/plain/cold | 962.8 µs | 1.63 ms | +39.7% |
| spatial-scene.large/plain/settle | 1.0 µs | 1.3 µs | +25.1% |
| spatial-scene.large/plain/steady | 18.49 ms | 21.97 ms | +32.8% |
| spatial-scene.large/plain/teardown | 232.3 µs | 326.1 µs | +22.8% |
| spatial-scene.medium/compose/burst | 11.03 ms | 16.75 ms | +13.3% |
| spatial-scene.medium/compose/cold | 1.12 ms | 1.99 ms | +18.4% |
| spatial-scene.medium/compose/counts | 27.06 ms | 27.06 ms | +5.0% |
| spatial-scene.medium/compose/settle | 1.5 µs | 2.1 µs | +79.0% |
| spatial-scene.medium/compose/steady | 7.32 ms | 8.67 ms | +3.2% |
| spatial-scene.medium/compose/teardown | 291.9 µs | 377.2 µs | +21.8% |
| spatial-scene.medium/memory/mounted | 748 KiB | 748 KiB | +2.3% |
| spatial-scene.medium/memory/teardown | 8 KiB | 8 KiB | — |
| spatial-scene.medium/plain/burst | 4.86 ms | 7.61 ms | +34.2% |
| spatial-scene.medium/plain/cold | 425.9 µs | 926.7 µs | +29.8% |
| spatial-scene.medium/plain/settle | 2.0 µs | 2.7 µs | +185.7% |
| spatial-scene.medium/plain/steady | 7.29 ms | 10.24 ms | +2.6% |
| spatial-scene.medium/plain/teardown | 102.4 µs | 162.4 µs | +34.4% |
| status-panel/compose | 271.3 µs | 391.5 µs | -47.9% |
| status-panel/memory/mounted | 50 KiB | 50 KiB | -2.0% |
| status-panel/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| status-panel/plain | 167.3 µs | 358.9 µs | -22.4% |
| unwind/compose | 3.48 ms | 4.54 ms | +28.0% |
| unwind/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| unwind/memory/teardown | 0 KiB | 0 KiB | — |
| unwind/plain | 2.56 ms | 2.73 ms | +46.4% |
| update-batched/compose | 1.71 ms | 1.74 ms | +28.9% |
| update-batched/memory/mounted | 2045 KiB | 2045 KiB | +3.2% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 591.7 µs | 751.7 µs | +28.3% |
| update-fanout/compose | 1.30 ms | 1.35 ms | -4.6% |
| update-fanout/memory/mounted | 1966 KiB | 1966 KiB | +3.3% |
| update-fanout/memory/teardown | 8 KiB | 8 KiB | — |
| update-fanout/plain | 664.9 µs | 705.2 µs | -14.9% |
| update-leaf/compose | 33.6 µs | 48.2 µs | -4.6% |
| update-leaf/memory/mounted | 3018 KiB | 3018 KiB | +2.1% |
| update-leaf/memory/teardown | 1 KiB | 1 KiB | — |
| update-leaf/plain | 15.0 µs | 18.3 µs | +3.0% |
| update-repeated/compose | 173.0 µs | 188.6 µs | +20.9% |
| update-repeated/memory/mounted | 15 KiB | 15 KiB | -40.0% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-repeated/plain | 28.0 µs | 28.3 µs | +48.7% |
| virtual-filtered-list.extreme/compose/burst | 681.64 ms | 716.07 ms | -9.2% |
| virtual-filtered-list.extreme/compose/cold | 403.30 ms | 426.51 ms | -11.7% |
| virtual-filtered-list.extreme/compose/counts | 1110.60 ms | 1110.60 ms | -12.3% |
| virtual-filtered-list.extreme/compose/settle | 2.5 µs | 3.4 µs | -10.1% |
| virtual-filtered-list.extreme/compose/steady | 9.59 ms | 13.92 ms | -11.2% |
| virtual-filtered-list.extreme/compose/teardown | 636.3 µs | 780.3 µs | -2.5% |
| virtual-filtered-list.extreme/memory/mounted | 29051 KiB | 29051 KiB | -0.2% |
| virtual-filtered-list.extreme/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| virtual-filtered-list.extreme/plain/burst | 621.73 ms | 707.41 ms | -11.9% |
| virtual-filtered-list.extreme/plain/cold | 387.75 ms | 409.76 ms | -12.9% |
| virtual-filtered-list.extreme/plain/settle | 2.6 µs | 3.1 µs | -13.1% |
| virtual-filtered-list.extreme/plain/steady | 8.78 ms | 11.15 ms | -14.1% |
| virtual-filtered-list.extreme/plain/teardown | 170.7 µs | 593.7 µs | -14.8% |
| virtual-filtered-list.large/compose/burst | 87.88 ms | 89.65 ms | -12.7% |
| virtual-filtered-list.large/compose/cold | 50.04 ms | 53.92 ms | -15.2% |
| virtual-filtered-list.large/compose/counts | 154.48 ms | 154.48 ms | -11.5% |
| virtual-filtered-list.large/compose/settle | 1.8 µs | 2.4 µs | -9.5% |
| virtual-filtered-list.large/compose/steady | 9.06 ms | 14.15 ms | +8.1% |
| virtual-filtered-list.large/compose/teardown | 266.8 µs | 381.8 µs | -9.6% |
| virtual-filtered-list.large/memory/mounted | 6499 KiB | 6499 KiB | -0.3% |
| virtual-filtered-list.large/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| virtual-filtered-list.large/plain/burst | 76.99 ms | 79.59 ms | -13.7% |
| virtual-filtered-list.large/plain/cold | 48.08 ms | 52.12 ms | -12.5% |
| virtual-filtered-list.large/plain/settle | 1.6 µs | 2.7 µs | -30.8% |
| virtual-filtered-list.large/plain/steady | 4.80 ms | 6.18 ms | -26.4% |
| virtual-filtered-list.large/plain/teardown | 90.6 µs | 134.9 µs | +1.1% |
| virtual-filtered-list.medium/compose/burst | 19.12 ms | 21.97 ms | +36.8% |
| virtual-filtered-list.medium/compose/cold | 9.55 ms | 11.00 ms | +37.3% |
| virtual-filtered-list.medium/compose/counts | 43.40 ms | 43.40 ms | +35.8% |
| virtual-filtered-list.medium/compose/settle | 0.9 µs | 1.4 µs | +36.3% |
| virtual-filtered-list.medium/compose/steady | 7.77 ms | 11.16 ms | +30.5% |
| virtual-filtered-list.medium/compose/teardown | 182.5 µs | 203.7 µs | +42.3% |
| virtual-filtered-list.medium/memory/mounted | 1648 KiB | 1648 KiB | +0.2% |
| virtual-filtered-list.medium/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| virtual-filtered-list.medium/plain/burst | 14.57 ms | 16.31 ms | +34.9% |
| virtual-filtered-list.medium/plain/cold | 8.62 ms | 9.52 ms | +29.5% |
| virtual-filtered-list.medium/plain/settle | 0.9 µs | 1.4 µs | -0.0% |
| virtual-filtered-list.medium/plain/steady | 4.68 ms | 6.43 ms | +17.0% |
| virtual-filtered-list.medium/plain/teardown | 46.3 µs | 85.3 µs | +34.0% |

## Trends over the last 14 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 14
    line [7066.0, 5543.7, 7237.4, 5686.9, 7152.5, 3484.8, 3623.8, 7288.6, 7312.5, 3405.7, 4879.3, 3030.2, 4520.9, 4818.0]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [7973.4, 4469.2, 6372.6, 8329.1, 6486.0, 7140.4, 6879.3, 8330.4, 6229.4, 6159.7, 7299.4, 6932.4, 5603.2, 4757.5]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [10165.4, 9216.8, 9665.2, 9978.1, 9734.6, 9109.4, 10469.8, 10980.6, 7642.6, 9638.2, 10086.9, 10948.7, 9266.0, 7405.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [82802.3, 50581.5, 69828.4, 88769.8, 70657.9, 64308.9, 79705.4, 78322.2, 54706.9, 59019.2, 76029.7, 76426.4, 59193.3, 43164.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.0, 1.4, 0.9, 1.2, 1.1, 1.3, 1.6, 1.6, 0.9, 1.5, 1.1, 1.1, 0.9, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [35005.4, 18632.4, 27080.2, 35193.8, 27318.4, 24105.6, 28744.7, 31755.8, 20169.2, 21301.7, 29529.4, 29696.7, 22711.6, 15787.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [2433.2, 2448.0, 2047.5, 2462.7, 2150.5, 2393.6, 2758.1, 2739.7, 1760.2, 3042.2, 2831.8, 2898.6, 2376.3, 1699.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [3977.2, 3224.9, 4140.0, 3890.5, 2308.2, 2269.8, 4187.7, 2265.4, 2026.8, 3371.0, 3083.3, 3511.6, 3373.3, 1799.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [5290.3, 4827.2, 5663.1, 4686.6, 3446.3, 3731.8, 6016.0, 3428.9, 4091.0, 5475.6, 4533.6, 5401.1, 5838.4, 4345.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [67246.0, 49519.1, 68492.1, 64174.5, 36431.4, 35580.6, 68019.4, 35376.9, 34327.6, 55568.9, 46489.8, 56869.6, 53797.4, 28888.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.2, 1.5, 1.3, 0.9, 0.7, 0.7, 1.3, 0.7, 1.1, 0.8, 1.3, 0.9, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [27760.5, 21861.1, 28776.1, 27735.8, 14259.9, 14446.6, 28754.7, 14089.8, 13998.7, 23383.4, 18807.2, 23550.4, 23443.5, 11555.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1322.6, 1369.8, 1473.6, 1235.4, 817.3, 866.7, 1479.5, 816.2, 1057.9, 1306.4, 1343.5, 1258.7, 1327.0, 915.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [1323.9, 1003.8, 1015.7, 1393.3, 1350.3, 663.5, 1496.1, 1304.8, 583.7, 912.8, 692.9, 1180.8, 954.6, 918.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [1476.2, 1252.8, 1534.1, 2020.1, 1494.5, 1206.9, 2420.5, 2074.1, 886.5, 1377.3, 1260.3, 1548.4, 1310.3, 1559.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [23867.1, 19387.9, 19009.4, 26417.7, 23918.7, 12748.6, 26916.9, 24160.5, 10928.9, 16150.7, 12673.4, 21336.0, 17285.9, 17084.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [0.6, 0.5, 0.7, 0.6, 0.6, 1.0, 1.3, 0.6, 0.3, 0.4, 0.5, 0.6, 0.5, 0.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [10761.6, 7884.6, 7858.6, 11580.8, 10732.4, 5078.4, 11322.6, 10123.0, 4625.6, 7114.1, 5468.8, 9185.9, 7404.2, 6769.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [324.9, 265.1, 360.2, 330.2, 364.1, 396.5, 534.4, 350.3, 158.1, 292.6, 249.7, 402.4, 293.9, 383.4]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 14
    line [4364.7, 4110.5, 2967.2, 3933.9, 3387.8, 3169.4, 4238.1, 4218.3, 2927.1, 4575.1, 3870.4, 4406.4, 2975.3, 2717.4]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 14
    line [711.2, 800.6, 607.6, 477.6, 634.0, 457.8, 621.1, 811.6, 497.8, 941.4, 525.1, 737.6, 749.7, 478.6]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 14
    line [7902.9, 7477.1, 6241.6, 4790.8, 8023.0, 6598.3, 9040.4, 7437.3, 4953.3, 6517.2, 4541.1, 6945.9, 5399.9, 3821.7]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 14
    line [78609.4, 92594.9, 68205.5, 61162.9, 102717.0, 87404.5, 91485.7, 91059.4, 131095.9, 74715.1, 85980.0, 102604.8, 80084.9, 87715.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [1000995.4, 649605.7, 827609.5, 817730.1, 850748.3, 730330.8, 1006206.3, 863790.3, 496669.0, 664190.3, 585446.5, 801677.1, 664231.5, 709020.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [577895.2, 378612.6, 488248.8, 479347.6, 508048.6, 418796.0, 600244.5, 498627.7, 287286.3, 388384.7, 346331.7, 474944.2, 382170.7, 429271.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [1654603.7, 1079198.6, 1175097.4, 1250668.3, 1290869.1, 1104561.5, 1623849.3, 1385645.8, 752095.0, 1054811.5, 949367.2, 1474817.8, 1087619.7, 1144375.4]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.4, 2.3, 2.1, 2.5, 2.7, 3.0, 3.0, 2.5, 2.7, 2.6, 2.7, 2.2, 2.5, 2.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [15779.8, 10502.8, 11138.1, 14441.3, 14435.6, 10156.8, 16873.6, 12384.1, 7534.5, 10284.8, 9683.8, 15798.5, 10986.2, 12573.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1548.2, 1027.8, 1454.5, 1218.9, 1300.6, 1440.2, 1619.3, 1460.3, 1087.3, 1260.3, 1406.6, 1341.9, 1168.2, 1397.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [154890.4, 128444.6, 160634.8, 131127.1, 92747.6, 91644.8, 150861.9, 91641.3, 84596.1, 144030.1, 136576.3, 136945.2, 138381.3, 101050.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [85427.7, 67633.1, 88323.0, 75304.4, 50982.4, 50983.5, 83011.5, 49678.4, 47062.6, 80143.0, 74900.2, 74234.8, 74816.6, 55716.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [239021.5, 215132.1, 252864.3, 233980.3, 154574.8, 158490.5, 250197.2, 158639.7, 150780.2, 257030.4, 223840.8, 247812.7, 233823.0, 162848.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.3, 2.6, 2.3, 2.1, 1.4, 1.6, 2.7, 1.7, 2.4, 2.0, 2.2, 1.8, 2.3, 2.6]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [12579.7, 10061.1, 11578.2, 12301.5, 7189.3, 7072.1, 13078.8, 7286.1, 8542.8, 14898.8, 10792.1, 10659.8, 13209.3, 8143.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [645.5, 560.0, 667.9, 524.8, 426.5, 419.8, 613.6, 410.5, 464.3, 845.2, 630.6, 632.8, 613.9, 623.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [60973.5, 38031.4, 52376.8, 60401.2, 49832.6, 51735.6, 51377.2, 64480.3, 47159.2, 59648.2, 63684.6, 61769.4, 50365.3, 43601.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [34661.7, 22286.8, 27784.8, 34773.5, 27032.4, 29645.8, 28088.5, 35243.5, 26727.3, 31523.0, 36306.9, 34267.7, 26608.2, 23599.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [118514.1, 79511.4, 99478.7, 120244.3, 95518.8, 104134.2, 99447.2, 122512.0, 91866.3, 112032.9, 124678.4, 122370.3, 96140.5, 84381.9]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.2, 1.7, 2.0, 1.8, 1.8, 1.5, 2.1, 2.5, 1.5, 2.6, 1.8, 2.0, 1.5, 1.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [11085.7, 7253.2, 10012.1, 11555.7, 9325.5, 10390.8, 7993.0, 9654.1, 7561.5, 11748.5, 11103.9, 12967.1, 8595.3, 8018.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [321.2, 197.5, 272.8, 300.0, 260.6, 266.7, 269.6, 338.1, 239.2, 339.3, 373.9, 357.6, 296.1, 266.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [14803.3, 14614.1, 16726.1, 12786.5, 14954.0, 7729.6, 9887.6, 18166.3, 13927.8, 10033.3, 10825.9, 8050.7, 12938.5, 12930.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [494.7, 460.2, 556.3, 438.8, 498.1, 270.4, 358.7, 599.3, 465.1, 365.3, 382.7, 263.7, 475.7, 468.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [24076.5, 20102.2, 26337.7, 16857.9, 22473.3, 10541.9, 16705.9, 26453.9, 22277.5, 15187.6, 17648.6, 11872.8, 21169.9, 20103.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [0.9, 1.4, 1.4, 1.0, 1.0, 0.5, 1.1, 2.0, 0.8, 1.0, 0.8, 0.5, 1.1, 1.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [898.5, 738.2, 915.4, 728.4, 913.1, 480.5, 561.5, 918.3, 903.7, 622.2, 809.9, 557.0, 831.3, 872.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [505.0, 483.9, 570.6, 456.2, 552.6, 282.2, 430.2, 689.1, 504.1, 384.3, 435.5, 309.0, 509.8, 501.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [9267.5, 7649.3, 8819.0, 7527.5, 4153.5, 4646.2, 8819.3, 4449.4, 5125.5, 8344.3, 8160.4, 7413.4, 8494.8, 7373.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [364.9, 363.0, 352.1, 354.9, 214.0, 213.7, 463.7, 214.8, 204.9, 375.1, 341.3, 301.7, 357.5, 495.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [17186.9, 15138.1, 17133.4, 18196.5, 9183.4, 8959.1, 18698.1, 9484.5, 9605.1, 18197.7, 15231.8, 15898.0, 18411.6, 12142.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.2, 1.3, 1.0, 1.0, 1.0, 1.0, 1.0, 1.1, 0.8, 0.9, 1.1, 0.7, 1.0, 0.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [900.6, 740.9, 960.9, 914.2, 562.5, 560.3, 953.2, 549.6, 511.2, 1026.9, 863.3, 1032.2, 1011.7, 650.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [293.1, 268.3, 300.4, 261.4, 176.8, 178.7, 300.8, 175.6, 196.1, 329.3, 274.1, 264.6, 296.3, 222.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [2903.0, 2205.0, 2099.8, 2974.5, 2556.9, 1658.6, 3736.2, 2465.6, 1573.8, 1954.7, 2010.4, 3177.4, 2152.7, 2544.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [235.7, 151.9, 177.1, 197.7, 205.0, 161.7, 260.0, 199.7, 97.2, 160.6, 169.6, 252.6, 161.6, 163.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [6235.9, 4301.7, 4056.7, 5171.3, 5243.2, 2979.6, 5620.8, 6002.6, 3193.8, 4484.5, 3947.0, 7370.0, 5255.0, 5539.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [0.7, 0.5, 0.6, 0.7, 0.8, 0.5, 0.9, 0.7, 0.5, 0.5, 0.7, 0.7, 0.5, 0.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [900.7, 721.7, 726.3, 893.6, 900.0, 463.0, 903.8, 937.7, 469.5, 812.5, 621.7, 1006.6, 800.3, 845.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [129.6, 93.9, 92.8, 117.3, 114.1, 81.1, 163.4, 118.4, 60.4, 101.2, 92.6, 132.1, 100.3, 99.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [43944.8, 49652.7, 47988.8, 29698.3, 43176.2, 39512.9, 43997.0, 40736.7, 52102.7, 43236.5, 42269.6, 47028.7, 33872.6, 39939.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [24318.3, 29383.2, 27673.1, 16670.2, 31766.8, 21022.8, 25186.4, 24984.2, 24871.8, 26055.2, 23893.3, 27106.3, 17664.0, 26698.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [171957.2, 186039.1, 167310.6, 123295.7, 165354.6, 153649.9, 147582.3, 158412.5, 180983.9, 160375.5, 148061.6, 176215.1, 113596.0, 141345.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.5, 2.4, 1.9, 1.4, 2.6, 2.2, 2.5, 1.8, 2.3, 1.8, 1.8, 2.0, 2.0, 1.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [55777.6, 53577.7, 50133.5, 39276.8, 46710.4, 50198.8, 47802.9, 48699.4, 50319.1, 48597.0, 41628.9, 52303.1, 27972.2, 37887.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1166.2, 1250.5, 1210.7, 852.8, 1125.1, 1019.6, 1138.0, 1138.2, 1131.1, 1231.5, 1105.1, 1218.1, 787.9, 1030.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [14223.9, 10112.5, 12562.1, 14156.6, 12318.3, 11792.5, 14027.7, 13374.1, 11767.1, 16887.1, 15566.9, 14241.6, 14183.1, 9824.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [10085.2, 8093.3, 10786.3, 9774.7, 8187.3, 11459.7, 11118.6, 9351.2, 6715.6, 12402.8, 9845.9, 13229.9, 8893.6, 6659.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [61324.7, 43273.8, 49318.3, 59239.5, 50342.9, 54154.3, 60392.3, 65824.2, 45935.0, 67232.2, 65092.6, 64725.0, 58020.4, 42086.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.3, 2.3, 1.3, 1.4, 1.4, 1.4, 2.2, 2.1, 1.2, 2.7, 1.2, 1.5, 1.7, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [17757.5, 11250.2, 13808.3, 16812.4, 14226.7, 16035.4, 16162.0, 20158.6, 13120.7, 18334.9, 16648.2, 18288.5, 14651.0, 11948.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [402.0, 334.5, 342.0, 409.0, 328.1, 361.3, 413.7, 405.6, 291.0, 490.5, 444.3, 460.8, 409.7, 294.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [6598.0, 5759.0, 5832.8, 7397.0, 8031.5, 4888.1, 10275.9, 7079.7, 3893.0, 5691.7, 5423.3, 8706.1, 6625.3, 6463.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [5533.0, 4973.6, 4379.8, 5367.7, 5532.3, 4337.6, 7073.1, 5709.6, 2896.6, 4010.6, 3727.4, 5702.1, 5051.3, 4791.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [36821.5, 27186.0, 29297.7, 36840.3, 37324.1, 24323.2, 47497.9, 34576.7, 18345.5, 31060.3, 26583.5, 37381.5, 27709.9, 28580.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.0, 0.8, 1.0, 1.0, 0.9, 1.7, 2.4, 1.0, 0.5, 0.7, 1.0, 1.3, 0.7, 0.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [8122.5, 6013.4, 6587.9, 8257.8, 8611.3, 5074.6, 11068.0, 7643.2, 4003.4, 6129.4, 5178.7, 8781.4, 6200.7, 6176.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [209.9, 162.9, 178.2, 203.1, 223.5, 169.3, 298.3, 200.7, 99.5, 185.6, 161.4, 255.5, 196.3, 182.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [43856.4, 30819.5, 39620.1, 46195.7, 34050.9, 38977.4, 38233.7, 40704.4, 41151.4, 47097.0, 45840.9, 51763.0, 42063.7, 35588.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [35272.0, 22316.5, 25958.4, 25272.5, 22521.0, 26364.9, 23086.6, 26567.1, 19472.6, 26812.3, 30581.6, 27068.3, 32168.6, 25957.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [299395.8, 224918.6, 354874.5, 344164.7, 305465.2, 304375.3, 331953.4, 377292.5, 284243.8, 358087.1, 334401.4, 374515.7, 298414.8, 269196.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.0, 2.3, 2.2, 2.1, 2.1, 2.4, 2.2, 2.8, 2.2, 2.7, 2.0, 2.1, 2.1, 2.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [138828.9, 114442.8, 130389.3, 149022.8, 141442.9, 150773.2, 150513.6, 192995.1, 138343.3, 169624.7, 150466.1, 169840.1, 132517.8, 126814.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1113.1, 1008.7, 1135.0, 1142.7, 938.4, 1127.0, 1018.7, 1216.4, 891.6, 1409.1, 1320.5, 1689.1, 1329.1, 1071.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [14799.5, 16107.6, 15068.8, 9562.3, 14103.5, 14209.8, 12356.8, 13313.9, 16204.9, 14238.8, 13774.0, 17691.5, 9531.5, 13003.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [9959.0, 11012.2, 12054.0, 5995.1, 10893.4, 8360.6, 10336.5, 10281.2, 8882.6, 8976.1, 8870.4, 10838.1, 6769.6, 9895.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [108575.7, 122392.3, 109901.4, 70803.8, 95278.8, 95619.2, 95390.3, 103590.3, 110674.7, 96575.7, 92676.6, 106823.8, 69206.1, 93221.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.4, 2.3, 1.7, 1.2, 2.3, 1.5, 1.8, 1.7, 2.1, 1.6, 1.8, 2.3, 1.3, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [54663.7, 53686.1, 49520.9, 35601.7, 50620.8, 46289.8, 42648.2, 49556.5, 46703.9, 49946.9, 42950.6, 53969.4, 31300.1, 46715.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [426.8, 468.9, 421.4, 301.8, 417.1, 381.3, 355.2, 379.0, 401.7, 427.5, 407.9, 457.7, 271.5, 381.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [9587.3, 8032.4, 8990.0, 8246.6, 6141.7, 5962.4, 10479.1, 5192.2, 6595.1, 8604.6, 8503.3, 8647.1, 10065.3, 6837.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [7363.0, 4577.9, 5476.0, 5199.7, 2955.3, 3418.1, 7079.2, 3002.7, 4709.2, 5588.1, 5794.4, 6896.4, 5442.3, 3969.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [66811.1, 53620.8, 58818.8, 56716.4, 42587.3, 44764.8, 60362.0, 40651.4, 43778.2, 58326.3, 55640.5, 57662.6, 62530.8, 36659.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.0, 2.4, 1.9, 1.3, 1.2, 1.2, 2.2, 1.3, 2.1, 1.4, 1.6, 1.1, 1.6, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [30611.6, 24331.2, 26350.4, 25439.1, 16851.3, 18430.0, 28016.3, 18548.7, 15411.4, 25734.4, 25447.2, 25330.3, 26470.6, 16682.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [343.8, 275.0, 275.3, 250.5, 178.5, 186.4, 302.4, 173.4, 215.0, 288.0, 274.7, 285.6, 307.4, 182.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [56918.5, 57816.9, 64861.9, 57298.0, 41668.2, 43647.0, 58372.8, 38308.2, 34902.4, 61847.7, 52425.4, 56759.7, 53672.9, 40961.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [37585.3, 33439.3, 26639.5, 26370.2, 17709.3, 17537.1, 39720.6, 18403.4, 21718.4, 26974.7, 23563.8, 31531.4, 38928.4, 21628.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [299971.8, 290261.6, 275882.9, 246923.8, 188701.7, 180908.2, 281101.6, 166395.8, 190626.1, 300229.8, 219122.4, 232794.4, 249806.7, 193089.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.2, 2.5, 2.6, 2.4, 2.2, 1.9, 2.6, 1.9, 2.4, 2.1, 2.1, 2.2, 2.1, 2.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [111100.1, 98602.0, 108843.3, 96709.2, 80918.4, 76932.9, 121187.0, 77110.3, 73711.4, 104451.9, 92624.0, 88629.9, 93417.9, 65589.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1695.6, 1492.8, 1554.0, 1321.7, 1121.2, 1058.9, 1614.5, 1034.6, 1007.5, 1842.1, 1453.4, 1539.8, 1525.7, 1243.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [14579.0, 10613.4, 14545.8, 14630.5, 14294.8, 12525.8, 16686.4, 14681.1, 9392.4, 12472.8, 11582.7, 17062.7, 11398.2, 12111.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [11822.7, 8962.3, 10446.4, 10920.2, 12397.9, 9905.6, 12839.3, 10122.7, 7904.3, 10643.6, 7640.1, 11262.3, 10141.2, 8928.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [106981.6, 68152.6, 84031.0, 81943.8, 92461.0, 68658.9, 110621.0, 85672.5, 44815.9, 68213.2, 71795.1, 97386.5, 74829.3, 82869.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.1, 1.5, 2.0, 1.2, 1.4, 2.6, 2.0, 1.3, 1.0, 1.3, 1.1, 1.3, 1.3, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [32130.3, 24615.2, 26060.1, 29804.4, 29026.2, 24983.5, 32204.8, 30284.8, 16199.6, 23782.0, 22474.5, 30925.6, 24818.7, 23654.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [444.3, 312.1, 398.7, 366.4, 398.2, 319.4, 436.1, 383.9, 229.5, 379.3, 309.4, 490.1, 360.5, 346.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [7886.3, 5951.2, 5651.3, 7005.2, 5975.9, 7062.1, 8617.7, 8532.2, 5649.5, 9220.7, 8144.7, 8719.9, 7374.3, 5474.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [4741.2, 4034.3, 4349.6, 4621.4, 4139.0, 4123.5, 4313.2, 4414.6, 3662.6, 4871.7, 5321.1, 6402.5, 4076.9, 3303.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [39739.3, 28322.1, 30443.5, 40006.1, 31482.7, 34012.1, 37625.7, 40180.3, 27666.7, 41402.7, 38477.1, 43716.4, 34237.0, 28980.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [0.9, 1.8, 0.9, 1.2, 1.2, 1.5, 1.6, 2.2, 1.1, 2.0, 1.1, 1.4, 1.2, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [13505.6, 10554.5, 10764.4, 14004.6, 11660.6, 11870.2, 11718.5, 15554.4, 9439.5, 13958.5, 13717.7, 15883.1, 11045.5, 9886.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [219.7, 209.5, 176.3, 239.2, 181.0, 215.9, 201.7, 251.4, 170.0, 299.4, 251.6, 266.7, 222.8, 173.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [21545.6, 16593.9, 19732.0, 18223.0, 20240.0, 20247.5, 22924.0, 16355.8, 11471.5, 16160.7, 18018.9, 20955.6, 9034.9, 18131.8]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [108357.4, 97604.6, 94554.7, 68774.7, 105463.9, 93079.9, 141371.4, 97070.6, 75809.8, 115760.7, 107853.3, 121265.1, 69025.8, 82278.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [380852.7, 318600.3, 305469.4, 235747.9, 326134.3, 306238.3, 459689.5, 320772.5, 266276.8, 353356.5, 276792.8, 394821.5, 202264.6, 294264.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.1, 1.6, 2.6, 2.0, 2.1, 2.4, 2.5, 1.9, 1.9, 1.7, 1.8, 2.0, 1.8, 2.1]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [108117.0, 86268.3, 85563.0, 67830.7, 94100.7, 86092.0, 120225.9, 89686.3, 64820.2, 91815.4, 73302.6, 107924.6, 55704.7, 80754.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [58095.6, 47581.7, 53524.2, 41865.2, 55282.8, 53515.4, 75270.1, 49666.0, 45375.3, 52014.4, 45045.0, 61751.4, 40266.8, 53380.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [12272.4, 8336.9, 9602.7, 10258.2, 8653.9, 8406.2, 9680.7, 8090.7, 5761.9, 9963.8, 10071.1, 9296.3, 9715.7, 5756.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [44369.0, 37505.6, 42657.7, 45583.5, 28770.4, 28986.5, 42367.0, 24956.9, 31209.7, 46001.9, 37802.5, 46100.7, 37247.6, 34786.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [167975.4, 156757.3, 178778.4, 177748.5, 126893.5, 113424.6, 181162.3, 112911.8, 122126.8, 188638.3, 159800.2, 143493.8, 175710.3, 116731.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.9, 2.2, 2.1, 2.1, 1.7, 1.9, 1.8, 1.2, 1.8, 1.9, 1.7, 1.5, 1.9, 1.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [59586.7, 47559.2, 52936.9, 56323.7, 38112.9, 36462.2, 50783.5, 35120.0, 32081.9, 58868.5, 52506.1, 45159.3, 53278.4, 32650.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [20125.3, 18784.0, 18141.3, 18008.7, 11747.8, 12361.6, 18395.5, 10396.7, 14547.8, 19587.7, 16355.0, 15170.9, 17396.8, 13384.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [7716.5, 5306.9, 5607.2, 6834.3, 6801.6, 4963.2, 7021.8, 6749.8, 3845.0, 5654.3, 5139.3, 7294.1, 5651.5, 5631.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [21813.3, 15408.9, 18680.9, 19246.9, 18054.5, 15531.7, 18377.6, 18232.3, 15250.9, 14932.8, 13213.5, 18638.2, 16491.1, 16375.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [115027.8, 65603.9, 79817.6, 84277.7, 93806.3, 63815.9, 103914.5, 82789.6, 43874.7, 74106.6, 59215.0, 95769.8, 76215.3, 76742.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.9, 1.1, 1.8, 1.3, 1.5, 2.1, 1.6, 1.4, 1.0, 1.2, 0.9, 1.5, 1.3, 1.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [43725.5, 23670.9, 26073.3, 34292.7, 37507.0, 24831.7, 39093.7, 29794.7, 18041.3, 26790.4, 24712.0, 38924.6, 26831.9, 26724.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [8434.1, 5180.9, 6439.8, 5700.6, 6849.4, 7715.0, 7453.5, 6378.6, 3900.0, 5782.3, 4716.0, 7205.2, 6229.6, 6317.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [68538.4, 64651.8, 71363.8, 67582.7, 73434.2, 71380.0, 78379.9, 82609.6, 51871.2, 90405.2, 78166.1, 88953.5, 69753.1, 64690.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [30533.7, 18067.7, 24857.5, 26173.7, 23390.4, 24799.6, 23235.8, 29010.1, 23223.9, 29647.6, 25674.1, 30198.1, 23055.7, 20139.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [214046.5, 183672.4, 194654.5, 212861.2, 192775.5, 192873.3, 214554.9, 231410.3, 249974.2, 240448.2, 221847.8, 252116.1, 213635.6, 155511.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.7, 2.8, 2.5, 2.4, 2.2, 2.2, 2.3, 2.4, 1.8, 2.7, 2.2, 2.3, 2.3, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [40959.9, 41895.2, 45104.4, 49642.6, 41875.3, 51074.1, 48188.6, 60751.3, 47473.4, 53103.6, 42381.6, 48702.6, 41549.5, 41680.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [12574.4, 12110.7, 12281.4, 13947.6, 11981.9, 12860.5, 12920.1, 13117.6, 10565.7, 15035.1, 13830.5, 13986.0, 12487.9, 10847.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [25138.0, 29117.1, 26084.3, 27208.0, 22278.1, 23787.1, 29808.1, 29138.5, 20303.2, 30544.9, 29101.1, 29474.1, 23470.2, 21213.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [11042.2, 9049.6, 9356.3, 9991.6, 9867.0, 9457.4, 9871.4, 9456.0, 7316.8, 11920.1, 10244.4, 11459.0, 9027.8, 7708.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [93732.8, 86681.3, 82697.6, 91767.0, 79084.2, 79450.3, 97874.2, 89225.0, 69967.0, 90800.6, 95794.7, 101898.9, 78382.5, 68831.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.4, 2.9, 2.0, 1.6, 1.6, 1.4, 2.6, 2.1, 1.3, 2.5, 1.6, 1.8, 1.7, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [15319.7, 16098.0, 14467.8, 15851.3, 15552.1, 14989.2, 17287.3, 17698.1, 14813.4, 17442.7, 16552.8, 16737.0, 13491.1, 12705.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [2935.6, 4085.6, 3071.7, 3324.2, 3016.4, 2848.0, 3351.2, 3012.8, 2416.4, 3406.1, 3359.8, 3320.7, 2896.0, 2446.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [11385.0, 12950.9, 11111.7, 7729.0, 12240.9, 9202.2, 10284.2, 10200.8, 10755.1, 10649.1, 11205.8, 12366.1, 6837.0, 9620.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [4668.4, 5256.4, 5871.1, 3177.0, 5191.4, 4624.1, 4375.2, 4411.2, 5474.7, 5439.3, 5049.2, 5231.7, 2688.3, 5482.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [35454.1, 40535.5, 35093.2, 22790.3, 37201.8, 28456.2, 30374.3, 34479.6, 32765.0, 31899.8, 32015.9, 34047.0, 19983.6, 27766.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.8, 1.7, 1.2, 1.1, 2.1, 1.3, 1.0, 1.3, 1.9, 1.3, 1.2, 1.5, 0.8, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [7724.8, 9185.6, 7616.8, 6113.4, 6830.1, 7611.3, 5970.1, 7807.9, 6430.3, 7391.9, 7155.3, 8493.9, 4593.1, 7082.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1145.7, 1272.3, 1097.5, 826.3, 1385.0, 936.7, 905.0, 1040.6, 1335.5, 1078.9, 1094.2, 1088.1, 638.1, 944.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [140397.7, 148326.6, 131611.6, 81796.9, 128068.8, 110792.4, 120091.7, 115033.2, 142741.4, 107475.3, 126781.3, 127542.3, 67687.8, 117843.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [25019.6, 33925.3, 31218.3, 16487.5, 30058.6, 27014.9, 22800.0, 28111.5, 43040.7, 28028.8, 37148.4, 29545.2, 23450.8, 23809.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [373375.2, 386115.4, 369867.2, 235835.5, 339320.5, 315774.3, 298972.9, 337474.9, 367409.2, 344523.3, 325173.9, 368292.4, 217630.9, 303288.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.6, 2.7, 2.1, 1.5, 2.7, 2.6, 2.3, 2.1, 2.7, 2.7, 2.2, 2.6, 2.1, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [121050.5, 127031.9, 128855.2, 88021.1, 107979.0, 113656.2, 98214.6, 120167.1, 114000.5, 138452.2, 105803.5, 141469.2, 75805.7, 90831.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [15043.8, 16492.8, 13210.1, 9857.1, 13678.4, 12997.9, 12325.1, 12015.8, 14647.4, 13239.2, 12908.0, 14219.8, 10005.8, 11897.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [41078.1, 34277.5, 38519.9, 43347.7, 37716.2, 39812.9, 41452.1, 45530.7, 33196.8, 43821.0, 38666.4, 50598.2, 43443.3, 37789.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [10292.0, 7577.0, 8738.7, 10809.0, 10632.3, 9326.3, 10324.1, 9315.7, 9188.3, 10901.9, 12656.1, 11824.9, 10572.7, 10166.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [127397.4, 84635.3, 108901.3, 131714.8, 109539.2, 116443.4, 129151.3, 139512.7, 96738.0, 146064.6, 130913.8, 156394.5, 119142.3, 103247.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.6, 2.2, 1.8, 1.8, 1.8, 1.6, 2.3, 2.2, 1.5, 2.5, 1.7, 2.0, 2.1, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [43098.3, 26645.0, 36343.2, 42235.9, 34420.2, 41924.3, 37163.7, 46684.6, 39516.0, 50558.7, 45067.5, 48583.8, 38938.1, 36097.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [3211.8, 2923.8, 3086.8, 3432.1, 3239.7, 3070.4, 3396.0, 3266.0, 2629.4, 3796.2, 3445.6, 3673.6, 3255.3, 2976.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [22636.1, 18106.0, 18715.3, 16105.4, 20259.8, 20051.6, 21434.9, 17635.1, 13678.0, 21459.6, 18006.1, 24796.9, 12210.0, 17164.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [6971.5, 6940.3, 6135.0, 3581.2, 5214.3, 4816.9, 6128.6, 5270.6, 3739.0, 5327.0, 4150.2, 5987.2, 3235.7, 5111.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [70724.6, 62309.9, 61495.9, 50995.3, 70898.9, 62593.0, 68509.7, 63756.5, 51563.1, 72718.4, 60915.3, 87015.0, 41650.4, 56121.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.9, 1.0, 1.6, 1.3, 1.7, 1.7, 1.5, 1.4, 1.9, 1.2, 1.3, 2.0, 1.2, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [21462.4, 18406.4, 17783.9, 14098.3, 19390.3, 20519.7, 19530.1, 18885.9, 14689.2, 20179.0, 17245.7, 23803.5, 11602.3, 16032.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1468.9, 1088.2, 1098.0, 998.7, 1246.2, 1300.2, 1339.7, 1240.5, 1239.9, 1161.3, 1021.8, 1526.1, 916.1, 1074.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [35492.8, 38602.6, 34853.2, 34503.4, 24137.3, 23042.5, 41104.5, 21301.8, 19847.4, 27501.8, 30423.8, 31261.5, 29133.6, 21213.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [25381.9, 25373.2, 24411.1, 26921.3, 16595.1, 16327.5, 28367.4, 14089.4, 20322.1, 30565.9, 23117.6, 24388.5, 28174.5, 18515.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [109609.2, 119787.4, 107055.1, 109314.0, 70902.7, 70865.9, 118788.3, 78227.1, 76268.7, 101697.1, 88154.3, 91386.4, 104180.7, 78267.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.2, 3.1, 2.5, 1.8, 1.5, 1.4, 2.9, 1.4, 2.2, 2.1, 2.1, 1.7, 1.8, 1.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [4326.5, 4520.8, 4564.6, 4269.4, 2805.8, 2646.1, 4991.6, 2473.0, 2756.9, 4132.6, 4119.7, 3863.1, 4025.9, 2590.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [14348.5, 15324.6, 15509.0, 13026.3, 10207.1, 10376.6, 17694.5, 9521.0, 10654.3, 13280.4, 12328.7, 13210.3, 12916.8, 9985.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [14055.7, 10898.0, 14228.7, 13100.6, 10595.1, 9615.4, 16129.6, 9109.6, 9748.9, 16280.8, 12783.4, 13019.4, 13817.7, 9350.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [9940.6, 12355.7, 14006.6, 13761.2, 7721.3, 7356.6, 12926.3, 6728.1, 10086.0, 14427.3, 10362.9, 12266.6, 10002.1, 8129.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [47881.0, 46492.0, 47396.1, 44780.0, 29172.0, 30652.3, 58713.1, 29973.7, 32889.5, 45544.1, 40426.8, 42684.6, 40794.7, 29589.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.8, 1.7, 1.6, 1.3, 1.3, 1.3, 2.3, 1.2, 1.7, 1.8, 1.6, 1.2, 1.4, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [2208.7, 1616.4, 2008.0, 1870.3, 1496.1, 1364.1, 2247.1, 1331.7, 1527.9, 2441.8, 2056.9, 2003.1, 1988.9, 1140.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [4892.3, 4018.5, 4929.6, 4478.3, 3532.1, 3350.4, 5681.5, 3282.0, 3813.0, 4977.8, 4236.1, 4510.6, 4579.1, 3358.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [5473.9, 4110.7, 5427.5, 4373.5, 5080.1, 2794.1, 3971.5, 5411.9, 5539.8, 3390.0, 4517.4, 3029.1, 4183.2, 4560.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [4287.2, 4624.6, 4364.6, 3852.2, 4096.7, 2347.0, 3052.0, 5305.3, 3855.4, 3142.6, 3423.9, 2181.2, 4499.1, 3443.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [19123.3, 18176.0, 18997.5, 15044.3, 18674.9, 10296.6, 11828.3, 25871.3, 16023.7, 11350.0, 17812.0, 8460.8, 15760.3, 15069.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [0.9, 1.2, 1.3, 0.7, 0.9, 0.6, 1.0, 1.6, 0.8, 1.0, 0.6, 0.6, 1.1, 0.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [863.8, 726.5, 899.3, 732.0, 872.4, 451.8, 601.4, 930.9, 897.9, 621.4, 761.2, 519.5, 825.6, 716.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1391.5, 1238.5, 1467.3, 1201.7, 1425.7, 756.6, 1029.0, 1600.8, 1324.2, 1035.4, 1105.0, 805.2, 1297.4, 1165.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [35946.3, 27146.4, 29329.0, 24353.0, 34556.2, 32586.3, 33747.3, 32011.2, 20886.4, 30871.4, 27754.4, 35528.2, 17307.4, 26937.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [28235.2, 27816.7, 22586.1, 16003.2, 22804.4, 22148.9, 28127.8, 25633.8, 17335.6, 24441.7, 20406.7, 28340.2, 17835.3, 21675.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [154106.7, 124071.9, 108745.5, 95561.3, 141698.7, 121327.6, 130563.8, 130880.1, 92110.6, 135238.7, 100221.0, 154633.5, 77622.0, 90275.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.4, 1.6, 1.9, 1.6, 1.9, 2.4, 2.3, 1.7, 1.8, 1.8, 1.5, 2.1, 1.7, 2.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [34056.0, 30224.5, 21788.0, 18348.1, 31071.1, 23273.5, 30383.3, 32338.2, 16582.1, 34078.2, 21216.8, 34444.3, 15051.1, 15268.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [14673.6, 12207.9, 13021.1, 10238.6, 13451.5, 13453.2, 14106.0, 12808.8, 9885.0, 14057.4, 12238.7, 15076.0, 8977.2, 12029.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [17732.3, 15097.1, 15259.6, 16394.6, 10029.1, 10659.1, 17995.6, 10055.5, 9079.7, 15332.3, 15252.1, 14277.2, 15819.8, 11308.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [16897.1, 13038.8, 15023.8, 14164.7, 7750.0, 9261.3, 15435.3, 7812.5, 10411.6, 12426.9, 11724.4, 13722.0, 13332.3, 9987.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [71479.3, 68708.5, 64235.0, 74282.3, 43773.9, 46093.9, 75700.0, 43117.2, 42662.9, 70169.0, 58439.8, 60134.6, 65642.0, 48274.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.2, 2.4, 1.8, 1.9, 1.3, 1.4, 2.6, 1.4, 1.6, 1.5, 1.9, 1.4, 1.1, 1.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [18561.6, 12725.0, 14855.1, 17039.3, 7377.7, 7528.4, 16405.0, 7597.7, 7226.8, 16786.6, 12072.6, 13929.6, 16207.2, 6583.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [5599.3, 5261.8, 5232.4, 5032.5, 3577.1, 3634.9, 5979.0, 3558.5, 3631.7, 5233.0, 4934.1, 5066.5, 4663.7, 4220.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [5689.1, 5080.1, 4394.3, 3609.1, 5867.0, 4192.7, 5202.2, 5758.3, 3541.0, 5417.6, 4248.7, 6527.3, 3438.5, 3902.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [5193.7, 4689.2, 4341.1, 3796.9, 4646.5, 4812.1, 5277.3, 4951.3, 3532.3, 4693.7, 3708.9, 5981.5, 3179.4, 3819.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [26376.9, 24044.1, 20707.4, 16214.0, 24178.2, 19091.1, 22931.7, 25612.6, 20879.9, 25447.9, 19708.5, 29924.9, 13588.5, 17122.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.2, 0.8, 1.2, 1.1, 1.1, 1.4, 1.0, 1.0, 0.8, 0.7, 1.1, 1.4, 0.8, 1.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [6834.0, 6284.3, 4505.0, 3461.8, 6410.6, 4320.5, 5518.6, 6885.5, 3442.8, 7090.6, 4439.2, 7279.4, 3315.5, 3130.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1516.4, 1367.4, 1346.2, 1065.7, 1469.7, 1322.9, 1476.4, 1526.6, 1087.5, 1474.1, 1340.7, 1750.7, 1131.9, 1229.0]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 14
    line [12197.4, 14827.2, 11431.8, 11755.4, 10694.2, 9409.2, 12911.1, 12230.3, 9484.8, 12908.9, 13011.6, 12879.7, 11603.1, 8984.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [8488.5, 5878.7, 7025.5, 8978.6, 7100.4, 7491.7, 8692.7, 8773.8, 6314.5, 7825.5, 8557.9, 8145.8, 7023.3, 5637.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [19992.7, 17445.9, 18918.7, 20856.9, 16661.2, 16224.7, 19953.6, 20314.6, 16771.4, 20497.8, 20134.6, 21650.7, 16744.3, 12857.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [33878.1, 35074.4, 30162.2, 36223.4, 31923.4, 30405.2, 40319.2, 36442.9, 26475.8, 35574.1, 37136.8, 36240.6, 31904.3, 25695.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [0.9, 1.9, 1.0, 1.2, 1.0, 1.4, 2.6, 2.5, 1.3, 2.2, 1.4, 1.3, 1.4, 1.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [217.2, 231.3, 192.3, 232.7, 187.9, 203.0, 278.5, 260.0, 168.0, 248.6, 243.2, 234.9, 205.0, 171.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [2387.5, 2847.7, 2186.6, 2630.9, 2126.2, 2564.0, 3529.4, 2851.9, 2047.2, 3050.4, 2849.6, 2830.3, 2520.5, 2072.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [3280.9, 4437.2, 4088.1, 2196.9, 3941.0, 2700.9, 3426.7, 3708.3, 3603.9, 2918.6, 3185.9, 2987.4, 2024.0, 3198.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [7897.4, 8389.0, 8199.7, 4577.1, 7277.8, 5385.1, 7190.2, 6307.6, 6791.3, 7033.9, 6302.9, 6836.3, 3870.2, 7170.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [15822.8, 17748.2, 17092.5, 12308.3, 15882.3, 14572.6, 14975.1, 15250.9, 14559.8, 14141.4, 14064.1, 14749.5, 7987.0, 13281.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.4, 1.0, 0.7, 1.2, 1.7, 1.1, 0.8, 1.1, 0.9, 1.0, 0.7, 1.1, 0.5, 0.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [189.5, 217.6, 195.6, 129.9, 247.9, 152.7, 175.9, 182.1, 187.0, 186.0, 178.5, 184.9, 108.6, 190.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1237.9, 1247.6, 1095.5, 832.6, 1525.5, 994.3, 966.8, 1149.9, 1145.5, 1009.4, 939.5, 1117.7, 567.4, 942.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [1527.7, 1183.3, 1470.7, 1150.7, 1461.5, 698.4, 776.7, 1633.6, 1447.4, 791.0, 1120.9, 762.2, 1090.0, 1152.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [2017.3, 1670.7, 2283.9, 2199.8, 1775.2, 891.8, 1518.6, 2503.4, 1989.1, 1707.8, 1842.5, 1104.1, 2325.0, 2039.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [5005.1, 3727.9, 4751.2, 4012.8, 4772.8, 2439.8, 3036.5, 6770.2, 5148.2, 3793.8, 3800.4, 2537.0, 5349.9, 3897.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [0.6, 0.5, 0.7, 0.6, 0.6, 0.4, 0.6, 0.8, 0.6, 0.5, 0.5, 0.4, 0.7, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [192.2, 151.9, 195.4, 169.3, 193.7, 101.2, 118.4, 208.1, 186.1, 135.7, 164.9, 109.5, 173.1, 168.0]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [405.5, 357.7, 409.6, 379.3, 410.0, 212.0, 253.8, 490.2, 396.4, 279.2, 326.6, 247.6, 418.2, 335.0]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 14
    line [1388.4, 1121.1, 1165.5, 1246.5, 744.6, 738.8, 1188.8, 733.7, 622.5, 1248.9, 1048.0, 1124.5, 1239.2, 677.4]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 14
    line [2947.2, 2067.9, 2230.9, 2757.4, 2776.5, 1481.1, 3074.2, 2607.8, 1226.7, 2050.5, 1537.5, 2687.3, 2098.4, 1971.5]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 14
    line [4310.0, 2715.8, 3384.8, 4196.1, 3253.8, 3135.6, 3399.0, 3640.3, 2697.1, 3350.1, 4219.5, 4339.6, 3213.0, 2462.6]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 14
    line [2195.4, 2629.4, 2645.7, 1597.5, 2154.0, 1854.7, 2026.9, 2219.4, 2301.7, 1904.9, 1937.3, 1987.5, 1167.4, 1933.2]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 14
    line [62427.3, 55411.9, 59007.2, 55268.0, 37452.3, 32142.3, 62668.7, 33768.6, 40673.4, 53718.6, 49254.3, 50698.3, 57166.2, 40944.0]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 14
    line [3260.2, 2310.3, 2308.4, 2998.5, 3130.1, 1485.3, 3235.9, 2932.9, 1326.6, 2500.6, 1667.2, 3081.3, 2439.8, 2560.0]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 14
    line [3123.4, 2426.1, 3070.7, 3075.5, 1510.8, 1573.2, 3147.9, 1525.8, 1482.9, 3237.4, 2569.8, 3246.1, 3382.2, 1642.1]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 14
    line [3153.5, 2368.2, 3156.9, 2493.3, 3173.9, 1400.1, 1649.3, 3199.9, 3188.1, 1757.5, 2546.2, 1518.9, 2230.3, 2515.9]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 14
    line [23507.6, 25502.7, 24268.1, 23925.0, 13826.7, 14572.5, 25590.7, 14248.0, 15811.2, 24995.5, 22500.8, 20603.8, 23840.1, 17486.9]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 14
    line [8589.5, 10063.8, 8321.7, 5755.2, 9096.4, 7092.4, 7164.7, 8993.5, 7799.8, 8077.9, 7556.4, 8286.8, 4814.2, 6707.1]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 14
    line [210.1, 255.9, 233.8, 154.5, 199.1, 177.5, 201.3, 216.7, 204.0, 205.8, 200.2, 217.4, 128.7, 212.7]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 14
    line [12737.8, 7972.3, 14040.4, 8399.4, 13018.7, 5247.9, 6383.3, 13633.2, 13616.4, 6602.1, 7977.1, 5466.2, 8471.5, 7364.5]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 14
    line [1114.2, 1418.0, 1237.9, 833.8, 1092.2, 1052.3, 1089.5, 1148.0, 1098.7, 1094.7, 1139.8, 1128.0, 678.2, 1265.3]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 14
    line [1383.2, 1315.4, 1053.7, 814.1, 1357.6, 1058.8, 1418.8, 1356.6, 820.1, 1318.4, 1068.8, 1470.2, 741.1, 911.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [30587.6, 27153.8, 21618.8, 17819.1, 28569.3, 24469.7, 28649.9, 26806.0, 19824.0, 26574.6, 23116.6, 25049.0, 16494.8, 20739.4]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [10856.9, 10168.8, 11266.7, 7203.0, 9615.5, 9452.7, 11996.0, 11139.8, 7911.9, 13135.6, 7484.4, 13272.9, 5652.1, 7200.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [220548.6, 195202.9, 178735.2, 150158.9, 213045.7, 183380.8, 222317.7, 218259.9, 137429.5, 217825.9, 177059.1, 221727.0, 117010.5, 161605.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.1, 1.5, 2.3, 1.5, 1.8, 2.2, 2.5, 1.8, 1.9, 1.6, 1.1, 2.1, 1.4, 2.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [95344.4, 86399.7, 78517.3, 57748.3, 88680.4, 76654.9, 96394.3, 89174.8, 56957.7, 89987.2, 72099.1, 92183.7, 49146.8, 63558.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1440.2, 1108.3, 1017.0, 945.1, 1329.3, 1011.4, 1375.3, 1277.9, 925.9, 1163.8, 886.3, 1310.4, 712.8, 978.6]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [28331.7, 29194.4, 23898.9, 15283.2, 21304.2, 27141.7, 20660.3, 27129.4, 26377.9, 25169.3, 24522.5, 27464.6, 17941.9, 25933.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [5033.3, 5556.1, 7082.4, 4225.2, 5750.3, 4326.7, 5916.9, 4726.0, 5097.7, 4866.7, 4605.0, 4990.0, 3209.7, 5575.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [164944.4, 199293.7, 189399.8, 118589.2, 158304.3, 150997.5, 164263.5, 183755.3, 164704.1, 166424.4, 160106.6, 167240.8, 99984.0, 161543.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.3, 2.2, 1.5, 1.3, 2.2, 1.9, 2.0, 1.8, 2.3, 1.9, 1.7, 1.9, 1.4, 1.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [78144.2, 91648.4, 90392.9, 57216.1, 74792.3, 67475.3, 75554.7, 88334.2, 74124.9, 74004.7, 73302.7, 73786.0, 47677.4, 73816.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1131.9, 1340.4, 1154.4, 679.0, 1138.3, 947.0, 1037.0, 1072.9, 1369.2, 1073.2, 1028.8, 1070.9, 700.9, 959.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [23453.3, 21799.1, 18220.6, 12056.4, 18087.1, 17677.8, 21557.9, 21229.7, 14161.7, 21613.4, 17514.3, 21683.4, 15000.2, 16442.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [3916.3, 3552.1, 3471.8, 3619.8, 5195.7, 4532.1, 4205.6, 3559.9, 2645.5, 3776.2, 2825.3, 4271.2, 2341.8, 2645.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [157341.3, 144619.5, 120989.0, 101507.4, 150427.7, 121616.2, 159568.7, 150116.0, 96330.6, 149562.3, 123789.5, 156912.5, 82767.4, 103855.6]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.6, 1.1, 1.6, 1.3, 1.5, 1.9, 1.7, 1.2, 1.2, 1.1, 1.1, 1.9, 1.3, 1.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [68137.6, 66827.8, 52448.9, 42684.5, 69240.1, 53603.3, 69214.3, 66777.2, 43704.8, 67379.3, 50185.5, 70342.5, 36338.4, 42733.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1127.7, 851.7, 786.2, 667.7, 1018.8, 850.2, 1105.7, 917.5, 635.0, 931.6, 695.8, 1098.1, 731.3, 808.0]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 14
    line [9311.5, 7812.6, 5289.2, 4995.3, 8422.7, 5446.8, 7863.9, 8126.7, 5398.0, 8347.6, 6500.6, 9923.6, 4590.2, 4964.7]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [150273.0, 112911.0, 121416.5, 93176.6, 92457.5, 109726.5, 123348.4, 115901.9, 103908.8, 132788.1, 142111.2, 122558.5, 71863.7, 127667.7]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [4.7, 4.1, 5.3, 4.0, 5.0, 4.4, 5.3, 4.3, 4.9, 4.2, 4.6, 4.8, 4.6, 3.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [372778.1, 373769.6, 336406.2, 234608.4, 336859.0, 355456.5, 406289.8, 307174.1, 350001.0, 310670.4, 277275.8, 341932.5, 254009.4, 302640.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.2, 2.0, 2.6, 2.3, 2.3, 2.8, 2.8, 2.1, 2.7, 2.2, 2.2, 2.2, 2.3, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [195514.6, 187714.9, 176753.5, 161930.8, 213758.4, 208260.8, 230123.5, 185351.1, 176780.3, 185920.8, 167764.0, 220945.9, 157748.2, 126025.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [2.7, 2.2, 2.6, 2.0, 2.3, 2.7, 3.1, 2.3, 2.9, 2.1, 2.1, 2.5, 2.2, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [47787.7, 38098.6, 35356.9, 27495.4, 40907.3, 39896.1, 65219.2, 51444.2, 32242.0, 51050.6, 39680.2, 44737.4, 36847.2, 41433.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [4.7, 3.8, 4.3, 3.0, 4.1, 4.8, 6.2, 3.9, 4.2, 4.2, 3.8, 4.2, 4.0, 4.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [137328.3, 128306.1, 108640.8, 93306.7, 132590.1, 125910.7, 154603.6, 133705.4, 125638.3, 141725.0, 129696.0, 126572.0, 76594.5, 95817.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.1, 1.9, 2.1, 1.5, 1.7, 2.2, 2.6, 1.8, 2.0, 1.7, 1.8, 1.9, 1.9, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [73648.7, 75887.3, 69815.8, 56668.8, 76011.0, 71612.1, 78355.2, 67084.8, 64084.7, 67819.5, 65312.4, 88273.6, 44023.8, 54639.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [2.2, 1.9, 2.3, 1.5, 1.8, 2.4, 2.7, 2.0, 2.0, 1.8, 2.0, 2.4, 2.3, 2.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [11026.1, 16918.2, 15521.5, 9797.7, 9508.7, 9134.8, 13712.0, 12983.7, 15066.2, 12165.5, 9859.2, 12453.5, 7612.8, 13673.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [3.4, 4.1, 3.8, 2.1, 4.3, 2.5, 4.1, 2.6, 4.1, 2.9, 3.4, 2.9, 2.5, 3.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [38312.0, 43711.1, 41478.9, 27276.0, 35788.9, 36953.9, 35829.3, 38013.5, 36344.3, 36905.6, 36849.2, 38545.7, 22190.4, 32164.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.6, 2.3, 1.4, 1.0, 1.9, 1.1, 1.7, 1.4, 1.4, 1.1, 1.3, 1.4, 1.0, 1.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [22879.8, 21158.9, 20669.5, 11234.5, 19247.9, 17048.0, 20987.0, 19918.4, 17534.1, 17975.5, 20171.6, 19571.7, 13753.6, 17986.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [1.6, 2.2, 1.3, 1.1, 1.7, 1.0, 1.5, 1.3, 1.4, 1.3, 1.2, 1.3, 1.1, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [144191.5, 140514.2, 134485.0, 130261.5, 89013.0, 82147.5, 141527.3, 85178.7, 93054.5, 145530.4, 117277.5, 128235.6, 132445.2, 117588.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [11248.1, 10707.8, 10302.5, 10359.6, 6592.8, 7093.9, 10933.7, 6606.9, 8681.5, 13599.3, 17256.9, 10272.1, 12392.1, 9737.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [260366.7, 236326.5, 235406.5, 250096.9, 168151.4, 169761.0, 242563.8, 152194.7, 166721.8, 257583.5, 223945.4, 216295.1, 240725.6, 199900.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.2, 2.7, 2.7, 1.9, 1.6, 1.4, 2.6, 1.7, 2.5, 2.1, 1.7, 2.1, 2.0, 2.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [59382.1, 47163.0, 56325.0, 59974.6, 36771.8, 36674.9, 57452.2, 36385.9, 37691.9, 61528.7, 56220.6, 53356.4, 55997.9, 37737.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [4749.9, 5546.4, 3865.7, 3720.6, 3017.4, 2854.3, 4670.2, 2813.0, 3153.2, 4760.8, 3956.9, 3900.5, 3831.8, 4343.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [34412.2, 36085.4, 37382.1, 20706.1, 32140.0, 26623.2, 30774.8, 32361.7, 33242.0, 29099.6, 30092.4, 32734.4, 20692.2, 29234.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [4669.2, 3198.3, 3252.0, 1930.5, 2902.6, 2928.7, 3946.7, 4051.5, 3081.4, 3046.3, 2902.9, 3750.7, 2243.9, 2713.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [68108.7, 71660.9, 75806.4, 42217.4, 62298.3, 61281.9, 53695.7, 64546.5, 62570.4, 60368.7, 56579.0, 63787.1, 38757.7, 53282.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.1, 1.9, 1.4, 1.1, 2.0, 1.3, 1.7, 1.7, 1.9, 1.2, 1.4, 1.6, 1.1, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [18186.3, 18219.7, 19870.3, 12513.3, 15413.1, 15726.8, 15680.2, 16890.0, 14603.6, 17704.5, 14222.5, 17170.2, 10266.4, 14132.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [905.4, 849.6, 808.8, 547.8, 794.9, 654.1, 763.5, 860.5, 791.5, 798.4, 667.7, 882.1, 475.1, 689.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [13158.0, 8429.4, 10848.0, 11569.4, 11911.3, 8539.4, 15125.1, 10991.3, 5892.3, 8657.8, 8137.4, 12937.7, 9729.8, 11025.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [1280.2, 858.7, 1042.4, 1156.7, 1141.5, 851.7, 1395.7, 1098.2, 629.0, 899.1, 819.0, 1233.5, 943.6, 1117.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [30461.1, 22198.7, 24478.9, 31175.6, 31943.1, 17261.9, 35373.7, 30637.1, 16961.6, 22644.9, 23751.1, 32104.5, 25775.1, 27061.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.2, 1.0, 1.5, 0.8, 1.0, 1.1, 2.3, 1.1, 0.7, 0.7, 0.9, 0.8, 0.8, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [9951.3, 7008.1, 7229.8, 9958.0, 9552.2, 5399.5, 10287.1, 8934.5, 5176.3, 7065.3, 6500.1, 9973.6, 7094.8, 7319.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [295.6, 232.2, 265.3, 275.9, 291.4, 196.9, 362.3, 300.1, 153.3, 231.9, 202.9, 291.7, 239.6, 291.9]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 14
    line [648.8, 451.0, 532.3, 625.2, 352.1, 353.6, 517.7, 294.0, 303.3, 562.7, 478.3, 431.6, 521.0, 271.3]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 14
    line [5245.3, 3804.5, 4306.4, 3519.8, 5135.7, 4590.1, 5414.2, 4531.8, 3249.8, 4401.7, 4133.2, 5643.5, 2722.8, 3484.3]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 14
    line [2780.0, 2903.7, 1969.5, 1580.4, 2830.6, 1939.5, 2595.0, 2923.3, 1532.7, 2950.3, 2072.1, 2967.3, 1327.1, 1710.7]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 14
    line [1566.5, 1082.5, 1636.5, 1120.3, 1667.0, 739.3, 863.9, 1654.3, 1622.4, 1034.5, 1282.9, 895.7, 1359.4, 1297.3]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 14
    line [38.4, 45.2, 34.0, 42.4, 32.4, 36.3, 36.9, 41.1, 31.0, 42.7, 45.4, 44.2, 35.2, 33.6]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 14
    line [260.3, 256.5, 213.5, 172.8, 258.1, 219.1, 269.8, 260.4, 167.3, 261.5, 213.8, 267.3, 143.1, 173.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 14
    line [755372.8, 643335.3, 840593.0, 677052.9, 785834.6, 447036.7, 596510.8, 938603.9, 746247.0, 530871.0, 646434.9, 470872.8, 750707.8, 681638.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 14
    line [450019.9, 386255.9, 516199.7, 409422.1, 470173.7, 268513.9, 351133.1, 563136.9, 462419.6, 318613.6, 381721.1, 289939.0, 456783.4, 403300.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 14
    line [1211615.7, 1025435.3, 1382544.8, 1109463.6, 1309554.5, 724338.0, 964863.9, 1612225.1, 1206519.5, 859505.5, 1057000.9, 747682.4, 1266930.3, 1110597.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 14
    line [2.1, 2.4, 2.5, 2.5, 2.2, 2.3, 3.4, 2.5, 2.2, 2.1, 2.3, 2.0, 2.8, 2.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 14
    line [13279.0, 8339.0, 11562.3, 8141.6, 13210.6, 6162.0, 8838.7, 15537.4, 11593.8, 7516.6, 8968.2, 6856.1, 10803.0, 9590.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [544.4, 463.4, 584.8, 444.6, 569.7, 331.5, 461.1, 620.5, 563.1, 490.7, 564.3, 421.8, 652.6, 636.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 14
    line [121470.1, 79686.1, 103625.3, 127661.2, 100448.7, 106251.2, 106137.2, 131623.8, 94646.0, 115888.9, 127506.7, 129294.6, 100674.6, 87884.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 14
    line [74703.0, 46699.4, 60701.8, 74330.6, 58665.5, 63669.7, 61809.0, 76680.7, 55753.7, 68358.3, 75102.5, 72258.0, 58990.4, 50039.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 14
    line [217228.4, 134954.8, 180781.0, 223302.7, 178084.1, 192467.5, 181373.0, 226362.4, 166216.6, 204595.4, 221204.2, 218412.1, 174601.0, 154482.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.5, 2.4, 2.2, 1.8, 2.0, 2.2, 2.3, 2.3, 1.8, 2.8, 2.0, 2.4, 2.0, 1.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 14
    line [13239.5, 6151.5, 9835.8, 11064.6, 7944.4, 9176.7, 8000.5, 9779.7, 8686.4, 10592.2, 10166.9, 13669.6, 8382.2, 9064.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [343.3, 199.6, 274.7, 328.3, 270.9, 279.1, 287.0, 310.2, 271.2, 330.5, 353.4, 380.4, 295.0, 266.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 14
    line [21378.5, 26026.2, 24174.5, 15497.0, 21738.3, 18653.7, 19957.8, 24248.5, 21634.7, 22269.4, 20117.1, 22155.0, 13976.6, 19123.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 14
    line [10758.2, 12413.2, 12867.8, 7685.3, 9918.1, 9292.0, 9642.4, 11908.8, 9962.5, 10498.9, 10509.3, 10673.4, 6957.1, 9552.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 14
    line [50886.2, 58244.0, 54192.1, 36278.0, 46768.7, 43658.1, 44783.7, 51449.1, 47835.8, 48264.6, 45370.0, 52288.9, 31969.1, 43400.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 14
    line [1.8, 2.2, 1.0, 1.2, 2.3, 1.3, 1.5, 1.4, 1.5, 1.1, 1.3, 1.7, 0.7, 0.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 14
    line [10427.3, 9883.8, 9577.1, 5530.9, 7339.8, 8018.7, 7521.6, 9303.4, 8476.5, 9048.1, 8017.8, 10826.9, 5954.4, 7769.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 14
    line [178.1, 212.9, 196.0, 127.1, 182.7, 156.4, 173.1, 177.3, 168.5, 212.5, 186.0, 215.9, 128.3, 182.5]
```
