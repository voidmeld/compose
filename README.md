# Compose performance

Latest: `b381f7eb3e33ae7e7c65f3ff6f6ffba28848702c` on 2026-12-27T075937Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 4.01 ms | 4.15 ms | +1.5% |
| animate-many/memory/mounted | 2076 KiB | 2076 KiB | -0.0% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 1.27 ms | 1.29 ms | +0.2% |
| animated-navigation.extreme/compose/burst | 4.57 ms | 4.96 ms | -12.6% |
| animated-navigation.extreme/compose/cold | 6.73 ms | 10.91 ms | -19.2% |
| animated-navigation.extreme/compose/counts | 41.04 ms | 41.04 ms | -27.7% |
| animated-navigation.extreme/compose/settle | 0.8 µs | 0.9 µs | +1.8% |
| animated-navigation.extreme/compose/steady | 13.92 ms | 14.14 ms | -28.2% |
| animated-navigation.extreme/compose/teardown | 1.84 ms | 2.46 ms | -18.2% |
| animated-navigation.extreme/memory/mounted | 6511 KiB | 6511 KiB | -0.0% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.extreme/plain/burst | 756.4 µs | 767.0 µs | -30.4% |
| animated-navigation.extreme/plain/cold | 3.84 ms | 5.57 ms | -16.1% |
| animated-navigation.extreme/plain/settle | 0.6 µs | 0.7 µs | +16.0% |
| animated-navigation.extreme/plain/steady | 10.10 ms | 10.29 ms | -26.6% |
| animated-navigation.extreme/plain/teardown | 2.87 ms | 3.24 ms | -7.8% |
| animated-navigation.large/compose/burst | 1.76 ms | 1.87 ms | +14.0% |
| animated-navigation.large/compose/cold | 3.13 ms | 5.78 ms | -0.3% |
| animated-navigation.large/compose/counts | 29.54 ms | 29.54 ms | +15.6% |
| animated-navigation.large/compose/settle | 0.7 µs | 1.3 µs | -26.0% |
| animated-navigation.large/compose/steady | 10.90 ms | 11.56 ms | +18.4% |
| animated-navigation.large/compose/teardown | 910.4 µs | 1.54 ms | -5.9% |
| animated-navigation.large/memory/mounted | 3250 KiB | 3250 KiB | -0.2% |
| animated-navigation.large/memory/teardown | 9 KiB | 9 KiB | — |
| animated-navigation.large/plain/burst | 394.7 µs | 444.3 µs | +9.5% |
| animated-navigation.large/plain/cold | 2.12 ms | 2.78 ms | +24.1% |
| animated-navigation.large/plain/settle | 0.4 µs | 0.5 µs | -58.0% |
| animated-navigation.large/plain/steady | 5.24 ms | 5.36 ms | +12.2% |
| animated-navigation.large/plain/teardown | 904.8 µs | 1.21 ms | -6.9% |
| animated-navigation.medium/compose/burst | 1.09 ms | 1.13 ms | +88.4% |
| animated-navigation.medium/compose/cold | 1.95 ms | 2.85 ms | +82.1% |
| animated-navigation.medium/compose/counts | 18.90 ms | 18.90 ms | +62.1% |
| animated-navigation.medium/compose/settle | 0.5 µs | 0.5 µs | +10.0% |
| animated-navigation.medium/compose/steady | 7.80 ms | 8.03 ms | +86.4% |
| animated-navigation.medium/compose/teardown | 323.4 µs | 409.8 µs | +4.2% |
| animated-navigation.medium/memory/mounted | 1070 KiB | 1070 KiB | -0.7% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.medium/plain/burst | 225.0 µs | 245.9 µs | +53.6% |
| animated-navigation.medium/plain/cold | 511.0 µs | 1.53 ms | +15.4% |
| animated-navigation.medium/plain/settle | 0.4 µs | 0.5 µs | -4.7% |
| animated-navigation.medium/plain/steady | 2.55 ms | 2.59 ms | +46.7% |
| animated-navigation.medium/plain/teardown | 192.4 µs | 256.2 µs | +24.9% |
| branch-swap/compose | 2.34 ms | 4.34 ms | -24.1% |
| branch-swap/memory/mounted | 31 KiB | 31 KiB | +3.3% |
| branch-swap/memory/teardown | 9 KiB | 9 KiB | — |
| branch-swap/plain | 2.24 ms | 3.26 ms | -14.5% |
| cold-mount-100/compose | 610.9 µs | 744.0 µs | -6.8% |
| cold-mount-100/memory/mounted | 2447 KiB | 2447 KiB | +0.0% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 427.8 µs | 846.1 µs | -21.3% |
| cold-mount-1000/compose | 4.78 ms | 8.17 ms | -25.8% |
| cold-mount-1000/memory/mounted | 24035 KiB | 24035 KiB | -0.0% |
| cold-mount-1000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-1000/plain | 3.51 ms | 4.67 ms | -33.4% |
| cold-mount-10000/compose | 64.79 ms | 87.95 ms | -10.9% |
| cold-mount-10000/memory/mounted | 245497 KiB | 245497 KiB | -0.0% |
| cold-mount-10000/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| cold-mount-10000/plain | 45.03 ms | 67.64 ms | -45.6% |
| data-grid.extreme/compose/burst | 779.93 ms | 784.36 ms | +14.8% |
| data-grid.extreme/compose/cold | 459.79 ms | 483.40 ms | +14.8% |
| data-grid.extreme/compose/counts | 1240.59 ms | 1240.59 ms | +1.2% |
| data-grid.extreme/compose/settle | 1.8 µs | 4.6 µs | -22.1% |
| data-grid.extreme/compose/steady | 16.56 ms | 22.77 ms | +77.9% |
| data-grid.extreme/compose/teardown | 1.37 ms | 2.46 ms | +6.9% |
| data-grid.extreme/memory/mounted | 30376 KiB | 30376 KiB | -1.9% |
| data-grid.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| data-grid.extreme/plain/burst | 703.52 ms | 720.74 ms | +20.4% |
| data-grid.extreme/plain/cold | 437.12 ms | 454.23 ms | +25.5% |
| data-grid.extreme/plain/settle | 1.9 µs | 2.1 µs | -22.8% |
| data-grid.extreme/plain/steady | 19.63 ms | 25.69 ms | +56.5% |
| data-grid.extreme/plain/teardown | 550.2 µs | 1.16 ms | +4.2% |
| data-grid.large/compose/burst | 95.77 ms | 100.44 ms | -2.6% |
| data-grid.large/compose/cold | 52.30 ms | 56.48 ms | -0.2% |
| data-grid.large/compose/counts | 166.78 ms | 166.78 ms | -0.0% |
| data-grid.large/compose/settle | 2.1 µs | 15.9 µs | -4.7% |
| data-grid.large/compose/steady | 8.46 ms | 14.66 ms | +7.9% |
| data-grid.large/compose/teardown | 499.4 µs | 1.05 ms | -2.4% |
| data-grid.large/memory/mounted | 7053 KiB | 7053 KiB | +0.1% |
| data-grid.large/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| data-grid.large/plain/burst | 79.95 ms | 83.11 ms | -7.9% |
| data-grid.large/plain/cold | 47.94 ms | 50.93 ms | -6.1% |
| data-grid.large/plain/settle | 2.2 µs | 2.5 µs | -18.8% |
| data-grid.large/plain/steady | 7.89 ms | 10.78 ms | -2.8% |
| data-grid.large/plain/teardown | 194.3 µs | 354.7 µs | -31.2% |
| data-grid.medium/compose/burst | 42.02 ms | 48.77 ms | -17.2% |
| data-grid.medium/compose/cold | 23.27 ms | 24.55 ms | -16.3% |
| data-grid.medium/compose/counts | 86.19 ms | 86.19 ms | -13.3% |
| data-grid.medium/compose/settle | 1.2 µs | 1.7 µs | -15.2% |
| data-grid.medium/compose/steady | 9.20 ms | 12.64 ms | +6.3% |
| data-grid.medium/compose/teardown | 244.8 µs | 342.0 µs | -12.0% |
| data-grid.medium/memory/mounted | 3676 KiB | 3676 KiB | +0.2% |
| data-grid.medium/memory/teardown | 0 KiB | 0 KiB | — |
| data-grid.medium/plain/burst | 35.62 ms | 37.42 ms | -14.9% |
| data-grid.medium/plain/cold | 21.33 ms | 22.04 ms | -16.8% |
| data-grid.medium/plain/settle | 1.5 µs | 1.7 µs | +31.6% |
| data-grid.medium/plain/steady | 4.66 ms | 7.31 ms | -14.1% |
| data-grid.medium/plain/teardown | 78.6 µs | 126.8 µs | -4.7% |
| dense-dashboard.extreme/compose/burst | 15.35 ms | 18.01 ms | +39.5% |
| dense-dashboard.extreme/compose/cold | 497.6 µs | 1.35 ms | +26.0% |
| dense-dashboard.extreme/compose/counts | 22.96 ms | 22.96 ms | +25.6% |
| dense-dashboard.extreme/compose/settle | 1.5 µs | 2.3 µs | +128.5% |
| dense-dashboard.extreme/compose/steady | 820.4 µs | 831.3 µs | +0.2% |
| dense-dashboard.extreme/compose/teardown | 570.7 µs | 636.0 µs | +30.4% |
| dense-dashboard.extreme/memory/mounted | 1315 KiB | 1315 KiB | +0.6% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 7.13 ms | 9.75 ms | +34.6% |
| dense-dashboard.extreme/plain/cold | 215.2 µs | 492.6 µs | +10.3% |
| dense-dashboard.extreme/plain/settle | 0.9 µs | 1.1 µs | +70.6% |
| dense-dashboard.extreme/plain/steady | 114.3 µs | 126.7 µs | +0.7% |
| dense-dashboard.extreme/plain/teardown | 196.3 µs | 300.5 µs | +7.7% |
| dense-dashboard.large/compose/burst | 5.82 ms | 8.06 ms | +17.5% |
| dense-dashboard.large/compose/cold | 255.9 µs | 672.1 µs | +8.4% |
| dense-dashboard.large/compose/counts | 9.20 ms | 9.20 ms | +19.2% |
| dense-dashboard.large/compose/settle | 0.9 µs | 1.1 µs | +6.3% |
| dense-dashboard.large/compose/steady | 629.9 µs | 687.1 µs | +15.1% |
| dense-dashboard.large/compose/teardown | 216.5 µs | 293.9 µs | +26.5% |
| dense-dashboard.large/memory/mounted | 699 KiB | 699 KiB | +1.0% |
| dense-dashboard.large/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| dense-dashboard.large/plain/burst | 1.98 ms | 3.10 ms | -16.6% |
| dense-dashboard.large/plain/cold | 86.7 µs | 311.8 µs | -9.4% |
| dense-dashboard.large/plain/settle | 0.9 µs | 1.2 µs | +110.7% |
| dense-dashboard.large/plain/steady | 95.4 µs | 118.0 µs | +19.5% |
| dense-dashboard.large/plain/teardown | 90.7 µs | 172.2 µs | +2.0% |
| dense-dashboard.medium/compose/burst | 3.00 ms | 4.26 ms | +59.7% |
| dense-dashboard.medium/compose/cold | 214.1 µs | 468.3 µs | +56.3% |
| dense-dashboard.medium/compose/counts | 6.26 ms | 6.26 ms | +36.4% |
| dense-dashboard.medium/compose/settle | 0.5 µs | 0.6 µs | +11.1% |
| dense-dashboard.medium/compose/steady | 995.9 µs | 1.07 ms | +64.7% |
| dense-dashboard.medium/compose/teardown | 123.0 µs | 154.0 µs | +50.1% |
| dense-dashboard.medium/memory/mounted | 338 KiB | 338 KiB | +0.3% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 957.1 µs | 2.33 ms | +30.9% |
| dense-dashboard.medium/plain/cold | 84.5 µs | 324.6 µs | +16.2% |
| dense-dashboard.medium/plain/settle | 0.5 µs | 0.6 µs | +27.0% |
| dense-dashboard.medium/plain/steady | 142.9 µs | 154.5 µs | +62.2% |
| dense-dashboard.medium/plain/teardown | 43.0 µs | 76.2 µs | +37.9% |
| entities-identity-churn-10.extreme/compose/burst | 36.43 ms | 40.31 ms | -27.4% |
| entities-identity-churn-10.extreme/compose/cold | 28.29 ms | 32.76 ms | -10.7% |
| entities-identity-churn-10.extreme/compose/counts | 152.23 ms | 152.23 ms | -27.9% |
| entities-identity-churn-10.extreme/compose/settle | 1.6 µs | 2.5 µs | +5.2% |
| entities-identity-churn-10.extreme/compose/steady | 41.43 ms | 48.81 ms | -17.9% |
| entities-identity-churn-10.extreme/compose/teardown | 1.05 ms | 1.35 ms | -18.3% |
| entities-identity-churn-10.extreme/memory/mounted | 4478 KiB | 4478 KiB | -0.2% |
| entities-identity-churn-10.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 12.73 ms | 19.17 ms | -14.8% |
| entities-identity-churn-10.extreme/plain/cold | 6.07 ms | 11.62 ms | -45.9% |
| entities-identity-churn-10.extreme/plain/settle | 1.2 µs | 1.7 µs | -18.1% |
| entities-identity-churn-10.extreme/plain/steady | 27.42 ms | 34.62 ms | -10.9% |
| entities-identity-churn-10.extreme/plain/teardown | 365.5 µs | 833.3 µs | -13.7% |
| entities-identity-churn-10.large/compose/burst | 9.84 ms | 13.21 ms | -23.4% |
| entities-identity-churn-10.large/compose/cold | 7.22 ms | 10.11 ms | -33.0% |
| entities-identity-churn-10.large/compose/counts | 42.95 ms | 42.95 ms | -15.5% |
| entities-identity-churn-10.large/compose/settle | 0.9 µs | 1.0 µs | -10.2% |
| entities-identity-churn-10.large/compose/steady | 12.00 ms | 14.43 ms | -8.8% |
| entities-identity-churn-10.large/compose/teardown | 271.2 µs | 410.9 µs | -23.6% |
| entities-identity-churn-10.large/memory/mounted | 1825 KiB | 1825 KiB | +0.0% |
| entities-identity-churn-10.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-identity-churn-10.large/plain/burst | 3.33 ms | 4.63 ms | -7.4% |
| entities-identity-churn-10.large/plain/cold | 2.10 ms | 3.52 ms | -27.1% |
| entities-identity-churn-10.large/plain/settle | 0.9 µs | 1.1 µs | +48.9% |
| entities-identity-churn-10.large/plain/steady | 6.93 ms | 9.94 ms | -18.1% |
| entities-identity-churn-10.large/plain/teardown | 80.3 µs | 100.1 µs | -16.5% |
| entities-identity-churn-10.medium/compose/burst | 8.35 ms | 10.09 ms | +42.2% |
| entities-identity-churn-10.medium/compose/cold | 4.89 ms | 8.17 ms | +27.6% |
| entities-identity-churn-10.medium/compose/counts | 39.24 ms | 39.24 ms | +38.7% |
| entities-identity-churn-10.medium/compose/settle | 0.6 µs | 0.9 µs | -35.8% |
| entities-identity-churn-10.medium/compose/steady | 7.95 ms | 9.82 ms | +63.4% |
| entities-identity-churn-10.medium/compose/teardown | 219.2 µs | 257.3 µs | +42.6% |
| entities-identity-churn-10.medium/memory/mounted | 975 KiB | 975 KiB | +0.0% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-10.medium/plain/burst | 2.02 ms | 4.11 ms | +14.8% |
| entities-identity-churn-10.medium/plain/cold | 1.72 ms | 3.38 ms | +19.9% |
| entities-identity-churn-10.medium/plain/settle | 0.6 µs | 0.7 µs | +22.2% |
| entities-identity-churn-10.medium/plain/steady | 5.24 ms | 5.75 ms | +58.6% |
| entities-identity-churn-10.medium/plain/teardown | 54.9 µs | 143.9 µs | +30.2% |
| entities-identity-churn-50.extreme/compose/burst | 36.16 ms | 50.40 ms | +2.3% |
| entities-identity-churn-50.extreme/compose/cold | 18.32 ms | 34.31 ms | -27.4% |
| entities-identity-churn-50.extreme/compose/counts | 221.59 ms | 221.59 ms | -14.7% |
| entities-identity-churn-50.extreme/compose/settle | 1.7 µs | 2.3 µs | +0.6% |
| entities-identity-churn-50.extreme/compose/steady | 115.59 ms | 144.40 ms | -12.3% |
| entities-identity-churn-50.extreme/compose/teardown | 975.0 µs | 1.67 ms | -9.2% |
| entities-identity-churn-50.extreme/memory/mounted | 4506 KiB | 4506 KiB | +0.0% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 13.06 ms | 17.31 ms | -1.8% |
| entities-identity-churn-50.extreme/plain/cold | 4.77 ms | 15.74 ms | -39.1% |
| entities-identity-churn-50.extreme/plain/settle | 1.2 µs | 1.5 µs | -19.4% |
| entities-identity-churn-50.extreme/plain/steady | 53.24 ms | 74.23 ms | -4.0% |
| entities-identity-churn-50.extreme/plain/teardown | 294.5 µs | 522.4 µs | -4.6% |
| entities-identity-churn-50.large/compose/burst | 12.48 ms | 20.17 ms | -37.9% |
| entities-identity-churn-50.large/compose/cold | 9.71 ms | 13.31 ms | -16.7% |
| entities-identity-churn-50.large/compose/counts | 88.24 ms | 88.24 ms | -28.7% |
| entities-identity-churn-50.large/compose/settle | 1.1 µs | 1.4 µs | -33.4% |
| entities-identity-churn-50.large/compose/steady | 43.15 ms | 47.63 ms | -28.1% |
| entities-identity-churn-50.large/compose/teardown | 355.8 µs | 555.8 µs | -40.2% |
| entities-identity-churn-50.large/memory/mounted | 1923 KiB | 1923 KiB | +0.0% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.large/plain/burst | 5.15 ms | 10.77 ms | -18.5% |
| entities-identity-churn-50.large/plain/cold | 1.95 ms | 4.51 ms | -46.8% |
| entities-identity-churn-50.large/plain/settle | 1.1 µs | 1.3 µs | -4.9% |
| entities-identity-churn-50.large/plain/steady | 15.91 ms | 20.97 ms | -22.4% |
| entities-identity-churn-50.large/plain/teardown | 106.4 µs | 197.4 µs | -19.5% |
| entities-identity-churn-50.medium/compose/burst | 8.55 ms | 13.58 ms | +26.9% |
| entities-identity-churn-50.medium/compose/cold | 4.27 ms | 6.13 ms | +11.0% |
| entities-identity-churn-50.medium/compose/counts | 52.75 ms | 52.75 ms | +20.4% |
| entities-identity-churn-50.medium/compose/settle | 1.4 µs | 1.7 µs | -16.1% |
| entities-identity-churn-50.medium/compose/steady | 17.97 ms | 26.96 ms | +7.2% |
| entities-identity-churn-50.medium/compose/teardown | 235.0 µs | 285.0 µs | +4.8% |
| entities-identity-churn-50.medium/memory/mounted | 1069 KiB | 1069 KiB | -0.7% |
| entities-identity-churn-50.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-50.medium/plain/burst | 2.15 ms | 4.64 ms | +3.4% |
| entities-identity-churn-50.medium/plain/cold | 1.69 ms | 4.63 ms | +31.9% |
| entities-identity-churn-50.medium/plain/settle | 1.1 µs | 1.3 µs | +0.1% |
| entities-identity-churn-50.medium/plain/steady | 8.18 ms | 10.90 ms | +5.3% |
| entities-identity-churn-50.medium/plain/teardown | 69.4 µs | 140.7 µs | +15.6% |
| entities-identity-churn.extreme/compose/burst | 48.43 ms | 58.40 ms | +6.8% |
| entities-identity-churn.extreme/compose/cold | 19.90 ms | 35.38 ms | +2.3% |
| entities-identity-churn.extreme/compose/counts | 200.70 ms | 200.70 ms | +7.5% |
| entities-identity-churn.extreme/compose/settle | 2.1 µs | 2.3 µs | +9.5% |
| entities-identity-churn.extreme/compose/steady | 87.98 ms | 94.71 ms | +31.0% |
| entities-identity-churn.extreme/compose/teardown | 1.30 ms | 2.68 ms | -2.5% |
| entities-identity-churn.extreme/memory/mounted | 4831 KiB | 4831 KiB | -0.4% |
| entities-identity-churn.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.extreme/plain/burst | 17.82 ms | 29.49 ms | +17.1% |
| entities-identity-churn.extreme/plain/cold | 5.86 ms | 11.35 ms | -20.0% |
| entities-identity-churn.extreme/plain/settle | 1.8 µs | 2.3 µs | -14.5% |
| entities-identity-churn.extreme/plain/steady | 45.01 ms | 51.38 ms | +52.3% |
| entities-identity-churn.extreme/plain/teardown | 437.8 µs | 787.2 µs | +17.2% |
| entities-identity-churn.large/compose/burst | 15.26 ms | 24.70 ms | +33.1% |
| entities-identity-churn.large/compose/cold | 10.70 ms | 14.61 ms | +34.6% |
| entities-identity-churn.large/compose/counts | 90.71 ms | 90.71 ms | +46.2% |
| entities-identity-churn.large/compose/settle | 1.0 µs | 1.6 µs | -27.7% |
| entities-identity-churn.large/compose/steady | 28.08 ms | 34.83 ms | +52.6% |
| entities-identity-churn.large/compose/teardown | 439.1 µs | 534.7 µs | +39.8% |
| entities-identity-churn.large/memory/mounted | 1808 KiB | 1808 KiB | +0.4% |
| entities-identity-churn.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.large/plain/burst | 4.76 ms | 11.80 ms | +32.4% |
| entities-identity-churn.large/plain/cold | 2.70 ms | 7.13 ms | +14.7% |
| entities-identity-churn.large/plain/settle | 0.7 µs | 1.7 µs | -32.6% |
| entities-identity-churn.large/plain/steady | 14.22 ms | 18.91 ms | +36.9% |
| entities-identity-churn.large/plain/teardown | 121.1 µs | 300.8 µs | +41.1% |
| entities-identity-churn.medium/compose/burst | 5.67 ms | 8.66 ms | -28.1% |
| entities-identity-churn.medium/compose/cold | 3.53 ms | 6.77 ms | -24.6% |
| entities-identity-churn.medium/compose/counts | 28.27 ms | 28.27 ms | -19.3% |
| entities-identity-churn.medium/compose/settle | 0.8 µs | 1.0 µs | -1.2% |
| entities-identity-churn.medium/compose/steady | 10.09 ms | 13.11 ms | -14.9% |
| entities-identity-churn.medium/compose/teardown | 182.6 µs | 262.2 µs | -10.5% |
| entities-identity-churn.medium/memory/mounted | 1026 KiB | 1026 KiB | +0.9% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.medium/plain/burst | 2.07 ms | 4.93 ms | -3.5% |
| entities-identity-churn.medium/plain/cold | 889.0 µs | 2.16 ms | -26.2% |
| entities-identity-churn.medium/plain/settle | 1.0 µs | 1.1 µs | +66.6% |
| entities-identity-churn.medium/plain/steady | 4.48 ms | 6.77 ms | -18.7% |
| entities-identity-churn.medium/plain/teardown | 52.3 µs | 92.5 µs | -1.9% |
| entities-integrated.extreme/compose/burst | 16.81 ms | 21.99 ms | +12.5% |
| entities-integrated.extreme/compose/cold | 74.89 ms | 94.31 ms | -31.4% |
| entities-integrated.extreme/compose/counts | 216.76 ms | 216.76 ms | -28.1% |
| entities-integrated.extreme/compose/settle | 1.2 µs | 1.6 µs | -27.8% |
| entities-integrated.extreme/compose/steady | 63.08 ms | 70.94 ms | -24.8% |
| entities-integrated.extreme/compose/teardown | 38.09 ms | 46.27 ms | -34.1% |
| entities-integrated.extreme/memory/mounted | 43897 KiB | 43897 KiB | -3.1% |
| entities-integrated.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| entities-integrated.extreme/plain/burst | 5.54 ms | 8.70 ms | +7.4% |
| entities-integrated.extreme/plain/cold | 22.79 ms | 27.51 ms | +6.3% |
| entities-integrated.extreme/plain/settle | 1.1 µs | 1.3 µs | -40.1% |
| entities-integrated.extreme/plain/steady | 18.84 ms | 25.59 ms | -13.6% |
| entities-integrated.extreme/plain/teardown | 17.98 ms | 22.56 ms | -26.6% |
| entities-integrated.large/compose/burst | 8.42 ms | 9.81 ms | +45.6% |
| entities-integrated.large/compose/cold | 34.16 ms | 44.24 ms | +3.4% |
| entities-integrated.large/compose/counts | 126.45 ms | 126.45 ms | +14.2% |
| entities-integrated.large/compose/settle | 2.0 µs | 2.5 µs | +13.1% |
| entities-integrated.large/compose/steady | 40.26 ms | 50.22 ms | +13.5% |
| entities-integrated.large/compose/teardown | 16.30 ms | 17.97 ms | +0.5% |
| entities-integrated.large/memory/mounted | 18699 KiB | 18699 KiB | -0.0% |
| entities-integrated.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.large/plain/burst | 2.28 ms | 3.98 ms | +7.1% |
| entities-integrated.large/plain/cold | 7.26 ms | 17.13 ms | +7.3% |
| entities-integrated.large/plain/settle | 1.2 µs | 1.5 µs | -31.9% |
| entities-integrated.large/plain/steady | 11.64 ms | 19.89 ms | -14.9% |
| entities-integrated.large/plain/teardown | 5.81 ms | 6.21 ms | -14.0% |
| entities-integrated.medium/compose/burst | 6.74 ms | 11.69 ms | +53.9% |
| entities-integrated.medium/compose/cold | 21.32 ms | 27.55 ms | +30.5% |
| entities-integrated.medium/compose/counts | 89.00 ms | 89.00 ms | +44.6% |
| entities-integrated.medium/compose/settle | 0.9 µs | 1.5 µs | -28.0% |
| entities-integrated.medium/compose/steady | 34.77 ms | 45.01 ms | +67.1% |
| entities-integrated.medium/compose/teardown | 6.39 ms | 9.37 ms | +14.4% |
| entities-integrated.medium/memory/mounted | 10111 KiB | 10111 KiB | -0.0% |
| entities-integrated.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-integrated.medium/plain/burst | 2.11 ms | 2.77 ms | +41.0% |
| entities-integrated.medium/plain/cold | 4.31 ms | 8.25 ms | +7.6% |
| entities-integrated.medium/plain/settle | 0.7 µs | 0.7 µs | -23.1% |
| entities-integrated.medium/plain/steady | 10.78 ms | 15.19 ms | +56.6% |
| entities-integrated.medium/plain/teardown | 1.94 ms | 2.28 ms | +2.9% |
| entities-relevance-saturated.extreme/compose/burst | 59.06 ms | 77.48 ms | -13.0% |
| entities-relevance-saturated.extreme/compose/cold | 18.90 ms | 30.66 ms | -19.9% |
| entities-relevance-saturated.extreme/compose/counts | 161.25 ms | 161.25 ms | -15.1% |
| entities-relevance-saturated.extreme/compose/settle | 1.8 µs | 2.1 µs | -2.6% |
| entities-relevance-saturated.extreme/compose/steady | 43.74 ms | 66.32 ms | +15.1% |
| entities-relevance-saturated.extreme/compose/teardown | 10.90 ms | 11.47 ms | -7.0% |
| entities-relevance-saturated.extreme/memory/mounted | 13621 KiB | 13621 KiB | +1.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.extreme/plain/burst | 16.07 ms | 26.90 ms | -10.0% |
| entities-relevance-saturated.extreme/plain/cold | 5.50 ms | 15.59 ms | -39.0% |
| entities-relevance-saturated.extreme/plain/settle | 1.7 µs | 2.0 µs | -13.7% |
| entities-relevance-saturated.extreme/plain/steady | 89.05 ms | 98.60 ms | +18.7% |
| entities-relevance-saturated.extreme/plain/teardown | 2.00 ms | 3.54 ms | -46.6% |
| entities-relevance-saturated.large/compose/burst | 22.54 ms | 27.21 ms | -9.1% |
| entities-relevance-saturated.large/compose/cold | 7.10 ms | 10.06 ms | -20.3% |
| entities-relevance-saturated.large/compose/counts | 55.93 ms | 55.93 ms | -16.5% |
| entities-relevance-saturated.large/compose/settle | 1.1 µs | 1.3 µs | -11.6% |
| entities-relevance-saturated.large/compose/steady | 12.05 ms | 19.09 ms | -7.5% |
| entities-relevance-saturated.large/compose/teardown | 2.36 ms | 2.63 ms | -19.1% |
| entities-relevance-saturated.large/memory/mounted | 5427 KiB | 5427 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 9 KiB | 9 KiB | — |
| entities-relevance-saturated.large/plain/burst | 5.21 ms | 9.74 ms | -27.5% |
| entities-relevance-saturated.large/plain/cold | 3.20 ms | 5.23 ms | -14.9% |
| entities-relevance-saturated.large/plain/settle | 1.1 µs | 1.2 µs | -0.4% |
| entities-relevance-saturated.large/plain/steady | 24.62 ms | 28.06 ms | -15.4% |
| entities-relevance-saturated.large/plain/teardown | 636.5 µs | 755.6 µs | -33.4% |
| entities-relevance-saturated.medium/compose/burst | 9.25 ms | 13.76 ms | -32.9% |
| entities-relevance-saturated.medium/compose/cold | 4.72 ms | 6.41 ms | -18.5% |
| entities-relevance-saturated.medium/compose/counts | 25.63 ms | 25.63 ms | -31.4% |
| entities-relevance-saturated.medium/compose/settle | 1.0 µs | 1.2 µs | -12.0% |
| entities-relevance-saturated.medium/compose/steady | 6.85 ms | 11.24 ms | -11.6% |
| entities-relevance-saturated.medium/compose/teardown | 946.3 µs | 1.27 ms | -19.1% |
| entities-relevance-saturated.medium/memory/mounted | 2708 KiB | 2708 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-relevance-saturated.medium/plain/burst | 2.43 ms | 4.09 ms | -28.2% |
| entities-relevance-saturated.medium/plain/cold | 1.89 ms | 4.03 ms | +5.4% |
| entities-relevance-saturated.medium/plain/settle | 0.9 µs | 1.1 µs | +8.3% |
| entities-relevance-saturated.medium/plain/steady | 10.60 ms | 12.85 ms | -41.1% |
| entities-relevance-saturated.medium/plain/teardown | 382.4 µs | 521.5 µs | -20.2% |
| entities-relevance-sweep.extreme/compose/burst | 106.52 ms | 124.80 ms | -20.9% |
| entities-relevance-sweep.extreme/compose/cold | 24.66 ms | 35.37 ms | -21.8% |
| entities-relevance-sweep.extreme/compose/counts | 309.78 ms | 309.78 ms | -24.6% |
| entities-relevance-sweep.extreme/compose/settle | 2.3 µs | 2.8 µs | +27.8% |
| entities-relevance-sweep.extreme/compose/steady | 109.38 ms | 126.12 ms | -16.8% |
| entities-relevance-sweep.extreme/compose/teardown | 12.21 ms | 13.50 ms | -12.0% |
| entities-relevance-sweep.extreme/memory/mounted | 13769 KiB | 13769 KiB | -0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.extreme/plain/burst | 30.49 ms | 35.72 ms | -6.1% |
| entities-relevance-sweep.extreme/plain/cold | 6.57 ms | 12.65 ms | -39.5% |
| entities-relevance-sweep.extreme/plain/settle | 1.6 µs | 2.0 µs | -5.2% |
| entities-relevance-sweep.extreme/plain/steady | 31.49 ms | 40.60 ms | +1.4% |
| entities-relevance-sweep.extreme/plain/teardown | 2.38 ms | 2.97 ms | -33.2% |
| entities-relevance-sweep.large/compose/burst | 34.94 ms | 44.77 ms | -5.3% |
| entities-relevance-sweep.large/compose/cold | 7.39 ms | 11.79 ms | -21.9% |
| entities-relevance-sweep.large/compose/counts | 96.09 ms | 96.09 ms | -7.5% |
| entities-relevance-sweep.large/compose/settle | 1.1 µs | 1.3 µs | -27.3% |
| entities-relevance-sweep.large/compose/steady | 33.06 ms | 43.62 ms | -10.2% |
| entities-relevance-sweep.large/compose/teardown | 2.51 ms | 3.16 ms | -17.9% |
| entities-relevance-sweep.large/memory/mounted | 5532 KiB | 5532 KiB | -0.1% |
| entities-relevance-sweep.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-relevance-sweep.large/plain/burst | 7.32 ms | 10.99 ms | -12.6% |
| entities-relevance-sweep.large/plain/cold | 2.23 ms | 4.71 ms | -37.4% |
| entities-relevance-sweep.large/plain/settle | 1.1 µs | 1.1 µs | +8.5% |
| entities-relevance-sweep.large/plain/steady | 7.43 ms | 15.20 ms | -8.8% |
| entities-relevance-sweep.large/plain/teardown | 614.2 µs | 1.01 ms | -40.9% |
| entities-relevance-sweep.medium/compose/burst | 14.50 ms | 16.63 ms | -18.9% |
| entities-relevance-sweep.medium/compose/cold | 3.14 ms | 6.36 ms | -30.1% |
| entities-relevance-sweep.medium/compose/counts | 46.01 ms | 46.01 ms | -17.2% |
| entities-relevance-sweep.medium/compose/settle | 1.0 µs | 1.1 µs | -25.5% |
| entities-relevance-sweep.medium/compose/steady | 13.64 ms | 18.12 ms | -14.8% |
| entities-relevance-sweep.medium/compose/teardown | 832.6 µs | 966.5 µs | -27.4% |
| entities-relevance-sweep.medium/memory/mounted | 2773 KiB | 2773 KiB | +0.3% |
| entities-relevance-sweep.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 2.68 ms | 6.01 ms | -31.7% |
| entities-relevance-sweep.medium/plain/cold | 1.02 ms | 2.13 ms | -51.9% |
| entities-relevance-sweep.medium/plain/settle | 0.9 µs | 0.9 µs | -5.4% |
| entities-relevance-sweep.medium/plain/steady | 3.03 ms | 4.51 ms | -24.8% |
| entities-relevance-sweep.medium/plain/teardown | 293.5 µs | 626.6 µs | -39.4% |
| entity-labels-sparse.extreme/compose/burst | 26.62 ms | 30.12 ms | +32.2% |
| entity-labels-sparse.extreme/compose/cold | 21.04 ms | 27.46 ms | +3.5% |
| entity-labels-sparse.extreme/compose/counts | 86.22 ms | 86.22 ms | +4.2% |
| entity-labels-sparse.extreme/compose/settle | 1.6 µs | 2.0 µs | -9.2% |
| entity-labels-sparse.extreme/compose/steady | 2.75 ms | 3.30 ms | +12.0% |
| entity-labels-sparse.extreme/compose/teardown | 11.76 ms | 12.43 ms | +13.0% |
| entity-labels-sparse.extreme/memory/mounted | 12717 KiB | 12717 KiB | +0.1% |
| entity-labels-sparse.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.extreme/plain/burst | 6.97 ms | 11.33 ms | -8.7% |
| entity-labels-sparse.extreme/plain/cold | 7.43 ms | 10.81 ms | +5.2% |
| entity-labels-sparse.extreme/plain/settle | 1.2 µs | 1.4 µs | -8.5% |
| entity-labels-sparse.extreme/plain/steady | 873.3 µs | 1.10 ms | +25.6% |
| entity-labels-sparse.extreme/plain/teardown | 5.88 ms | 6.42 ms | +8.7% |
| entity-labels-sparse.large/compose/burst | 11.40 ms | 14.47 ms | +6.0% |
| entity-labels-sparse.large/compose/cold | 8.73 ms | 13.36 ms | -15.6% |
| entity-labels-sparse.large/compose/counts | 33.65 ms | 33.65 ms | +4.3% |
| entity-labels-sparse.large/compose/settle | 1.3 µs | 1.8 µs | -20.3% |
| entity-labels-sparse.large/compose/steady | 1.42 ms | 1.72 ms | -2.9% |
| entity-labels-sparse.large/compose/teardown | 3.86 ms | 5.04 ms | -5.4% |
| entity-labels-sparse.large/memory/mounted | 6587 KiB | 6587 KiB | -0.1% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.large/plain/burst | 3.75 ms | 5.43 ms | +19.4% |
| entity-labels-sparse.large/plain/cold | 2.92 ms | 5.10 ms | -33.2% |
| entity-labels-sparse.large/plain/settle | 1.0 µs | 1.4 µs | +47.8% |
| entity-labels-sparse.large/plain/steady | 398.2 µs | 485.1 µs | +7.3% |
| entity-labels-sparse.large/plain/teardown | 1.79 ms | 2.15 ms | +5.5% |
| entity-labels-sparse.medium/compose/burst | 4.98 ms | 6.36 ms | +8.5% |
| entity-labels-sparse.medium/compose/cold | 5.70 ms | 10.12 ms | +31.8% |
| entity-labels-sparse.medium/compose/counts | 25.76 ms | 25.76 ms | +63.1% |
| entity-labels-sparse.medium/compose/settle | 1.2 µs | 1.7 µs | +98.3% |
| entity-labels-sparse.medium/compose/steady | 685.4 µs | 891.5 µs | +14.8% |
| entity-labels-sparse.medium/compose/teardown | 1.48 ms | 1.73 ms | +25.1% |
| entity-labels-sparse.medium/memory/mounted | 2921 KiB | 2921 KiB | -0.3% |
| entity-labels-sparse.medium/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entity-labels-sparse.medium/plain/burst | 2.07 ms | 4.10 ms | +72.8% |
| entity-labels-sparse.medium/plain/cold | 1.84 ms | 3.23 ms | +10.5% |
| entity-labels-sparse.medium/plain/settle | 0.6 µs | 1.3 µs | +22.4% |
| entity-labels-sparse.medium/plain/steady | 178.7 µs | 199.6 µs | +9.0% |
| entity-labels-sparse.medium/plain/teardown | 587.1 µs | 710.0 µs | +30.3% |
| entity-labels.extreme/compose/burst | 24.83 ms | 31.00 ms | -13.9% |
| entity-labels.extreme/compose/cold | 15.09 ms | 21.36 ms | -38.6% |
| entity-labels.extreme/compose/counts | 83.05 ms | 83.05 ms | -34.2% |
| entity-labels.extreme/compose/settle | 1.2 µs | 1.4 µs | -36.3% |
| entity-labels.extreme/compose/steady | 13.27 ms | 15.82 ms | -30.8% |
| entity-labels.extreme/compose/teardown | 10.10 ms | 12.41 ms | -27.2% |
| entity-labels.extreme/memory/mounted | 13429 KiB | 13429 KiB | +0.1% |
| entity-labels.extreme/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entity-labels.extreme/plain/burst | 6.09 ms | 9.15 ms | -19.6% |
| entity-labels.extreme/plain/cold | 5.96 ms | 8.38 ms | -21.1% |
| entity-labels.extreme/plain/settle | 1.0 µs | 1.1 µs | +1.4% |
| entity-labels.extreme/plain/steady | 753.6 µs | 894.5 µs | -0.8% |
| entity-labels.extreme/plain/teardown | 5.11 ms | 5.67 ms | -14.4% |
| entity-labels.large/compose/burst | 13.18 ms | 15.88 ms | +19.0% |
| entity-labels.large/compose/cold | 9.42 ms | 16.50 ms | +15.3% |
| entity-labels.large/compose/counts | 49.89 ms | 49.89 ms | +7.6% |
| entity-labels.large/compose/settle | 1.4 µs | 1.6 µs | -2.1% |
| entity-labels.large/compose/steady | 7.71 ms | 9.05 ms | +16.9% |
| entity-labels.large/compose/teardown | 4.54 ms | 5.08 ms | +15.2% |
| entity-labels.large/memory/mounted | 6977 KiB | 6977 KiB | +0.2% |
| entity-labels.large/memory/teardown | 1 KiB | 1 KiB | — |
| entity-labels.large/plain/burst | 3.04 ms | 6.55 ms | -19.6% |
| entity-labels.large/plain/cold | 3.61 ms | 5.32 ms | +6.0% |
| entity-labels.large/plain/settle | 0.9 µs | 1.0 µs | +18.4% |
| entity-labels.large/plain/steady | 418.9 µs | 517.4 µs | +45.0% |
| entity-labels.large/plain/teardown | 1.84 ms | 2.08 ms | +17.0% |
| entity-labels.medium/compose/burst | 3.65 ms | 4.92 ms | -29.1% |
| entity-labels.medium/compose/cold | 3.62 ms | 4.82 ms | -16.5% |
| entity-labels.medium/compose/counts | 16.70 ms | 16.70 ms | -16.6% |
| entity-labels.medium/compose/settle | 0.8 µs | 1.0 µs | -4.1% |
| entity-labels.medium/compose/steady | 3.05 ms | 3.29 ms | -19.3% |
| entity-labels.medium/compose/teardown | 1.13 ms | 1.48 ms | -21.8% |
| entity-labels.medium/memory/mounted | 3089 KiB | 3089 KiB | +0.3% |
| entity-labels.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels.medium/plain/burst | 957.2 µs | 2.70 ms | -19.1% |
| entity-labels.medium/plain/cold | 1.22 ms | 2.39 ms | -15.2% |
| entity-labels.medium/plain/settle | 0.7 µs | 0.9 µs | +72.3% |
| entity-labels.medium/plain/steady | 149.3 µs | 196.0 µs | -10.7% |
| entity-labels.medium/plain/teardown | 418.2 µs | 643.4 µs | -2.9% |
| events/compose | 6.94 ms | 10.56 ms | -21.6% |
| events/memory/mounted | 2 KiB | 2 KiB | — |
| events/memory/teardown | 1 KiB | 1 KiB | — |
| events/plain | 6.79 ms | 9.48 ms | -29.5% |
| inspector.extreme/compose/burst | 5.64 ms | 6.18 ms | -11.8% |
| inspector.extreme/compose/cold | 12.72 ms | 20.18 ms | -30.2% |
| inspector.extreme/compose/counts | 25.99 ms | 25.99 ms | -19.1% |
| inspector.extreme/compose/settle | 1.1 µs | 1.3 µs | +8.5% |
| inspector.extreme/compose/steady | 161.5 µs | 205.9 µs | -19.0% |
| inspector.extreme/compose/teardown | 1.98 ms | 2.31 ms | -14.5% |
| inspector.extreme/memory/mounted | 18671 KiB | 18671 KiB | +0.1% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| inspector.extreme/plain/burst | 1.19 ms | 1.48 ms | -10.5% |
| inspector.extreme/plain/cold | 5.62 ms | 6.80 ms | -22.3% |
| inspector.extreme/plain/settle | 0.8 µs | 1.1 µs | +40.5% |
| inspector.extreme/plain/steady | 64.4 µs | 87.8 µs | +1.6% |
| inspector.extreme/plain/teardown | 4.59 ms | 4.98 ms | -5.4% |
| inspector.large/compose/burst | 2.19 ms | 2.80 ms | -42.2% |
| inspector.large/compose/cold | 5.56 ms | 8.27 ms | -38.5% |
| inspector.large/compose/counts | 16.15 ms | 16.15 ms | -19.1% |
| inspector.large/compose/settle | 0.9 µs | 1.1 µs | +12.7% |
| inspector.large/compose/steady | 144.6 µs | 180.7 µs | -37.1% |
| inspector.large/compose/teardown | 904.0 µs | 1.36 ms | -31.9% |
| inspector.large/memory/mounted | 6669 KiB | 6669 KiB | +0.0% |
| inspector.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| inspector.large/plain/burst | 477.0 µs | 635.8 µs | -43.0% |
| inspector.large/plain/cold | 2.33 ms | 4.02 ms | -25.3% |
| inspector.large/plain/settle | 0.5 µs | 0.8 µs | -0.2% |
| inspector.large/plain/steady | 55.1 µs | 79.3 µs | -25.5% |
| inspector.large/plain/teardown | 1.40 ms | 1.69 ms | -17.3% |
| inspector.medium/compose/burst | 1.10 ms | 1.39 ms | +3.8% |
| inspector.medium/compose/cold | 2.19 ms | 4.62 ms | +15.9% |
| inspector.medium/compose/counts | 5.72 ms | 5.72 ms | +15.9% |
| inspector.medium/compose/settle | 0.6 µs | 1.1 µs | +54.9% |
| inspector.medium/compose/steady | 167.9 µs | 218.5 µs | +9.6% |
| inspector.medium/compose/teardown | 399.2 µs | 688.9 µs | +17.8% |
| inspector.medium/memory/mounted | 1908 KiB | 1908 KiB | -0.8% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| inspector.medium/plain/burst | 191.5 µs | 209.8 µs | -3.6% |
| inspector.medium/plain/cold | 818.6 µs | 2.66 ms | +3.3% |
| inspector.medium/plain/settle | 0.3 µs | 0.5 µs | -18.2% |
| inspector.medium/plain/steady | 47.7 µs | 75.8 µs | -5.5% |
| inspector.medium/plain/teardown | 297.2 µs | 449.4 µs | -5.6% |
| keyed-append/compose | 729.3 µs | 1.15 ms | -9.5% |
| keyed-append/memory/mounted | 2305 KiB | 2305 KiB | -0.3% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-append/plain | 1.12 ms | 1.67 ms | +13.1% |
| keyed-insert/compose | 2.54 ms | 3.13 ms | +49.9% |
| keyed-insert/memory/mounted | 2306 KiB | 2306 KiB | +0.0% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-insert/plain | 1.71 ms | 2.38 ms | +38.2% |
| keyed-prepend/compose | 2.36 ms | 2.68 ms | -26.6% |
| keyed-prepend/memory/mounted | 2305 KiB | 2305 KiB | +0.0% |
| keyed-prepend/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-prepend/plain | 1.31 ms | 1.48 ms | -10.0% |
| keyed-remove/compose | 1.46 ms | 1.95 ms | -41.7% |
| keyed-remove/memory/mounted | 2309 KiB | 2309 KiB | +0.0% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-remove/plain | 1.13 ms | 1.60 ms | -39.3% |
| keyed-replace/compose | 42.09 ms | 49.05 ms | +5.8% |
| keyed-replace/memory/mounted | 2349 KiB | 2349 KiB | -0.3% |
| keyed-replace/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-replace/plain | 22.88 ms | 30.45 ms | +10.5% |
| keyed-reverse/compose | 2.84 ms | 3.00 ms | +65.9% |
| keyed-reverse/memory/mounted | 2325 KiB | 2325 KiB | +0.3% |
| keyed-reverse/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-reverse/plain | 1.40 ms | 1.55 ms | +51.0% |
| keyed-rotate/compose | 1.57 ms | 1.72 ms | +6.7% |
| keyed-rotate/memory/mounted | 2325 KiB | 2325 KiB | +0.3% |
| keyed-rotate/memory/teardown | 9 KiB | 9 KiB | — |
| keyed-rotate/plain | 985.9 µs | 1.13 ms | +28.7% |
| keyed-shuffle/compose | 2.24 ms | 2.42 ms | +2.6% |
| keyed-shuffle/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.19 ms | 1.28 ms | +6.6% |
| mount-cycles/compose | 15.36 ms | 28.99 ms | -9.2% |
| mount-cycles/memory/mounted | 2 KiB | 2 KiB | -80.0% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/plain | 15.35 ms | 16.09 ms | +7.1% |
| mount-dispose/compose | 7.38 ms | 10.27 ms | -20.7% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | -50.0% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| mount-dispose/plain | 5.46 ms | 7.96 ms | -26.2% |
| ordered-window-scroll/compose | 162.9 µs | 177.8 µs | -35.2% |
| ordered-window-scroll/memory/mounted | 1189 KiB | 1189 KiB | +0.7% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/compose | 7.20 ms | 9.92 ms | +3.7% |
| projection-keyed-append-500/memory/mounted | 3418 KiB | 3418 KiB | +0.0% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/plain | 2.28 ms | 4.23 ms | -6.2% |
| projection-observe-100/compose | 852.1 µs | 1.23 ms | -33.6% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +12.1% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 896.8 µs | 937.8 µs | -20.4% |
| projection-selection-500/memory/mounted | 4334 KiB | 4334 KiB | -0.2% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/plain | 120.5 µs | 146.0 µs | -15.7% |
| scene-2d.extreme/compose/burst | 16.91 ms | 22.91 ms | -30.3% |
| scene-2d.extreme/compose/cold | 6.59 ms | 15.39 ms | -43.0% |
| scene-2d.extreme/compose/counts | 141.01 ms | 141.01 ms | -18.8% |
| scene-2d.extreme/compose/settle | 1.0 µs | 1.3 µs | -46.9% |
| scene-2d.extreme/compose/steady | 55.98 ms | 68.76 ms | -20.4% |
| scene-2d.extreme/compose/teardown | 694.0 µs | 973.1 µs | -42.5% |
| scene-2d.extreme/memory/mounted | 10249 KiB | 10249 KiB | +0.0% |
| scene-2d.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| scene-2d.extreme/plain/burst | 4.88 ms | 9.11 ms | -49.4% |
| scene-2d.extreme/plain/cold | 909.4 µs | 2.11 ms | -34.1% |
| scene-2d.extreme/plain/settle | 1.1 µs | 1.2 µs | -32.0% |
| scene-2d.extreme/plain/steady | 33.77 ms | 35.92 ms | -19.4% |
| scene-2d.extreme/plain/teardown | 324.3 µs | 421.4 µs | -40.0% |
| scene-2d.large/compose/burst | 19.50 ms | 25.88 ms | -37.6% |
| scene-2d.large/compose/cold | 4.18 ms | 8.69 ms | -20.3% |
| scene-2d.large/compose/counts | 136.95 ms | 136.95 ms | -32.4% |
| scene-2d.large/compose/settle | 1.6 µs | 2.0 µs | +14.9% |
| scene-2d.large/compose/steady | 57.13 ms | 66.48 ms | -37.5% |
| scene-2d.large/compose/teardown | 964.1 µs | 1.60 ms | -14.4% |
| scene-2d.large/memory/mounted | 4271 KiB | 4271 KiB | -0.4% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.large/plain/burst | 5.19 ms | 7.11 ms | -42.8% |
| scene-2d.large/plain/cold | 1.63 ms | 1.90 ms | -31.5% |
| scene-2d.large/plain/settle | 1.2 µs | 1.6 µs | -15.1% |
| scene-2d.large/plain/steady | 35.94 ms | 38.92 ms | -31.4% |
| scene-2d.large/plain/teardown | 359.4 µs | 647.0 µs | -47.0% |
| scene-2d.medium/compose/burst | 13.37 ms | 16.22 ms | -29.1% |
| scene-2d.medium/compose/cold | 2.24 ms | 3.56 ms | -31.8% |
| scene-2d.medium/compose/counts | 90.53 ms | 90.53 ms | -27.2% |
| scene-2d.medium/compose/settle | 1.0 µs | 1.1 µs | -33.3% |
| scene-2d.medium/compose/steady | 39.57 ms | 41.28 ms | -22.4% |
| scene-2d.medium/compose/teardown | 594.4 µs | 883.5 µs | -37.1% |
| scene-2d.medium/memory/mounted | 2366 KiB | 2366 KiB | +0.7% |
| scene-2d.medium/memory/teardown | 1 KiB | 1 KiB | — |
| scene-2d.medium/plain/burst | 4.30 ms | 5.84 ms | -31.6% |
| scene-2d.medium/plain/cold | 1.46 ms | 2.25 ms | -2.6% |
| scene-2d.medium/plain/settle | 0.9 µs | 1.1 µs | -19.1% |
| scene-2d.medium/plain/steady | 25.51 ms | 27.34 ms | -20.9% |
| scene-2d.medium/plain/teardown | 325.4 µs | 374.9 µs | -14.3% |
| scene-3d/compose | 4.62 ms | 5.93 ms | -32.0% |
| scene-3d/memory/mounted | 1357 KiB | 1357 KiB | +0.0% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | — |
| scene-3d/plain | 2.58 ms | 3.44 ms | -16.4% |
| session-cycle.extreme/compose/burst | 81.97 ms | 117.47 ms | -24.1% |
| session-cycle.extreme/compose/cold | 3.9 µs | 5.8 µs | -0.3% |
| session-cycle.extreme/compose/counts | 283.08 ms | 283.08 ms | -10.4% |
| session-cycle.extreme/compose/settle | 1.6 µs | 1.9 µs | -20.4% |
| session-cycle.extreme/compose/steady | 167.23 ms | 192.99 ms | -12.8% |
| session-cycle.extreme/compose/teardown | 1.5 µs | 2.1 µs | -31.9% |
| session-cycle.extreme/memory/mounted | 10 KiB | 10 KiB | -44.4% |
| session-cycle.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.extreme/plain/burst | 83.25 ms | 134.84 ms | -21.6% |
| session-cycle.extreme/plain/cold | 3.1 µs | 4.1 µs | -33.8% |
| session-cycle.extreme/plain/settle | 1.4 µs | 1.9 µs | -36.4% |
| session-cycle.extreme/plain/steady | 169.95 ms | 203.83 ms | -13.6% |
| session-cycle.extreme/plain/teardown | 1.3 µs | 2.1 µs | -37.5% |
| session-cycle.large/compose/burst | 28.19 ms | 45.22 ms | -42.3% |
| session-cycle.large/compose/cold | 3.2 µs | 3.5 µs | -24.0% |
| session-cycle.large/compose/counts | 84.10 ms | 84.10 ms | -13.9% |
| session-cycle.large/compose/settle | 1.3 µs | 1.9 µs | -22.1% |
| session-cycle.large/compose/steady | 56.44 ms | 66.01 ms | -1.0% |
| session-cycle.large/compose/teardown | 1.1 µs | 1.3 µs | -42.5% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.large/memory/teardown | 1 KiB | 1 KiB | — |
| session-cycle.large/plain/burst | 30.15 ms | 48.97 ms | -29.1% |
| session-cycle.large/plain/cold | 2.3 µs | 2.8 µs | -48.7% |
| session-cycle.large/plain/settle | 1.2 µs | 1.6 µs | -35.5% |
| session-cycle.large/plain/steady | 47.77 ms | 73.40 ms | -14.2% |
| session-cycle.large/plain/teardown | 1.1 µs | 1.4 µs | -38.8% |
| session-cycle.medium/compose/burst | 7.66 ms | 14.82 ms | -53.0% |
| session-cycle.medium/compose/cold | 2.2 µs | 4.6 µs | -39.6% |
| session-cycle.medium/compose/counts | 30.98 ms | 30.98 ms | -27.6% |
| session-cycle.medium/compose/settle | 0.9 µs | 1.2 µs | -31.3% |
| session-cycle.medium/compose/steady | 14.63 ms | 26.87 ms | -23.4% |
| session-cycle.medium/compose/teardown | 1.0 µs | 1.2 µs | -42.5% |
| session-cycle.medium/memory/mounted | 10 KiB | 10 KiB | +0.0% |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/plain/burst | 10.31 ms | 14.48 ms | -16.2% |
| session-cycle.medium/plain/cold | 2.5 µs | 3.1 µs | -36.2% |
| session-cycle.medium/plain/settle | 1.0 µs | 1.4 µs | -25.4% |
| session-cycle.medium/plain/steady | 11.72 ms | 17.66 ms | -27.9% |
| session-cycle.medium/plain/teardown | 0.9 µs | 1.3 µs | -30.5% |
| spatial-scene.extreme/compose/burst | 107.35 ms | 120.36 ms | +8.2% |
| spatial-scene.extreme/compose/cold | 10.20 ms | 19.03 ms | -23.0% |
| spatial-scene.extreme/compose/counts | 191.72 ms | 191.72 ms | +9.0% |
| spatial-scene.extreme/compose/settle | 1.9 µs | 2.5 µs | -2.5% |
| spatial-scene.extreme/compose/steady | 40.00 ms | 49.36 ms | +4.6% |
| spatial-scene.extreme/compose/teardown | 3.96 ms | 6.41 ms | +2.7% |
| spatial-scene.extreme/memory/mounted | 7027 KiB | 7027 KiB | +18.7% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.extreme/plain/burst | 50.29 ms | 63.16 ms | +22.6% |
| spatial-scene.extreme/plain/cold | 2.95 ms | 6.52 ms | +23.4% |
| spatial-scene.extreme/plain/settle | 2.0 µs | 2.7 µs | +0.2% |
| spatial-scene.extreme/plain/steady | 57.29 ms | 62.36 ms | +6.5% |
| spatial-scene.extreme/plain/teardown | 2.17 ms | 3.33 ms | +111.5% |
| spatial-scene.large/compose/burst | 26.27 ms | 31.00 ms | -28.0% |
| spatial-scene.large/compose/cold | 2.74 ms | 3.73 ms | -15.5% |
| spatial-scene.large/compose/counts | 49.58 ms | 49.58 ms | -29.9% |
| spatial-scene.large/compose/settle | 1.0 µs | 1.5 µs | -15.6% |
| spatial-scene.large/compose/steady | 13.68 ms | 14.97 ms | -28.8% |
| spatial-scene.large/compose/teardown | 659.3 µs | 1.48 ms | -21.6% |
| spatial-scene.large/memory/mounted | 1848 KiB | 1848 KiB | -0.1% |
| spatial-scene.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.large/plain/burst | 9.21 ms | 13.27 ms | -37.2% |
| spatial-scene.large/plain/cold | 753.2 µs | 2.13 ms | -30.2% |
| spatial-scene.large/plain/settle | 1.1 µs | 1.3 µs | +3.8% |
| spatial-scene.large/plain/steady | 16.70 ms | 18.20 ms | -30.3% |
| spatial-scene.large/plain/teardown | 284.7 µs | 452.1 µs | -9.1% |
| spatial-scene.medium/compose/burst | 12.21 ms | 13.48 ms | +65.3% |
| spatial-scene.medium/compose/cold | 1.21 ms | 2.13 ms | +29.2% |
| spatial-scene.medium/compose/counts | 35.10 ms | 35.10 ms | +45.9% |
| spatial-scene.medium/compose/settle | 0.6 µs | 0.7 µs | -60.3% |
| spatial-scene.medium/compose/steady | 10.04 ms | 10.99 ms | +63.1% |
| spatial-scene.medium/compose/teardown | 281.7 µs | 326.0 µs | +10.8% |
| spatial-scene.medium/memory/mounted | 741 KiB | 741 KiB | +0.0% |
| spatial-scene.medium/memory/teardown | 8 KiB | 8 KiB | — |
| spatial-scene.medium/plain/burst | 4.13 ms | 5.34 ms | -1.0% |
| spatial-scene.medium/plain/cold | 396.9 µs | 662.7 µs | +19.8% |
| spatial-scene.medium/plain/settle | 0.6 µs | 0.8 µs | -54.8% |
| spatial-scene.medium/plain/steady | 9.23 ms | 10.66 ms | +39.2% |
| spatial-scene.medium/plain/teardown | 99.3 µs | 120.2 µs | -4.4% |
| status-panel/compose | 375.5 µs | 399.2 µs | +6.9% |
| status-panel/memory/mounted | 51 KiB | 51 KiB | +21.4% |
| status-panel/memory/teardown | 1 KiB | 1 KiB | — |
| status-panel/plain | 60.7 µs | 169.6 µs | +1.7% |
| unwind/compose | 3.15 ms | 5.11 ms | -27.9% |
| unwind/memory/mounted | 2 KiB | 2 KiB | +100.0% |
| unwind/memory/teardown | 1 KiB | 1 KiB | — |
| unwind/plain | 2.44 ms | 2.97 ms | +11.5% |
| update-batched/compose | 1.30 ms | 1.33 ms | -22.2% |
| update-batched/memory/mounted | 2017 KiB | 2017 KiB | +0.4% |
| update-batched/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-batched/plain | 570.4 µs | 592.3 µs | -13.3% |
| update-fanout/compose | 1.24 ms | 1.35 ms | +1.3% |
| update-fanout/memory/mounted | 1982 KiB | 1982 KiB | -0.4% |
| update-fanout/memory/teardown | 1 KiB | 1 KiB | — |
| update-fanout/plain | 675.9 µs | 998.0 µs | +0.9% |
| update-leaf/compose | 31.8 µs | 49.9 µs | -3.6% |
| update-leaf/memory/mounted | 3027 KiB | 3027 KiB | +0.5% |
| update-leaf/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| update-leaf/plain | 15.1 µs | 17.4 µs | +15.6% |
| update-repeated/compose | 171.2 µs | 187.8 µs | -22.7% |
| update-repeated/memory/mounted | 16 KiB | 16 KiB | -5.9% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | — |
| update-repeated/plain | 27.3 µs | 28.0 µs | -11.0% |
| virtual-filtered-list.extreme/compose/burst | 809.84 ms | 842.53 ms | +17.3% |
| virtual-filtered-list.extreme/compose/cold | 481.17 ms | 516.27 ms | +17.4% |
| virtual-filtered-list.extreme/compose/counts | 1314.60 ms | 1314.60 ms | +23.9% |
| virtual-filtered-list.extreme/compose/settle | 2.3 µs | 2.9 µs | +38.6% |
| virtual-filtered-list.extreme/compose/steady | 10.76 ms | 18.28 ms | -2.9% |
| virtual-filtered-list.extreme/compose/teardown | 539.1 µs | 1.04 ms | +2.4% |
| virtual-filtered-list.extreme/memory/mounted | 29147 KiB | 29147 KiB | +0.2% |
| virtual-filtered-list.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| virtual-filtered-list.extreme/plain/burst | 753.78 ms | 789.69 ms | +19.4% |
| virtual-filtered-list.extreme/plain/cold | 480.27 ms | 485.97 ms | +23.3% |
| virtual-filtered-list.extreme/plain/settle | 2.4 µs | 2.9 µs | +4.3% |
| virtual-filtered-list.extreme/plain/steady | 9.25 ms | 13.60 ms | +11.6% |
| virtual-filtered-list.extreme/plain/teardown | 169.0 µs | 391.7 µs | +8.5% |
| virtual-filtered-list.large/compose/burst | 84.36 ms | 87.21 ms | -17.9% |
| virtual-filtered-list.large/compose/cold | 49.60 ms | 54.10 ms | -19.1% |
| virtual-filtered-list.large/compose/counts | 152.35 ms | 152.35 ms | -14.7% |
| virtual-filtered-list.large/compose/settle | 1.1 µs | 1.8 µs | -38.8% |
| virtual-filtered-list.large/compose/steady | 8.80 ms | 11.64 ms | -14.0% |
| virtual-filtered-list.large/compose/teardown | 245.1 µs | 297.4 µs | -19.7% |
| virtual-filtered-list.large/memory/mounted | 6524 KiB | 6524 KiB | +0.0% |
| virtual-filtered-list.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.large/plain/burst | 74.96 ms | 76.48 ms | -15.9% |
| virtual-filtered-list.large/plain/cold | 48.03 ms | 50.49 ms | -14.2% |
| virtual-filtered-list.large/plain/settle | 1.3 µs | 1.6 µs | -25.0% |
| virtual-filtered-list.large/plain/steady | 4.49 ms | 6.08 ms | -34.6% |
| virtual-filtered-list.large/plain/teardown | 106.1 µs | 125.6 µs | +25.2% |
| virtual-filtered-list.medium/compose/burst | 16.69 ms | 20.25 ms | -31.5% |
| virtual-filtered-list.medium/compose/cold | 8.02 ms | 10.01 ms | -35.3% |
| virtual-filtered-list.medium/compose/counts | 37.51 ms | 37.51 ms | -36.4% |
| virtual-filtered-list.medium/compose/settle | 0.8 µs | 1.0 µs | -40.4% |
| virtual-filtered-list.medium/compose/steady | 8.12 ms | 9.98 ms | -34.5% |
| virtual-filtered-list.medium/compose/teardown | 155.3 µs | 354.5 µs | -34.3% |
| virtual-filtered-list.medium/memory/mounted | 1650 KiB | 1650 KiB | -0.5% |
| virtual-filtered-list.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.medium/plain/burst | 13.66 ms | 14.60 ms | -27.3% |
| virtual-filtered-list.medium/plain/cold | 7.18 ms | 7.93 ms | -36.9% |
| virtual-filtered-list.medium/plain/settle | 1.0 µs | 1.1 µs | -30.9% |
| virtual-filtered-list.medium/plain/steady | 3.59 ms | 6.59 ms | -43.0% |
| virtual-filtered-list.medium/plain/teardown | 50.3 µs | 129.6 µs | -25.1% |

## Trends over the last 9 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 9
    line [5309.1, 3930.7, 2825.2, 2889.8, 5398.3, 5340.9, 2889.3, 3949.1, 4010.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [3258.4, 4532.7, 4595.4, 4462.2, 6154.1, 4583.6, 3610.5, 5235.6, 4574.0]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [6300.8, 6879.1, 5534.5, 7403.3, 9660.9, 8303.3, 8269.2, 8332.9, 6732.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [39322.4, 39055.0, 40096.3, 42568.6, 58481.7, 42099.3, 45164.2, 56752.8, 41038.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.5, 0.9, 0.9, 0.7, 0.8, 0.8, 0.9, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [12225.0, 13538.2, 13764.1, 13756.1, 20383.8, 14067.6, 13407.7, 19373.5, 13918.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1139.8, 1618.4, 1664.9, 1790.5, 2328.2, 1806.3, 2459.8, 2247.2, 1837.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [2531.8, 1775.5, 1773.1, 3204.3, 1765.5, 1761.2, 1748.9, 1545.3, 1760.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [3507.7, 3820.0, 4369.6, 5967.2, 3478.5, 3610.3, 3596.0, 3139.5, 3130.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [42614.6, 29082.1, 30741.2, 53890.6, 27973.1, 29279.3, 29768.0, 25558.2, 29536.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.6, 0.7, 0.8, 0.8, 0.5, 0.5, 1.2, 0.9, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [15652.8, 10726.8, 10772.6, 20843.1, 10657.6, 10766.2, 10171.0, 9199.3, 10895.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [907.6, 734.1, 840.2, 1241.4, 892.9, 759.3, 1221.8, 967.4, 910.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [855.0, 1082.2, 597.2, 599.4, 503.3, 1125.6, 870.7, 576.5, 1086.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [2012.2, 1484.5, 980.0, 1275.9, 1128.4, 1745.1, 1403.7, 1071.5, 1951.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [17411.7, 20674.8, 11676.3, 11807.6, 10119.4, 20374.7, 16265.5, 11655.7, 18896.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.0, 0.6, 0.5, 0.4, 0.3, 0.7, 0.8, 0.4, 0.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [5968.8, 7851.1, 4546.6, 4426.5, 3752.4, 7943.2, 5837.6, 4187.2, 7803.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [486.5, 349.8, 220.2, 217.4, 312.8, 420.7, 407.1, 310.3, 323.4]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 9
    line [2500.0, 2445.7, 2552.2, 2584.1, 4410.4, 2442.2, 3214.0, 3086.5, 2341.2]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 9
    line [625.7, 593.2, 553.0, 541.3, 741.3, 552.9, 662.3, 655.8, 610.9]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 9
    line [6577.0, 7311.7, 7794.2, 5376.9, 5041.7, 7658.2, 5213.0, 6442.6, 4782.9]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 9
    line [110736.8, 92567.8, 107819.9, 84935.0, 73265.0, 57387.2, 93681.0, 72747.4, 64789.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [741803.2, 833069.7, 646100.1, 544074.5, 609450.8, 913182.2, 891603.3, 679370.2, 779932.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [448922.9, 495198.1, 366116.4, 319854.6, 380590.7, 540140.9, 523962.3, 400482.2, 459785.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [1261835.8, 1380213.8, 1048610.2, 880494.6, 1098730.0, 1432804.5, 1428603.3, 1225374.9, 1240594.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.4, 2.2, 3.1, 1.3, 2.4, 2.0, 2.6, 2.3, 1.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [12042.9, 16924.0, 9783.0, 8745.2, 8969.9, 16735.5, 12085.9, 9307.1, 16560.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1297.7, 1490.0, 1240.3, 1151.5, 1389.2, 1690.5, 1559.3, 1280.5, 1368.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [107366.7, 90474.6, 91154.9, 141199.7, 94850.2, 91957.5, 115254.5, 98316.5, 95769.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [60597.7, 50873.8, 50626.4, 78694.9, 52600.9, 50924.4, 61320.0, 52395.9, 52297.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [187195.8, 155968.0, 159034.9, 245684.3, 163555.2, 155939.9, 188197.1, 166840.0, 166779.4]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.7, 1.2, 1.7, 1.9, 1.9, 1.3, 2.3, 2.2, 2.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [9406.9, 7679.9, 9842.1, 16109.3, 8295.5, 7951.0, 9390.3, 7845.4, 8462.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [494.4, 467.0, 483.7, 648.6, 526.3, 489.5, 688.0, 511.8, 499.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [37079.7, 42528.1, 41736.2, 43197.1, 59212.9, 44728.1, 43786.3, 50766.2, 42018.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [20437.5, 22692.4, 22261.8, 23207.3, 32563.6, 23058.3, 23307.0, 27791.2, 23270.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [67948.5, 86389.4, 83366.7, 86380.5, 117779.3, 87554.3, 85865.7, 99412.0, 86191.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.7, 1.2, 1.3, 1.7, 1.5, 1.7, 2.4, 1.5, 1.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [6830.0, 9426.0, 8612.6, 9083.6, 10443.2, 8751.1, 8701.6, 8653.7, 9200.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [189.7, 227.9, 241.1, 261.6, 322.1, 251.5, 272.4, 278.2, 244.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [15859.4, 11369.8, 11380.2, 10023.3, 13591.9, 15861.7, 10279.1, 10999.9, 15345.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [617.0, 395.0, 402.7, 337.7, 481.3, 529.5, 348.7, 395.0, 497.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [19888.8, 17984.6, 15943.5, 16606.2, 21599.4, 22249.6, 15134.0, 18286.4, 22964.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.8, 0.7, 1.1, 0.8, 0.6, 0.7, 0.7, 0.7, 1.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [1031.3, 809.0, 611.3, 626.9, 1000.3, 1037.7, 615.4, 818.5, 820.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [534.2, 427.7, 383.1, 382.9, 503.3, 532.2, 350.0, 437.7, 570.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [5969.8, 4400.4, 4461.2, 8933.1, 5521.3, 5107.6, 5579.6, 4951.9, 5819.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [267.1, 244.0, 228.0, 361.3, 302.1, 226.9, 297.5, 236.0, 255.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [11158.1, 7452.1, 8912.4, 14389.0, 9160.6, 8319.2, 8571.0, 7723.4, 9202.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.6, 0.9, 0.9, 0.9, 0.8, 0.8, 1.0, 0.8, 0.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [832.7, 605.9, 629.7, 1003.8, 632.3, 619.4, 561.3, 547.5, 629.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [214.7, 181.6, 184.6, 323.0, 213.7, 196.3, 201.4, 171.2, 216.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [2465.9, 3169.8, 1842.2, 2099.2, 1900.7, 2866.6, 2383.3, 1879.0, 2999.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [205.7, 227.7, 167.8, 169.0, 155.6, 230.9, 250.7, 137.0, 214.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [4367.6, 5450.8, 3653.4, 4617.8, 4004.6, 7072.1, 5991.4, 4587.4, 6257.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.6, 0.6, 1.0, 0.7, 0.4, 0.6, 0.7, 0.5, 0.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [836.2, 1000.5, 638.5, 626.6, 527.0, 1020.5, 814.2, 604.7, 995.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [102.9, 118.0, 89.7, 94.8, 76.9, 120.6, 108.2, 82.0, 123.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [54152.9, 38892.5, 45185.3, 47142.3, 44867.9, 31397.6, 39200.5, 50196.7, 36431.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [36900.6, 31896.7, 31671.4, 40341.1, 25078.3, 18439.5, 21339.1, 31680.3, 28290.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [231825.1, 148883.4, 168242.3, 204527.4, 174981.4, 122423.0, 160334.4, 211279.0, 152234.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.1, 1.6, 1.8, 1.6, 1.8, 1.0, 1.6, 1.5, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [65539.5, 39402.9, 49010.2, 49698.6, 47417.8, 36267.6, 42756.6, 50476.2, 41426.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1840.1, 1039.8, 1397.4, 1330.3, 1197.5, 925.1, 1010.6, 1288.9, 1052.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [8829.0, 11203.0, 9607.5, 10546.9, 14139.4, 10773.1, 14727.3, 12834.0, 9835.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [7156.8, 6599.3, 7889.1, 7969.4, 10691.0, 8874.9, 9243.8, 10777.9, 7219.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [32372.8, 41535.4, 40845.1, 44895.3, 62387.0, 46987.1, 62155.2, 50839.7, 42945.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.8, 1.2, 1.1, 1.2, 1.1, 1.2, 2.2, 1.0, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [8861.5, 12010.3, 11616.5, 12986.4, 17159.6, 13330.2, 15768.3, 13153.6, 11997.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [249.7, 298.8, 297.1, 322.5, 398.0, 312.6, 516.8, 355.1, 271.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [6648.1, 8948.4, 5421.7, 4786.0, 6755.3, 8499.6, 6643.7, 5869.4, 8348.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [4388.3, 7160.6, 5002.4, 3189.6, 3711.4, 5687.6, 5488.3, 3834.7, 4892.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [27526.7, 39401.4, 30670.0, 27233.4, 26786.3, 45576.4, 34871.8, 28292.1, 39239.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.1, 1.1, 1.0, 0.8, 1.6, 1.5, 1.8, 0.9, 0.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [6512.3, 8710.6, 5612.2, 4949.7, 5137.2, 9536.1, 7468.3, 4866.8, 7951.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [186.7, 261.4, 188.8, 150.9, 191.4, 293.9, 244.0, 153.7, 219.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [32152.0, 32352.8, 30723.8, 34186.0, 43302.2, 34715.8, 37871.9, 35328.9, 36157.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [18926.3, 18025.8, 18617.9, 20286.8, 31043.0, 23756.6, 27619.5, 25221.4, 18321.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [235510.7, 220474.6, 233726.3, 263457.0, 302463.8, 260502.7, 297022.3, 259628.2, 221588.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.7, 1.9, 1.4, 2.0, 1.6, 1.9, 2.2, 1.7, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [110593.1, 123523.4, 120306.0, 135736.9, 141865.3, 133452.1, 126370.4, 131789.5, 115591.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [840.0, 950.1, 941.4, 1010.6, 1164.9, 1037.5, 1322.3, 1073.9, 975.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [19771.0, 13105.3, 15625.6, 18647.1, 14850.5, 10093.8, 11044.8, 20093.1, 12484.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [11531.2, 11559.5, 10430.0, 11043.5, 11084.3, 7482.6, 7032.2, 11654.3, 9712.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [138481.5, 95590.1, 110374.4, 118134.7, 106454.0, 77108.3, 85361.1, 123803.6, 88244.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.8, 2.0, 1.3, 1.3, 1.6, 0.9, 1.0, 1.6, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [63489.7, 42617.3, 48311.1, 53591.3, 50617.4, 35360.4, 37367.6, 59986.4, 43149.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [598.3, 385.9, 475.5, 479.2, 436.2, 305.4, 320.7, 595.3, 355.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [7274.4, 5968.9, 5774.0, 9975.6, 6488.2, 5928.9, 8448.6, 6735.7, 8550.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [4498.9, 3389.8, 3180.7, 7014.3, 3477.8, 3294.9, 4997.8, 3847.1, 4271.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [47630.5, 43461.1, 42686.5, 71245.1, 50559.2, 48359.3, 52657.6, 43824.3, 52746.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.2, 1.1, 1.0, 1.4, 1.1, 0.9, 1.9, 1.6, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [19165.7, 17078.7, 16195.7, 24764.9, 16821.1, 16917.1, 18024.3, 16758.4, 17967.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [227.6, 185.0, 192.4, 323.1, 207.1, 192.1, 232.0, 224.2, 235.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [47282.1, 39873.7, 41379.4, 55880.8, 44932.0, 41077.9, 54022.0, 45350.0, 48427.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [30851.5, 17725.6, 23982.8, 38074.2, 28499.3, 25924.0, 21550.6, 19444.7, 19897.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [217514.2, 163017.7, 181183.2, 254528.0, 190586.6, 167744.9, 198406.4, 186747.7, 200696.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.2, 1.5, 1.9, 1.7, 2.2, 1.3, 2.2, 1.9, 2.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [72057.9, 67266.9, 73735.7, 90642.7, 79375.2, 72383.9, 83532.0, 67182.9, 87977.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1221.8, 1013.4, 1116.9, 1484.1, 1312.3, 1086.1, 1512.6, 1337.8, 1304.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [14497.1, 15063.9, 12724.1, 10633.5, 10739.4, 17596.1, 14340.2, 11467.7, 15262.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [10648.3, 12250.2, 7900.3, 7148.0, 8213.0, 13118.5, 9569.5, 7945.8, 10696.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [82788.8, 102189.2, 68158.2, 69677.4, 64984.2, 104550.3, 82843.3, 62043.7, 90708.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.0, 1.8, 1.6, 1.1, 1.4, 1.6, 1.7, 1.4, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [26448.7, 31174.5, 24215.6, 21323.6, 17910.0, 34109.7, 27687.6, 18401.6, 28075.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [413.7, 438.2, 354.6, 313.6, 266.8, 482.9, 445.3, 314.2, 439.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [4432.0, 6096.5, 5293.2, 6583.9, 8528.7, 6546.9, 7073.0, 7884.6, 5667.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [3171.3, 3527.2, 3206.4, 3590.1, 5190.5, 3758.8, 3852.2, 4681.1, 3531.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [20153.5, 29228.1, 29605.3, 32019.2, 38802.6, 28663.0, 34928.2, 35016.5, 28270.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.8, 1.0, 1.0, 1.0, 1.0, 0.9, 2.1, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [7376.7, 8990.8, 9108.4, 9358.4, 12963.4, 9426.3, 11610.5, 11861.7, 10091.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [130.3, 162.1, 174.1, 173.5, 222.6, 175.0, 246.7, 204.0, 182.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [15580.6, 20270.6, 15467.3, 19165.8, 8471.7, 16199.7, 13568.5, 14938.7, 16810.8]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [92065.5, 96593.1, 115131.3, 105560.3, 74542.3, 113119.3, 86302.0, 109133.0, 74891.2]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [314246.7, 304359.4, 353318.6, 319106.2, 194686.2, 354101.7, 280553.3, 301678.8, 216758.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.0, 2.3, 1.7, 2.1, 1.3, 1.5, 1.5, 1.7, 1.2]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [85114.5, 86145.4, 83442.4, 94815.6, 49461.7, 91811.7, 78353.5, 83838.3, 63078.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [57234.6, 57364.2, 50976.0, 62707.2, 35919.0, 51968.9, 50848.6, 57763.4, 38092.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [7439.6, 7781.5, 7894.2, 9254.7, 8970.8, 7855.9, 6167.6, 5785.6, 8421.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [33029.2, 29556.5, 30212.6, 42716.2, 31301.9, 28162.7, 34370.3, 33054.1, 34162.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [135531.8, 117804.6, 122729.5, 163778.0, 123227.4, 108135.4, 124291.4, 110701.2, 126449.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.5, 1.2, 1.3, 1.5, 1.7, 1.0, 1.8, 1.8, 2.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [37117.6, 34009.4, 34700.5, 55052.8, 41657.6, 33780.0, 40048.3, 35461.9, 40259.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [13188.6, 11168.8, 11285.8, 16826.3, 15888.8, 11180.9, 18027.9, 16210.8, 16298.4]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [5859.2, 7296.3, 6313.2, 4939.8, 4089.3, 7812.0, 6225.2, 4379.6, 6739.4]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [17188.8, 17946.9, 13707.8, 14936.3, 11112.2, 20291.1, 16595.8, 16338.8, 21324.4]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [79142.3, 97523.6, 66630.0, 57667.6, 58025.5, 106518.8, 93159.0, 61533.9, 89002.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.6, 1.3, 1.8, 0.8, 1.4, 1.5, 1.6, 1.3, 0.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [29631.9, 38628.0, 27959.1, 23687.4, 20137.8, 39301.9, 31713.0, 20805.9, 34769.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [7159.0, 7520.6, 6676.9, 5181.7, 5629.0, 8436.2, 9188.0, 5591.1, 6394.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [50373.1, 56168.2, 57526.7, 66727.8, 69085.1, 66585.1, 85309.7, 67908.8, 59055.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [20514.4, 18001.8, 19193.5, 23563.8, 25579.5, 19670.6, 22670.7, 23612.1, 18902.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [150804.7, 166373.4, 166312.3, 187719.1, 228405.5, 176733.0, 200030.9, 189891.9, 161254.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.7, 1.7, 2.1, 2.3, 1.7, 2.0, 2.6, 1.9, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [27089.9, 42399.3, 38830.1, 46886.1, 50463.2, 37422.2, 41140.1, 37993.3, 43736.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [9680.6, 10738.5, 10642.6, 12567.8, 11561.9, 11354.7, 13822.3, 11727.6, 10903.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [17769.5, 20721.5, 20183.6, 22353.4, 27897.1, 22804.4, 24677.3, 24800.9, 22541.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [6322.1, 7554.1, 7115.6, 8742.3, 9900.9, 8157.4, 8183.6, 8900.0, 7095.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [46158.2, 72940.6, 74148.4, 57040.0, 79910.6, 59110.5, 60345.1, 67011.3, 55929.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.1, 1.4, 1.5, 1.3, 1.4, 1.5, 2.3, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [8837.0, 11942.8, 12587.5, 12290.6, 15139.3, 12525.1, 12101.2, 13021.5, 12051.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [2067.3, 2443.3, 2359.5, 2481.6, 2791.3, 2579.3, 3213.2, 2914.9, 2358.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [14073.0, 11126.3, 13590.7, 13781.9, 11842.3, 8799.5, 9047.9, 13771.1, 9247.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [6365.9, 4274.1, 5561.2, 6735.2, 4634.0, 3117.8, 4558.3, 5789.8, 4721.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [43165.9, 27743.2, 37889.8, 36914.5, 35217.7, 24067.7, 24211.5, 37335.8, 25626.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.1, 1.1, 1.0, 0.8, 1.4, 1.0, 1.0, 1.2, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [8343.0, 6289.1, 7630.6, 8039.6, 7880.4, 5464.4, 6776.4, 7756.3, 6854.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1354.1, 1018.9, 1101.2, 1135.0, 1067.4, 802.6, 864.8, 1170.3, 946.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [172645.3, 110678.3, 133676.5, 133898.9, 133005.6, 87490.4, 106606.8, 134674.7, 106515.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [29472.4, 31457.8, 32170.1, 29102.3, 24601.6, 21981.7, 24803.7, 31520.0, 24659.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [436124.2, 329656.0, 369693.5, 372379.9, 360205.2, 262792.3, 344746.0, 410641.2, 309778.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.6, 2.1, 1.8, 1.8, 1.9, 1.5, 2.3, 1.8, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [153499.9, 94572.1, 122687.3, 122361.2, 121512.8, 96804.8, 114095.2, 131525.0, 109380.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [15300.6, 11756.0, 13180.0, 12944.1, 13842.6, 10301.6, 11774.7, 13871.2, 12209.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [27012.3, 37780.6, 34417.8, 38416.6, 44700.9, 39482.8, 43806.4, 36880.3, 34942.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [6346.2, 7629.0, 7444.6, 7763.2, 10019.4, 7591.3, 10321.7, 9458.6, 7386.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [76461.3, 95000.5, 96401.6, 101752.9, 136800.4, 107366.8, 124304.9, 103923.2, 96088.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.4, 1.5, 1.5, 1.8, 1.7, 1.9, 2.0, 1.5, 1.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [24619.0, 33180.5, 35598.7, 35746.8, 46683.0, 34323.9, 40092.9, 36820.6, 33056.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [2513.6, 2848.3, 2749.4, 2850.3, 2967.5, 3142.5, 3702.0, 3064.1, 2514.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [19371.1, 21235.8, 19321.5, 20690.8, 11139.6, 21476.9, 15735.6, 17868.4, 14495.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [4788.9, 4801.1, 5434.9, 4501.5, 3229.9, 5794.3, 5132.4, 4500.1, 3144.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [60064.8, 68514.5, 75731.2, 62459.5, 33088.4, 81553.8, 57821.1, 55545.4, 46011.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.8, 1.6, 1.2, 2.1, 0.6, 1.4, 1.4, 1.3, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [16543.8, 19316.0, 21200.4, 17984.8, 10385.3, 20880.1, 17588.7, 16004.3, 13642.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1354.8, 1114.5, 1199.5, 1235.1, 663.8, 1323.0, 1221.6, 1146.9, 832.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [24998.5, 21857.9, 22023.1, 34306.4, 26622.3, 22974.2, 30166.8, 20130.7, 26617.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [21655.9, 15455.1, 17076.8, 26338.4, 17532.4, 16650.0, 18539.5, 20326.7, 21035.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [91880.3, 75132.1, 77791.4, 113796.1, 83319.1, 81912.8, 102474.7, 82782.6, 86221.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.8, 1.5, 1.5, 1.8, 1.6, 1.2, 2.1, 1.7, 1.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [2635.3, 2111.4, 2184.9, 3429.3, 2606.9, 2371.0, 2986.2, 2453.2, 2747.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [11502.9, 9802.1, 10003.8, 14180.1, 11279.0, 10227.4, 12433.6, 10411.2, 11759.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [11400.3, 9328.7, 10035.4, 14058.0, 10630.0, 9791.3, 9716.0, 10758.6, 11400.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [8946.3, 7253.0, 7720.8, 13055.3, 7233.9, 7512.1, 9222.4, 10350.4, 8734.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [36052.9, 29772.9, 29928.4, 45693.8, 31462.3, 30594.5, 33096.8, 32256.1, 33645.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.9, 1.1, 1.3, 1.2, 1.2, 1.0, 1.7, 1.7, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [1350.8, 1077.0, 1158.7, 1589.3, 1250.8, 1142.1, 1314.3, 1461.5, 1419.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [3694.4, 3254.3, 3584.7, 4808.5, 3623.3, 3480.1, 3966.2, 4077.2, 3855.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [4961.9, 4190.0, 3395.0, 3904.5, 5168.4, 5283.3, 3776.8, 4592.2, 4980.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [4691.8, 3205.8, 2808.0, 2838.9, 5171.8, 5078.1, 3833.5, 4325.2, 5698.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [15850.9, 14071.7, 12183.2, 14437.0, 21245.3, 21733.7, 13100.8, 15790.9, 25760.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.7, 0.7, 1.0, 0.8, 0.6, 0.6, 0.8, 0.6, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [766.9, 579.7, 486.5, 517.4, 753.2, 767.4, 511.4, 597.2, 685.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1294.3, 1111.9, 1027.4, 1111.8, 1294.4, 1326.7, 1085.1, 1187.3, 1485.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [30156.0, 29602.0, 34049.5, 32478.5, 16138.3, 36963.7, 27462.0, 28833.2, 24830.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [26498.2, 25075.2, 29166.9, 23356.7, 16051.6, 30015.5, 26422.5, 24581.3, 15092.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [113983.9, 107944.6, 141142.8, 97621.7, 69509.1, 137994.0, 123401.9, 126136.1, 83053.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.0, 1.8, 1.6, 2.1, 0.8, 1.6, 1.5, 1.9, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [19961.2, 17398.3, 25421.0, 15878.0, 10624.5, 27318.1, 18313.5, 19180.4, 13268.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [12564.4, 13720.0, 13550.5, 13094.5, 7941.2, 14420.5, 12837.2, 13877.5, 10101.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [12993.8, 10954.3, 10755.2, 17126.1, 11310.6, 10747.3, 11483.9, 11069.9, 13175.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [11531.8, 8227.8, 8802.4, 14288.9, 9279.8, 7810.5, 9940.7, 8172.7, 9423.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [55953.0, 42679.6, 42929.6, 79484.1, 47563.5, 45922.7, 53764.0, 46363.0, 49886.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.2, 1.2, 1.3, 1.8, 1.1, 1.1, 2.0, 1.4, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [8515.9, 6320.8, 6266.6, 13250.7, 6500.2, 6243.1, 7064.1, 6596.4, 7713.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [4406.1, 3670.3, 3698.0, 5718.8, 4040.8, 3748.7, 4621.3, 3945.5, 4544.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [5559.5, 4755.3, 5611.7, 4907.9, 3010.7, 6546.2, 4983.8, 5147.5, 3651.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [4587.1, 4209.3, 5133.0, 3831.0, 2404.4, 5960.1, 4320.8, 4332.0, 3617.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [23151.0, 21534.7, 25536.3, 17586.5, 11426.5, 25108.7, 21051.3, 20021.8, 16697.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.3, 1.1, 0.7, 0.9, 0.4, 1.3, 0.6, 0.9, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [3863.7, 3730.1, 4877.6, 3268.7, 2299.6, 5158.8, 3475.6, 3779.0, 3050.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1452.2, 1423.7, 1499.5, 1334.9, 850.0, 1737.6, 1295.8, 1440.3, 1126.4]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 9
    line [7603.8, 8214.2, 8541.0, 9421.9, 10267.0, 8306.0, 10516.6, 8853.0, 6945.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [4239.5, 5652.2, 5401.4, 5568.3, 7243.3, 5880.9, 5426.4, 6397.5, 5642.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [12201.6, 12637.6, 12208.4, 13622.7, 20001.4, 11831.8, 16659.0, 18242.0, 12724.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [22665.0, 23928.6, 24130.6, 26528.1, 34816.8, 24168.5, 30079.5, 32102.5, 25986.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.8, 1.2, 1.2, 1.1, 1.3, 1.2, 1.7, 1.0, 1.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [134.9, 156.6, 147.4, 150.4, 219.9, 171.8, 234.5, 199.3, 161.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1523.0, 1981.0, 1839.2, 1954.4, 2499.2, 2269.8, 2703.6, 2316.3, 1979.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [4013.2, 3010.9, 3625.5, 3683.1, 2682.7, 2132.6, 2377.9, 3790.6, 2191.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [9183.5, 6611.0, 7545.9, 7161.2, 6873.3, 4754.1, 5729.9, 9050.0, 5564.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [17436.2, 14392.6, 16070.8, 19555.0, 18091.8, 13449.1, 15692.1, 19968.7, 16148.3]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.1, 0.8, 0.7, 0.6, 1.0, 0.9, 1.0, 0.8, 0.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [256.6, 182.3, 191.4, 193.5, 174.2, 137.1, 153.7, 229.9, 144.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1398.8, 959.0, 1053.2, 1079.4, 1094.3, 842.4, 900.9, 1327.9, 904.0]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [1351.8, 1028.8, 718.3, 745.1, 1315.9, 1361.2, 737.1, 1054.9, 1095.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [2494.4, 1653.1, 1265.2, 1253.0, 2296.1, 2455.3, 1238.3, 1892.6, 2193.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [4643.4, 4488.3, 3579.6, 3657.6, 5822.8, 5856.9, 3270.4, 4940.3, 5724.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [0.6, 0.5, 0.6, 0.5, 0.5, 0.5, 0.5, 0.4, 0.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [186.2, 158.3, 120.6, 121.0, 187.4, 190.3, 122.7, 153.2, 167.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [402.3, 341.1, 268.6, 274.4, 397.9, 399.0, 258.8, 338.8, 399.2]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 9
    line [793.1, 714.6, 725.1, 1140.9, 748.7, 703.3, 650.7, 805.7, 729.3]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 9
    line [2001.0, 2575.8, 1591.6, 1440.0, 1358.2, 2680.3, 2105.6, 1697.1, 2543.4]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 9
    line [2226.6, 2332.0, 2272.6, 2440.0, 3506.1, 2495.5, 2415.1, 3209.8, 2355.8]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 9
    line [2624.0, 1826.4, 2409.4, 2651.5, 1919.8, 1432.4, 1560.1, 2502.7, 1458.8]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 9
    line [45807.2, 32439.3, 33564.2, 55337.4, 39298.4, 33041.6, 44682.1, 39765.7, 42090.0]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 9
    line [2283.3, 2903.9, 1539.8, 1503.0, 1369.2, 3055.3, 2164.9, 1714.0, 2842.6]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 9
    line [2207.1, 1527.5, 1515.4, 2968.5, 1531.8, 1511.3, 1481.0, 1470.1, 1569.3]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 9
    line [2890.9, 2192.6, 1559.1, 1616.3, 2894.0, 2892.1, 1589.7, 2179.0, 2236.5]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 9
    line [17493.8, 14826.1, 15277.9, 22953.1, 15349.2, 13860.2, 18243.3, 16918.9, 15364.4]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 9
    line [10202.5, 6970.8, 8762.4, 9335.8, 7353.2, 4720.3, 5901.9, 9310.0, 7378.3]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 9
    line [251.6, 208.9, 250.4, 248.1, 203.2, 160.4, 153.2, 251.5, 162.9]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 9
    line [11157.0, 6752.9, 6498.6, 5861.3, 11114.8, 11271.2, 5879.6, 6945.4, 7203.2]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 9
    line [1309.1, 1036.5, 1241.6, 1302.5, 1084.6, 854.4, 866.2, 1282.4, 852.1]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 9
    line [1184.8, 1151.2, 1364.1, 941.9, 688.5, 1402.4, 1128.3, 1126.3, 896.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [23462.1, 27107.7, 27832.2, 26197.0, 13505.2, 27248.4, 19243.9, 24279.6, 16912.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [8646.0, 11268.1, 11998.9, 8193.3, 5755.6, 10516.1, 9878.5, 11556.1, 6591.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [173314.8, 189758.3, 217468.5, 161706.7, 109322.6, 224142.3, 172399.5, 173705.7, 141007.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.4, 2.4, 1.6, 2.4, 0.9, 1.7, 1.5, 1.9, 1.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [70400.8, 72616.1, 88573.3, 64140.9, 46636.2, 93005.2, 69257.9, 70287.9, 55984.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1019.3, 1061.0, 1076.3, 1101.3, 628.0, 1238.8, 987.1, 1206.4, 694.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [27885.9, 24935.9, 27500.9, 29629.5, 22195.4, 16005.6, 19539.6, 31228.3, 19500.8]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [5491.5, 4515.3, 5313.5, 5883.8, 6219.0, 4848.9, 4122.0, 5243.9, 4177.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [203204.0, 165009.0, 196486.3, 196944.2, 174158.1, 129659.5, 139062.3, 202704.0, 136950.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.8, 1.3, 1.1, 1.4, 1.7, 1.0, 1.5, 1.4, 1.6]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [94418.2, 69019.5, 90228.2, 90289.1, 74934.2, 55376.2, 58155.0, 91464.2, 57126.8]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [1245.3, 1021.0, 1158.7, 1284.0, 993.9, 749.1, 886.9, 1126.8, 964.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [17594.9, 19195.3, 21149.9, 15727.8, 9574.2, 22044.2, 17367.6, 18859.2, 13374.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [3358.0, 3454.0, 3719.1, 4971.1, 1715.6, 4167.7, 3442.5, 3279.1, 2237.6]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [121139.4, 123927.9, 148763.9, 111114.4, 68227.8, 149688.4, 120195.7, 124366.7, 90531.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.2, 1.9, 1.2, 1.5, 0.5, 1.4, 1.1, 1.5, 1.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [51610.0, 54093.7, 67222.8, 45391.0, 33310.8, 68082.5, 51882.2, 50998.0, 39573.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [817.1, 816.7, 889.4, 892.7, 396.1, 995.0, 792.9, 945.3, 594.4]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 9
    line [7420.4, 6352.0, 8443.6, 5227.1, 3605.3, 9556.3, 6652.4, 6793.4, 4616.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [120648.0, 106676.5, 93746.0, 152704.6, 107319.1, 125286.1, 98698.4, 107996.6, 81969.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [4.5, 4.7, 3.9, 4.8, 4.0, 3.9, 4.3, 4.0, 3.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [471065.8, 325182.0, 335080.1, 317619.4, 238640.1, 293954.0, 296401.2, 315801.1, 283081.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.4, 2.2, 2.1, 2.4, 1.7, 1.9, 1.9, 2.0, 1.6]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [173883.9, 198837.5, 197169.9, 176141.0, 120369.7, 184667.7, 190653.8, 191781.2, 167228.6]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [2.4, 2.3, 2.2, 2.3, 2.2, 2.3, 2.1, 2.2, 1.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [47742.0, 44568.5, 56047.4, 51371.6, 31062.0, 51939.0, 44359.8, 48879.2, 28185.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [4.4, 4.2, 3.4, 5.0, 4.0, 3.4, 3.7, 4.2, 3.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [133047.6, 117560.2, 118695.0, 114562.9, 89430.4, 135459.6, 108601.9, 97634.3, 84096.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.1, 1.9, 1.5, 2.4, 1.5, 1.6, 1.6, 1.7, 1.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [60508.7, 59375.2, 59684.9, 65271.0, 43670.5, 62612.6, 63079.9, 56979.7, 56436.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [2.3, 2.1, 1.8, 2.7, 1.9, 1.8, 2.0, 1.9, 1.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [13079.7, 12967.9, 15622.1, 10816.3, 9844.3, 7297.2, 10276.7, 16305.2, 7661.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [3.9, 3.3, 3.0, 3.3, 2.7, 2.0, 2.6, 3.6, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [41601.7, 34221.7, 41619.1, 37420.8, 36896.2, 26188.3, 38151.4, 42815.3, 30981.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.9, 1.4, 1.1, 1.1, 1.2, 0.8, 1.0, 1.3, 0.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [25697.9, 14219.8, 18890.0, 23217.4, 20083.0, 12182.2, 14931.5, 19103.5, 14632.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [2.1, 1.4, 1.1, 1.3, 1.2, 0.9, 1.1, 1.7, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [102628.5, 85180.6, 81629.4, 140739.4, 106886.3, 94110.1, 116426.7, 99179.1, 107352.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [9488.7, 6726.8, 10757.8, 12077.7, 10604.2, 11133.1, 7768.2, 13254.5, 10204.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [200550.8, 180814.3, 164834.8, 286106.9, 179156.6, 161218.7, 204597.6, 175874.7, 191720.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.5, 1.3, 1.5, 1.5, 1.8, 1.5, 1.8, 2.0, 1.9]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [44072.2, 36388.5, 40088.4, 57554.4, 38612.3, 41867.6, 36226.7, 38258.7, 40004.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [2878.1, 2756.5, 2964.0, 5051.2, 4118.4, 4008.9, 4161.1, 3852.6, 3956.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [39252.1, 26988.1, 35414.2, 39659.3, 31510.1, 22175.4, 26815.0, 36512.7, 26274.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [3473.1, 2596.8, 3258.6, 3516.4, 4370.5, 2032.2, 2263.1, 3236.9, 2736.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [80467.3, 57165.5, 73986.9, 74720.3, 66495.2, 45233.6, 50163.7, 70733.9, 49577.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.6, 1.1, 0.9, 1.3, 1.4, 0.9, 0.9, 1.2, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [20767.6, 13962.4, 19474.5, 19492.3, 17441.8, 13251.5, 13531.0, 19209.6, 13683.8]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [928.2, 680.1, 891.5, 1067.4, 830.0, 582.8, 620.6, 841.3, 659.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [10647.5, 13235.2, 8908.7, 8081.1, 8692.2, 14471.5, 11021.7, 7389.6, 12213.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [1130.3, 1348.3, 898.2, 804.7, 899.4, 1415.7, 1122.5, 939.3, 1213.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [27366.3, 36150.4, 25133.2, 23823.8, 21533.8, 35944.7, 25335.1, 24057.2, 35101.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.5, 1.1, 1.2, 0.8, 1.0, 1.2, 1.6, 1.5, 0.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [7448.8, 10234.8, 6487.2, 6417.6, 5541.0, 10403.0, 7321.9, 6158.2, 10043.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [291.6, 322.2, 231.8, 212.3, 222.5, 406.5, 291.2, 254.1, 281.7]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 9
    line [415.1, 350.4, 352.5, 597.7, 371.7, 349.9, 317.1, 351.3, 375.5]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 9
    line [3620.9, 4338.4, 4640.8, 2656.9, 1976.9, 4848.1, 3683.3, 4374.2, 3152.7]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 9
    line [1686.4, 1638.8, 2317.7, 1299.2, 1015.4, 2348.3, 1653.1, 1666.7, 1297.4]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 9
    line [1803.6, 1229.0, 934.3, 972.0, 1856.8, 1820.7, 980.0, 1221.1, 1237.0]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 9
    line [22.6, 30.2, 30.7, 29.4, 37.2, 30.3, 26.9, 33.0, 31.8]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 9
    line [221.9, 228.0, 259.8, 179.1, 141.0, 259.5, 218.4, 221.6, 171.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 9
    line [724842.7, 632002.3, 584169.5, 555454.3, 771090.6, 770625.3, 548262.7, 690391.6, 809840.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 9
    line [446844.8, 381898.4, 341546.6, 324406.5, 461319.6, 474785.2, 327075.6, 409723.8, 481168.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 9
    line [1192075.0, 1035528.5, 933528.3, 876601.4, 1274072.0, 1284084.0, 876023.6, 1060634.4, 1314601.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.0, 2.4, 3.4, 2.1, 1.7, 1.9, 2.3, 1.7, 2.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 9
    line [12791.7, 9114.9, 8878.9, 9617.6, 14439.6, 12513.5, 8021.6, 11076.7, 10758.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [645.1, 534.3, 573.6, 479.2, 615.5, 644.0, 514.3, 526.2, 539.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 9
    line [74141.3, 87476.1, 84161.5, 89554.3, 119433.3, 86457.6, 92287.5, 102747.9, 84358.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 9
    line [45256.4, 50046.8, 49322.3, 50108.7, 71688.0, 50499.9, 52367.4, 61298.0, 49603.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 9
    line [131246.7, 150494.7, 148912.6, 153193.6, 216462.7, 151653.4, 155476.4, 178621.8, 152353.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 9
    line [1.1, 1.7, 1.6, 1.7, 1.7, 1.7, 2.2, 1.8, 1.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 9
    line [6298.8, 8037.8, 8243.5, 7799.5, 13207.4, 8005.1, 7400.5, 10232.9, 8804.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [212.0, 247.3, 265.7, 281.3, 333.0, 271.9, 288.1, 305.3, 245.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 9
    line [28196.6, 22145.1, 24177.6, 24074.5, 21318.8, 16577.7, 17188.5, 24375.9, 16690.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 9
    line [13119.1, 10001.6, 12045.1, 12819.1, 10194.5, 8062.6, 8268.7, 12383.5, 8015.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 9
    line [62105.4, 44490.1, 53915.7, 58410.4, 49720.1, 38295.3, 41351.2, 58957.4, 37506.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 9
    line [2.0, 1.1, 0.7, 1.0, 1.3, 0.8, 0.8, 1.4, 0.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 9
    line [12840.1, 8042.8, 11595.4, 11447.1, 8752.3, 6323.6, 7390.0, 12411.7, 8124.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 9
    line [286.6, 190.4, 223.4, 234.4, 190.6, 160.6, 151.0, 236.2, 155.3]
```
