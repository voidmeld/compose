# Compose performance

Latest: `1c81978d288ffecbb4ca1bbfaef31abffc3c0067` on 2026-12-22T082123Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 2.83 ms | 3.02 ms | -28.1% |
| animate-many/memory/mounted | 2081 KiB | 2081 KiB | -0.0% |
| animate-many/memory/teardown | 8 KiB | 8 KiB | — |
| animate-many/plain | 1.03 ms | 1.07 ms | -20.4% |
| animated-navigation.extreme/compose/burst | 4.60 ms | 4.78 ms | +1.4% |
| animated-navigation.extreme/compose/cold | 5.53 ms | 10.21 ms | -19.5% |
| animated-navigation.extreme/compose/counts | 40.10 ms | 40.10 ms | +2.7% |
| animated-navigation.extreme/compose/settle | 0.9 µs | 1.1 µs | +3.6% |
| animated-navigation.extreme/compose/steady | 13.76 ms | 14.13 ms | +1.7% |
| animated-navigation.extreme/compose/teardown | 1.66 ms | 2.18 ms | +2.9% |
| animated-navigation.extreme/memory/mounted | 6518 KiB | 6518 KiB | +0.0% |
| animated-navigation.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| animated-navigation.extreme/plain/burst | 756.2 µs | 774.5 µs | +0.2% |
| animated-navigation.extreme/plain/cold | 3.02 ms | 5.27 ms | +10.9% |
| animated-navigation.extreme/plain/settle | 0.6 µs | 0.9 µs | +5.2% |
| animated-navigation.extreme/plain/steady | 10.07 ms | 10.28 ms | +0.0% |
| animated-navigation.extreme/plain/teardown | 2.67 ms | 2.83 ms | -0.6% |
| animated-navigation.large/compose/burst | 1.77 ms | 1.83 ms | -0.1% |
| animated-navigation.large/compose/cold | 4.37 ms | 6.06 ms | +14.4% |
| animated-navigation.large/compose/counts | 30.74 ms | 30.74 ms | +5.7% |
| animated-navigation.large/compose/settle | 0.8 µs | 0.9 µs | +6.6% |
| animated-navigation.large/compose/steady | 10.77 ms | 10.96 ms | +0.4% |
| animated-navigation.large/compose/teardown | 840.2 µs | 996.1 µs | +14.5% |
| animated-navigation.large/memory/mounted | 3254 KiB | 3254 KiB | -0.2% |
| animated-navigation.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.large/plain/burst | 391.7 µs | 416.1 µs | +1.7% |
| animated-navigation.large/plain/cold | 1.38 ms | 3.25 ms | +18.0% |
| animated-navigation.large/plain/settle | 0.5 µs | 0.6 µs | +2.6% |
| animated-navigation.large/plain/steady | 5.19 ms | 5.28 ms | +0.1% |
| animated-navigation.large/plain/teardown | 825.7 µs | 976.5 µs | -1.8% |
| animated-navigation.medium/compose/burst | 597.2 µs | 638.1 µs | -44.8% |
| animated-navigation.medium/compose/cold | 980.0 µs | 1.96 ms | -34.0% |
| animated-navigation.medium/compose/counts | 11.68 ms | 11.68 ms | -43.5% |
| animated-navigation.medium/compose/settle | 0.5 µs | 0.6 µs | -20.4% |
| animated-navigation.medium/compose/steady | 4.55 ms | 4.64 ms | -42.1% |
| animated-navigation.medium/compose/teardown | 220.2 µs | 269.2 µs | -37.1% |
| animated-navigation.medium/memory/mounted | 1068 KiB | 1068 KiB | -0.7% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.medium/plain/burst | 148.2 µs | 259.8 µs | -33.8% |
| animated-navigation.medium/plain/cold | 593.0 µs | 1.39 ms | +4.8% |
| animated-navigation.medium/plain/settle | 0.4 µs | 0.5 µs | -6.9% |
| animated-navigation.medium/plain/steady | 1.85 ms | 1.97 ms | -27.5% |
| animated-navigation.medium/plain/teardown | 161.9 µs | 393.1 µs | -24.5% |
| branch-swap/compose | 2.55 ms | 4.48 ms | +4.4% |
| branch-swap/memory/mounted | 22 KiB | 22 KiB | +46.7% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | — |
| branch-swap/plain | 2.20 ms | 2.95 ms | -6.9% |
| cold-mount-100/compose | 553.0 µs | 853.5 µs | -6.8% |
| cold-mount-100/memory/mounted | 2455 KiB | 2455 KiB | +0.4% |
| cold-mount-100/memory/teardown | 1 KiB | 1 KiB | — |
| cold-mount-100/plain | 544.0 µs | 786.5 µs | -13.1% |
| cold-mount-1000/compose | 7.79 ms | 12.45 ms | +6.6% |
| cold-mount-1000/memory/mounted | 24051 KiB | 24051 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 8 KiB | 8 KiB | — |
| cold-mount-1000/plain | 3.61 ms | 6.84 ms | -31.5% |
| cold-mount-10000/compose | 107.82 ms | 110.02 ms | +16.5% |
| cold-mount-10000/memory/mounted | 245536 KiB | 245536 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 8 KiB | 8 KiB | — |
| cold-mount-10000/plain | 54.50 ms | 81.04 ms | -21.5% |
| data-grid.extreme/compose/burst | 646.10 ms | 684.28 ms | -22.4% |
| data-grid.extreme/compose/cold | 366.12 ms | 383.24 ms | -26.1% |
| data-grid.extreme/compose/counts | 1048.61 ms | 1048.61 ms | -24.0% |
| data-grid.extreme/compose/settle | 3.1 µs | 3.5 µs | +39.6% |
| data-grid.extreme/compose/steady | 9.78 ms | 15.36 ms | -42.2% |
| data-grid.extreme/compose/teardown | 1.24 ms | 2.53 ms | -16.8% |
| data-grid.extreme/memory/mounted | 30376 KiB | 30376 KiB | +0.0% |
| data-grid.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| data-grid.extreme/plain/burst | 580.56 ms | 618.89 ms | -24.3% |
| data-grid.extreme/plain/cold | 350.60 ms | 380.44 ms | -27.4% |
| data-grid.extreme/plain/settle | 3.1 µs | 4.0 µs | +26.9% |
| data-grid.extreme/plain/steady | 11.80 ms | 17.31 ms | -43.4% |
| data-grid.extreme/plain/teardown | 677.7 µs | 832.7 µs | -2.7% |
| data-grid.large/compose/burst | 91.15 ms | 96.76 ms | +0.8% |
| data-grid.large/compose/cold | 50.63 ms | 54.98 ms | -0.5% |
| data-grid.large/compose/counts | 159.03 ms | 159.03 ms | +2.0% |
| data-grid.large/compose/settle | 1.7 µs | 2.1 µs | +41.2% |
| data-grid.large/compose/steady | 9.84 ms | 13.67 ms | +28.2% |
| data-grid.large/compose/teardown | 483.7 µs | 984.7 µs | +3.6% |
| data-grid.large/memory/mounted | 7046 KiB | 7046 KiB | +0.0% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.large/plain/burst | 77.13 ms | 79.66 ms | +0.0% |
| data-grid.large/plain/cold | 46.95 ms | 51.40 ms | -1.8% |
| data-grid.large/plain/settle | 1.6 µs | 2.1 µs | +10.7% |
| data-grid.large/plain/steady | 6.83 ms | 9.78 ms | -3.2% |
| data-grid.large/plain/teardown | 151.3 µs | 258.0 µs | +6.7% |
| data-grid.medium/compose/burst | 41.74 ms | 47.27 ms | -1.9% |
| data-grid.medium/compose/cold | 22.26 ms | 24.96 ms | -1.9% |
| data-grid.medium/compose/counts | 83.37 ms | 83.37 ms | -3.5% |
| data-grid.medium/compose/settle | 1.3 µs | 1.5 µs | +2.3% |
| data-grid.medium/compose/steady | 8.61 ms | 12.26 ms | -8.6% |
| data-grid.medium/compose/teardown | 241.1 µs | 302.2 µs | +5.8% |
| data-grid.medium/memory/mounted | 3668 KiB | 3668 KiB | -0.0% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.medium/plain/burst | 35.98 ms | 37.52 ms | +1.5% |
| data-grid.medium/plain/cold | 21.05 ms | 23.79 ms | +0.6% |
| data-grid.medium/plain/settle | 1.3 µs | 1.6 µs | +0.5% |
| data-grid.medium/plain/steady | 4.59 ms | 6.06 ms | -8.3% |
| data-grid.medium/plain/teardown | 87.6 µs | 216.5 µs | +9.5% |
| dense-dashboard.extreme/compose/burst | 11.38 ms | 14.61 ms | +0.1% |
| dense-dashboard.extreme/compose/cold | 402.7 µs | 1.14 ms | +1.9% |
| dense-dashboard.extreme/compose/counts | 15.94 ms | 15.94 ms | -11.3% |
| dense-dashboard.extreme/compose/settle | 1.1 µs | 1.3 µs | +62.4% |
| dense-dashboard.extreme/compose/steady | 611.3 µs | 655.7 µs | -24.4% |
| dense-dashboard.extreme/compose/teardown | 383.1 µs | 693.0 µs | -10.4% |
| dense-dashboard.extreme/memory/mounted | 1315 KiB | 1315 KiB | +0.7% |
| dense-dashboard.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| dense-dashboard.extreme/plain/burst | 4.01 ms | 8.10 ms | -11.1% |
| dense-dashboard.extreme/plain/cold | 168.8 µs | 437.7 µs | +1.6% |
| dense-dashboard.extreme/plain/settle | 1.1 µs | 4.7 µs | +81.3% |
| dense-dashboard.extreme/plain/steady | 91.1 µs | 104.0 µs | -18.3% |
| dense-dashboard.extreme/plain/teardown | 190.6 µs | 360.6 µs | -7.6% |
| dense-dashboard.large/compose/burst | 4.46 ms | 6.41 ms | +1.4% |
| dense-dashboard.large/compose/cold | 228.0 µs | 565.7 µs | -6.5% |
| dense-dashboard.large/compose/counts | 8.91 ms | 8.91 ms | +19.6% |
| dense-dashboard.large/compose/settle | 0.9 µs | 1.0 µs | +2.9% |
| dense-dashboard.large/compose/steady | 629.7 µs | 676.6 µs | +3.9% |
| dense-dashboard.large/compose/teardown | 184.6 µs | 280.1 µs | +1.6% |
| dense-dashboard.large/memory/mounted | 691 KiB | 691 KiB | +0.0% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.large/plain/burst | 1.66 ms | 4.07 ms | +5.2% |
| dense-dashboard.large/plain/cold | 83.9 µs | 196.7 µs | -4.0% |
| dense-dashboard.large/plain/settle | 1.1 µs | 1.5 µs | +3.7% |
| dense-dashboard.large/plain/steady | 95.0 µs | 116.1 µs | +2.0% |
| dense-dashboard.large/plain/teardown | 74.0 µs | 133.5 µs | -11.6% |
| dense-dashboard.medium/compose/burst | 1.84 ms | 3.18 ms | -41.9% |
| dense-dashboard.medium/compose/cold | 167.8 µs | 341.7 µs | -26.3% |
| dense-dashboard.medium/compose/counts | 3.65 ms | 3.65 ms | -33.0% |
| dense-dashboard.medium/compose/settle | 1.0 µs | 1.1 µs | +51.7% |
| dense-dashboard.medium/compose/steady | 638.5 µs | 676.1 µs | -36.2% |
| dense-dashboard.medium/compose/teardown | 89.7 µs | 133.5 µs | -24.0% |
| dense-dashboard.medium/memory/mounted | 337 KiB | 337 KiB | -0.3% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 837.9 µs | 1.90 ms | -27.2% |
| dense-dashboard.medium/plain/cold | 117.6 µs | 189.1 µs | -17.4% |
| dense-dashboard.medium/plain/settle | 0.8 µs | 1.1 µs | +49.0% |
| dense-dashboard.medium/plain/steady | 91.1 µs | 116.1 µs | -31.6% |
| dense-dashboard.medium/plain/teardown | 38.1 µs | 92.5 µs | -11.7% |
| entities-identity-churn-10.extreme/compose/burst | 45.19 ms | 58.97 ms | +16.2% |
| entities-identity-churn-10.extreme/compose/cold | 31.67 ms | 46.94 ms | -0.7% |
| entities-identity-churn-10.extreme/compose/counts | 168.24 ms | 168.24 ms | +13.0% |
| entities-identity-churn-10.extreme/compose/settle | 1.8 µs | 2.8 µs | +11.2% |
| entities-identity-churn-10.extreme/compose/steady | 49.01 ms | 56.71 ms | +24.4% |
| entities-identity-churn-10.extreme/compose/teardown | 1.40 ms | 1.92 ms | +34.4% |
| entities-identity-churn-10.extreme/memory/mounted | 4493 KiB | 4493 KiB | -0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.extreme/plain/burst | 17.05 ms | 24.44 ms | +20.2% |
| entities-identity-churn-10.extreme/plain/cold | 6.60 ms | 12.79 ms | -34.6% |
| entities-identity-churn-10.extreme/plain/settle | 1.3 µs | 16.4 µs | +13.5% |
| entities-identity-churn-10.extreme/plain/steady | 29.48 ms | 32.37 ms | +18.4% |
| entities-identity-churn-10.extreme/plain/teardown | 365.4 µs | 456.4 µs | +17.6% |
| entities-identity-churn-10.large/compose/burst | 9.61 ms | 15.33 ms | -14.2% |
| entities-identity-churn-10.large/compose/cold | 7.89 ms | 9.06 ms | +19.5% |
| entities-identity-churn-10.large/compose/counts | 40.85 ms | 40.85 ms | -1.7% |
| entities-identity-churn-10.large/compose/settle | 1.1 µs | 1.4 µs | -5.9% |
| entities-identity-churn-10.large/compose/steady | 11.62 ms | 14.31 ms | -3.3% |
| entities-identity-churn-10.large/compose/teardown | 297.1 µs | 497.7 µs | -0.5% |
| entities-identity-churn-10.large/memory/mounted | 1826 KiB | 1826 KiB | +0.5% |
| entities-identity-churn-10.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.large/plain/burst | 3.63 ms | 5.53 ms | +19.5% |
| entities-identity-churn-10.large/plain/cold | 1.61 ms | 3.53 ms | -36.1% |
| entities-identity-churn-10.large/plain/settle | 1.1 µs | 1.6 µs | -11.9% |
| entities-identity-churn-10.large/plain/steady | 7.20 ms | 8.16 ms | +0.7% |
| entities-identity-churn-10.large/plain/teardown | 94.4 µs | 157.5 µs | +14.7% |
| entities-identity-churn-10.medium/compose/burst | 5.42 ms | 9.45 ms | -39.4% |
| entities-identity-churn-10.medium/compose/cold | 5.00 ms | 7.78 ms | -30.1% |
| entities-identity-churn-10.medium/compose/counts | 30.67 ms | 30.67 ms | -22.2% |
| entities-identity-churn-10.medium/compose/settle | 1.0 µs | 1.8 µs | -3.0% |
| entities-identity-churn-10.medium/compose/steady | 5.61 ms | 7.06 ms | -35.6% |
| entities-identity-churn-10.medium/compose/teardown | 188.8 µs | 305.3 µs | -27.8% |
| entities-identity-churn-10.medium/memory/mounted | 983 KiB | 983 KiB | +0.8% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-10.medium/plain/burst | 1.61 ms | 2.51 ms | -34.1% |
| entities-identity-churn-10.medium/plain/cold | 929.0 µs | 3.32 ms | -35.0% |
| entities-identity-churn-10.medium/plain/settle | 1.1 µs | 1.3 µs | +23.2% |
| entities-identity-churn-10.medium/plain/steady | 3.47 ms | 4.84 ms | -37.9% |
| entities-identity-churn-10.medium/plain/teardown | 47.4 µs | 67.6 µs | -33.3% |
| entities-identity-churn-50.extreme/compose/burst | 30.72 ms | 46.76 ms | -5.0% |
| entities-identity-churn-50.extreme/compose/cold | 18.62 ms | 30.41 ms | +3.3% |
| entities-identity-churn-50.extreme/compose/counts | 233.73 ms | 233.73 ms | +6.0% |
| entities-identity-churn-50.extreme/compose/settle | 1.4 µs | 1.7 µs | -27.6% |
| entities-identity-churn-50.extreme/compose/steady | 120.31 ms | 133.71 ms | -2.6% |
| entities-identity-churn-50.extreme/compose/teardown | 941.4 µs | 1.54 ms | -0.9% |
| entities-identity-churn-50.extreme/memory/mounted | 4489 KiB | 4489 KiB | +0.0% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 13.23 ms | 16.23 ms | +7.9% |
| entities-identity-churn-50.extreme/plain/cold | 6.25 ms | 16.72 ms | +31.6% |
| entities-identity-churn-50.extreme/plain/settle | 1.3 µs | 2.0 µs | -10.3% |
| entities-identity-churn-50.extreme/plain/steady | 54.95 ms | 68.09 ms | -3.5% |
| entities-identity-churn-50.extreme/plain/teardown | 295.2 µs | 441.3 µs | -19.3% |
| entities-identity-churn-50.large/compose/burst | 15.63 ms | 26.87 ms | +19.2% |
| entities-identity-churn-50.large/compose/cold | 10.43 ms | 16.64 ms | -9.8% |
| entities-identity-churn-50.large/compose/counts | 110.37 ms | 110.37 ms | +15.5% |
| entities-identity-churn-50.large/compose/settle | 1.3 µs | 15.1 µs | -35.3% |
| entities-identity-churn-50.large/compose/steady | 48.31 ms | 63.14 ms | +13.4% |
| entities-identity-churn-50.large/compose/teardown | 475.5 µs | 494.2 µs | +23.2% |
| entities-identity-churn-50.large/memory/mounted | 1923 KiB | 1923 KiB | +0.0% |
| entities-identity-churn-50.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-identity-churn-50.large/plain/burst | 4.78 ms | 6.93 ms | +9.8% |
| entities-identity-churn-50.large/plain/cold | 2.71 ms | 9.17 ms | -26.8% |
| entities-identity-churn-50.large/plain/settle | 1.0 µs | 2.2 µs | -30.9% |
| entities-identity-churn-50.large/plain/steady | 20.44 ms | 27.92 ms | +9.6% |
| entities-identity-churn-50.large/plain/teardown | 122.3 µs | 161.1 µs | +17.3% |
| entities-identity-churn-50.medium/compose/burst | 5.77 ms | 7.32 ms | -3.3% |
| entities-identity-churn-50.medium/compose/cold | 3.18 ms | 5.72 ms | -6.2% |
| entities-identity-churn-50.medium/compose/counts | 42.69 ms | 42.69 ms | -1.8% |
| entities-identity-churn-50.medium/compose/settle | 1.0 µs | 1.1 µs | -4.0% |
| entities-identity-churn-50.medium/compose/steady | 16.20 ms | 22.10 ms | -5.2% |
| entities-identity-churn-50.medium/compose/teardown | 192.4 µs | 225.8 µs | +4.0% |
| entities-identity-churn-50.medium/memory/mounted | 1077 KiB | 1077 KiB | +0.1% |
| entities-identity-churn-50.medium/memory/teardown | 9 KiB | 9 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 2.22 ms | 4.13 ms | +23.2% |
| entities-identity-churn-50.medium/plain/cold | 829.6 µs | 1.86 ms | -22.5% |
| entities-identity-churn-50.medium/plain/settle | 1.2 µs | 1.3 µs | -2.4% |
| entities-identity-churn-50.medium/plain/steady | 6.79 ms | 8.87 ms | +5.9% |
| entities-identity-churn-50.medium/plain/teardown | 51.6 µs | 79.4 µs | -13.0% |
| entities-identity-churn.extreme/compose/burst | 41.38 ms | 50.76 ms | +3.8% |
| entities-identity-churn.extreme/compose/cold | 23.98 ms | 31.26 ms | +35.3% |
| entities-identity-churn.extreme/compose/counts | 181.18 ms | 181.18 ms | +11.1% |
| entities-identity-churn.extreme/compose/settle | 1.9 µs | 2.7 µs | +28.2% |
| entities-identity-churn.extreme/compose/steady | 73.74 ms | 89.76 ms | +9.6% |
| entities-identity-churn.extreme/compose/teardown | 1.12 ms | 1.37 ms | +10.2% |
| entities-identity-churn.extreme/memory/mounted | 4832 KiB | 4832 KiB | -0.1% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.extreme/plain/burst | 14.05 ms | 20.31 ms | -1.0% |
| entities-identity-churn.extreme/plain/cold | 8.07 ms | 14.63 ms | +65.3% |
| entities-identity-churn.extreme/plain/settle | 1.4 µs | 1.7 µs | +2.8% |
| entities-identity-churn.extreme/plain/steady | 38.07 ms | 47.66 ms | -7.9% |
| entities-identity-churn.extreme/plain/teardown | 477.0 µs | 932.6 µs | +19.5% |
| entities-identity-churn.large/compose/burst | 12.72 ms | 17.74 ms | -15.5% |
| entities-identity-churn.large/compose/cold | 7.90 ms | 13.64 ms | -35.5% |
| entities-identity-churn.large/compose/counts | 68.16 ms | 68.16 ms | -33.3% |
| entities-identity-churn.large/compose/settle | 1.6 µs | 2.7 µs | -12.0% |
| entities-identity-churn.large/compose/steady | 24.22 ms | 31.23 ms | -22.3% |
| entities-identity-churn.large/compose/teardown | 354.6 µs | 680.1 µs | -19.1% |
| entities-identity-churn.large/memory/mounted | 1800 KiB | 1800 KiB | +0.0% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.large/plain/burst | 4.49 ms | 10.14 ms | -2.1% |
| entities-identity-churn.large/plain/cold | 2.87 ms | 5.84 ms | +4.3% |
| entities-identity-churn.large/plain/settle | 1.3 µs | 1.5 µs | +1.5% |
| entities-identity-churn.large/plain/steady | 10.92 ms | 13.45 ms | -32.1% |
| entities-identity-churn.large/plain/teardown | 94.7 µs | 244.3 µs | -24.3% |
| entities-identity-churn.medium/compose/burst | 5.29 ms | 8.38 ms | -13.2% |
| entities-identity-churn.medium/compose/cold | 3.21 ms | 6.03 ms | -9.1% |
| entities-identity-churn.medium/compose/counts | 29.61 ms | 29.61 ms | +1.3% |
| entities-identity-churn.medium/compose/settle | 1.0 µs | 1.1 µs | -1.4% |
| entities-identity-churn.medium/compose/steady | 9.11 ms | 12.11 ms | +1.3% |
| entities-identity-churn.medium/compose/teardown | 174.1 µs | 205.2 µs | +7.4% |
| entities-identity-churn.medium/memory/mounted | 1026 KiB | 1026 KiB | +0.0% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.medium/plain/burst | 1.68 ms | 3.04 ms | +0.5% |
| entities-identity-churn.medium/plain/cold | 1.11 ms | 2.25 ms | -0.7% |
| entities-identity-churn.medium/plain/settle | 1.0 µs | 1.1 µs | -8.0% |
| entities-identity-churn.medium/plain/steady | 5.18 ms | 6.61 ms | +10.1% |
| entities-identity-churn.medium/plain/teardown | 45.8 µs | 62.9 µs | +0.4% |
| entities-integrated.extreme/compose/burst | 15.47 ms | 22.21 ms | -23.7% |
| entities-integrated.extreme/compose/cold | 115.13 ms | 129.62 ms | +19.2% |
| entities-integrated.extreme/compose/counts | 353.32 ms | 353.32 ms | +16.1% |
| entities-integrated.extreme/compose/settle | 1.7 µs | 2.5 µs | -27.5% |
| entities-integrated.extreme/compose/steady | 83.44 ms | 99.29 ms | -3.1% |
| entities-integrated.extreme/compose/teardown | 50.98 ms | 68.79 ms | -11.1% |
| entities-integrated.extreme/memory/mounted | 45338 KiB | 45338 KiB | +0.0% |
| entities-integrated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.extreme/plain/burst | 5.98 ms | 9.48 ms | -7.8% |
| entities-integrated.extreme/plain/cold | 31.40 ms | 43.83 ms | +17.0% |
| entities-integrated.extreme/plain/settle | 1.3 µs | 2.2 µs | -26.6% |
| entities-integrated.extreme/plain/steady | 23.49 ms | 33.03 ms | -8.3% |
| entities-integrated.extreme/plain/teardown | 23.15 ms | 28.89 ms | -4.1% |
| entities-integrated.large/compose/burst | 7.89 ms | 9.32 ms | +1.4% |
| entities-integrated.large/compose/cold | 30.21 ms | 39.62 ms | +2.2% |
| entities-integrated.large/compose/counts | 122.73 ms | 122.73 ms | +4.2% |
| entities-integrated.large/compose/settle | 1.3 µs | 1.9 µs | +3.2% |
| entities-integrated.large/compose/steady | 34.70 ms | 40.64 ms | +2.0% |
| entities-integrated.large/compose/teardown | 11.29 ms | 12.96 ms | +1.0% |
| entities-integrated.large/memory/mounted | 18722 KiB | 18722 KiB | +0.0% |
| entities-integrated.large/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entities-integrated.large/plain/burst | 2.10 ms | 3.58 ms | +4.6% |
| entities-integrated.large/plain/cold | 7.42 ms | 15.11 ms | +30.6% |
| entities-integrated.large/plain/settle | 1.3 µs | 1.5 µs | +8.7% |
| entities-integrated.large/plain/steady | 10.37 ms | 13.68 ms | +10.4% |
| entities-integrated.large/plain/teardown | 4.50 ms | 5.35 ms | +8.5% |
| entities-integrated.medium/compose/burst | 6.31 ms | 7.78 ms | -13.5% |
| entities-integrated.medium/compose/cold | 13.71 ms | 23.33 ms | -23.6% |
| entities-integrated.medium/compose/counts | 66.63 ms | 66.63 ms | -31.7% |
| entities-integrated.medium/compose/settle | 1.8 µs | 3.0 µs | +38.4% |
| entities-integrated.medium/compose/steady | 27.96 ms | 37.52 ms | -27.6% |
| entities-integrated.medium/compose/teardown | 6.68 ms | 7.62 ms | -11.2% |
| entities-integrated.medium/memory/mounted | 10118 KiB | 10118 KiB | -0.0% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.medium/plain/burst | 1.55 ms | 2.24 ms | -31.0% |
| entities-integrated.medium/plain/cold | 5.70 ms | 9.01 ms | +18.6% |
| entities-integrated.medium/plain/settle | 1.4 µs | 2.4 µs | +54.4% |
| entities-integrated.medium/plain/steady | 7.89 ms | 13.06 ms | -29.7% |
| entities-integrated.medium/plain/teardown | 2.19 ms | 2.64 ms | -0.4% |
| entities-relevance-saturated.extreme/compose/burst | 57.53 ms | 75.25 ms | +2.4% |
| entities-relevance-saturated.extreme/compose/cold | 19.19 ms | 29.72 ms | +6.6% |
| entities-relevance-saturated.extreme/compose/counts | 166.31 ms | 166.31 ms | -0.0% |
| entities-relevance-saturated.extreme/compose/settle | 2.1 µs | 2.6 µs | +25.0% |
| entities-relevance-saturated.extreme/compose/steady | 38.83 ms | 63.37 ms | -8.4% |
| entities-relevance-saturated.extreme/compose/teardown | 10.64 ms | 11.47 ms | -0.9% |
| entities-relevance-saturated.extreme/memory/mounted | 13629 KiB | 13629 KiB | -0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-relevance-saturated.extreme/plain/burst | 14.34 ms | 21.47 ms | +5.6% |
| entities-relevance-saturated.extreme/plain/cold | 5.62 ms | 16.66 ms | -4.6% |
| entities-relevance-saturated.extreme/plain/settle | 2.1 µs | 2.5 µs | +34.8% |
| entities-relevance-saturated.extreme/plain/steady | 79.50 ms | 104.09 ms | -2.3% |
| entities-relevance-saturated.extreme/plain/teardown | 1.87 ms | 3.61 ms | +5.7% |
| entities-relevance-saturated.large/compose/burst | 20.18 ms | 30.05 ms | -2.6% |
| entities-relevance-saturated.large/compose/cold | 7.12 ms | 15.37 ms | -5.8% |
| entities-relevance-saturated.large/compose/counts | 74.15 ms | 74.15 ms | +1.7% |
| entities-relevance-saturated.large/compose/settle | 1.5 µs | 1.6 µs | +8.0% |
| entities-relevance-saturated.large/compose/steady | 12.59 ms | 21.52 ms | +5.4% |
| entities-relevance-saturated.large/compose/teardown | 2.36 ms | 2.91 ms | -3.4% |
| entities-relevance-saturated.large/memory/mounted | 5426 KiB | 5426 KiB | +0.1% |
| entities-relevance-saturated.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.large/plain/burst | 3.90 ms | 7.82 ms | -8.2% |
| entities-relevance-saturated.large/plain/cold | 3.00 ms | 6.46 ms | -4.3% |
| entities-relevance-saturated.large/plain/settle | 1.4 µs | 1.5 µs | +9.9% |
| entities-relevance-saturated.large/plain/steady | 22.37 ms | 30.82 ms | -7.1% |
| entities-relevance-saturated.large/plain/teardown | 686.9 µs | 1.05 ms | +2.5% |
| entities-relevance-saturated.medium/compose/burst | 13.59 ms | 20.10 ms | +22.1% |
| entities-relevance-saturated.medium/compose/cold | 5.56 ms | 12.65 ms | +30.1% |
| entities-relevance-saturated.medium/compose/counts | 37.89 ms | 37.89 ms | +36.6% |
| entities-relevance-saturated.medium/compose/settle | 1.0 µs | 1.6 µs | -9.2% |
| entities-relevance-saturated.medium/compose/steady | 7.63 ms | 11.02 ms | +21.3% |
| entities-relevance-saturated.medium/compose/teardown | 1.10 ms | 1.23 ms | +8.1% |
| entities-relevance-saturated.medium/memory/mounted | 2708 KiB | 2708 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 9 KiB | 9 KiB | — |
| entities-relevance-saturated.medium/plain/burst | 2.66 ms | 3.86 ms | +14.2% |
| entities-relevance-saturated.medium/plain/cold | 1.69 ms | 3.25 ms | +2.2% |
| entities-relevance-saturated.medium/plain/settle | 0.8 µs | 1.0 µs | +1.5% |
| entities-relevance-saturated.medium/plain/steady | 17.53 ms | 21.47 ms | +39.3% |
| entities-relevance-saturated.medium/plain/teardown | 351.4 µs | 508.5 µs | +8.3% |
| entities-relevance-sweep.extreme/compose/burst | 133.68 ms | 159.13 ms | +20.8% |
| entities-relevance-sweep.extreme/compose/cold | 32.17 ms | 63.83 ms | +2.3% |
| entities-relevance-sweep.extreme/compose/counts | 369.69 ms | 369.69 ms | +12.1% |
| entities-relevance-sweep.extreme/compose/settle | 1.8 µs | 2.9 µs | -12.5% |
| entities-relevance-sweep.extreme/compose/steady | 122.69 ms | 150.48 ms | +29.7% |
| entities-relevance-sweep.extreme/compose/teardown | 13.18 ms | 17.00 ms | +12.1% |
| entities-relevance-sweep.extreme/memory/mounted | 13777 KiB | 13777 KiB | -0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.extreme/plain/burst | 35.81 ms | 47.23 ms | +11.7% |
| entities-relevance-sweep.extreme/plain/cold | 10.09 ms | 33.39 ms | +29.3% |
| entities-relevance-sweep.extreme/plain/settle | 1.9 µs | 2.2 µs | -5.6% |
| entities-relevance-sweep.extreme/plain/steady | 26.83 ms | 39.80 ms | +13.0% |
| entities-relevance-sweep.extreme/plain/teardown | 3.31 ms | 5.24 ms | -8.0% |
| entities-relevance-sweep.large/compose/burst | 34.42 ms | 43.83 ms | -8.9% |
| entities-relevance-sweep.large/compose/cold | 7.44 ms | 19.43 ms | -2.4% |
| entities-relevance-sweep.large/compose/counts | 96.40 ms | 96.40 ms | +1.5% |
| entities-relevance-sweep.large/compose/settle | 1.5 µs | 1.9 µs | +2.1% |
| entities-relevance-sweep.large/compose/steady | 35.60 ms | 44.16 ms | +7.3% |
| entities-relevance-sweep.large/compose/teardown | 2.75 ms | 3.29 ms | -3.5% |
| entities-relevance-sweep.large/memory/mounted | 5523 KiB | 5523 KiB | -0.2% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.large/plain/burst | 8.46 ms | 11.36 ms | -6.3% |
| entities-relevance-sweep.large/plain/cold | 2.68 ms | 6.59 ms | +1.4% |
| entities-relevance-sweep.large/plain/settle | 1.3 µs | 2.8 µs | -1.9% |
| entities-relevance-sweep.large/plain/steady | 6.73 ms | 10.29 ms | -27.0% |
| entities-relevance-sweep.large/plain/teardown | 646.2 µs | 1.01 ms | +10.0% |
| entities-relevance-sweep.medium/compose/burst | 19.32 ms | 31.02 ms | -9.0% |
| entities-relevance-sweep.medium/compose/cold | 5.43 ms | 13.49 ms | +13.2% |
| entities-relevance-sweep.medium/compose/counts | 75.73 ms | 75.73 ms | +10.5% |
| entities-relevance-sweep.medium/compose/settle | 1.2 µs | 1.3 µs | -24.4% |
| entities-relevance-sweep.medium/compose/steady | 21.20 ms | 26.38 ms | +9.8% |
| entities-relevance-sweep.medium/compose/teardown | 1.20 ms | 1.39 ms | +7.6% |
| entities-relevance-sweep.medium/memory/mounted | 2772 KiB | 2772 KiB | +0.3% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 5.07 ms | 8.77 ms | +6.4% |
| entities-relevance-sweep.medium/plain/cold | 1.66 ms | 3.18 ms | -11.1% |
| entities-relevance-sweep.medium/plain/settle | 0.9 µs | 1.3 µs | -34.9% |
| entities-relevance-sweep.medium/plain/steady | 4.72 ms | 9.73 ms | +14.5% |
| entities-relevance-sweep.medium/plain/teardown | 375.7 µs | 579.1 µs | +8.5% |
| entity-labels-sparse.extreme/compose/burst | 22.02 ms | 28.72 ms | +0.8% |
| entity-labels-sparse.extreme/compose/cold | 17.08 ms | 19.62 ms | +10.5% |
| entity-labels-sparse.extreme/compose/counts | 77.79 ms | 77.79 ms | +3.5% |
| entity-labels-sparse.extreme/compose/settle | 1.5 µs | 1.8 µs | +0.7% |
| entity-labels-sparse.extreme/compose/steady | 2.18 ms | 2.45 ms | +3.5% |
| entity-labels-sparse.extreme/compose/teardown | 10.00 ms | 10.33 ms | +2.1% |
| entity-labels-sparse.extreme/memory/mounted | 12725 KiB | 12725 KiB | +0.1% |
| entity-labels-sparse.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entity-labels-sparse.extreme/plain/burst | 6.52 ms | 8.40 ms | -7.7% |
| entity-labels-sparse.extreme/plain/cold | 5.55 ms | 10.20 ms | +46.0% |
| entity-labels-sparse.extreme/plain/settle | 1.3 µs | 1.8 µs | +8.8% |
| entity-labels-sparse.extreme/plain/steady | 748.5 µs | 796.6 µs | +6.7% |
| entity-labels-sparse.extreme/plain/teardown | 5.33 ms | 6.26 ms | +7.2% |
| entity-labels-sparse.large/compose/burst | 10.04 ms | 12.10 ms | +7.6% |
| entity-labels-sparse.large/compose/cold | 7.72 ms | 11.28 ms | +6.4% |
| entity-labels-sparse.large/compose/counts | 29.93 ms | 29.93 ms | +0.5% |
| entity-labels-sparse.large/compose/settle | 1.3 µs | 1.4 µs | +10.3% |
| entity-labels-sparse.large/compose/steady | 1.16 ms | 1.39 ms | +7.6% |
| entity-labels-sparse.large/compose/teardown | 3.58 ms | 3.87 ms | +10.2% |
| entity-labels-sparse.large/memory/mounted | 6603 KiB | 6603 KiB | +0.1% |
| entity-labels-sparse.large/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entity-labels-sparse.large/plain/burst | 3.16 ms | 4.92 ms | +4.9% |
| entity-labels-sparse.large/plain/cold | 2.95 ms | 4.23 ms | +5.4% |
| entity-labels-sparse.large/plain/settle | 1.2 µs | 1.3 µs | +7.1% |
| entity-labels-sparse.large/plain/steady | 353.5 µs | 398.4 µs | -0.5% |
| entity-labels-sparse.large/plain/teardown | 1.68 ms | 1.97 ms | +2.4% |
| entity-labels-sparse.medium/compose/burst | 3.39 ms | 5.43 ms | -19.0% |
| entity-labels-sparse.medium/compose/cold | 2.81 ms | 4.54 ms | -12.4% |
| entity-labels-sparse.medium/compose/counts | 12.18 ms | 12.18 ms | -13.4% |
| entity-labels-sparse.medium/compose/settle | 1.0 µs | 1.9 µs | +56.0% |
| entity-labels-sparse.medium/compose/steady | 486.5 µs | 561.7 µs | -16.1% |
| entity-labels-sparse.medium/compose/teardown | 1.03 ms | 1.25 ms | -7.6% |
| entity-labels-sparse.medium/memory/mounted | 2921 KiB | 2921 KiB | +0.0% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.medium/plain/burst | 978.3 µs | 1.83 ms | -29.5% |
| entity-labels-sparse.medium/plain/cold | 956.3 µs | 2.45 ms | -8.5% |
| entity-labels-sparse.medium/plain/settle | 1.0 µs | 1.4 µs | +99.2% |
| entity-labels-sparse.medium/plain/steady | 147.9 µs | 184.0 µs | -6.2% |
| entity-labels-sparse.medium/plain/teardown | 398.7 µs | 614.2 µs | -9.9% |
| entity-labels.extreme/compose/burst | 34.05 ms | 37.54 ms | +15.0% |
| entity-labels.extreme/compose/cold | 29.17 ms | 36.34 ms | +16.3% |
| entity-labels.extreme/compose/counts | 141.14 ms | 141.14 ms | +30.8% |
| entity-labels.extreme/compose/settle | 1.6 µs | 2.3 µs | -14.3% |
| entity-labels.extreme/compose/steady | 25.42 ms | 27.26 ms | +46.1% |
| entity-labels.extreme/compose/teardown | 13.55 ms | 14.93 ms | -1.2% |
| entity-labels.extreme/memory/mounted | 13422 KiB | 13422 KiB | -0.1% |
| entity-labels.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entity-labels.extreme/plain/burst | 7.98 ms | 10.92 ms | -20.8% |
| entity-labels.extreme/plain/cold | 9.51 ms | 13.39 ms | +17.2% |
| entity-labels.extreme/plain/settle | 1.0 µs | 1.2 µs | -25.4% |
| entity-labels.extreme/plain/steady | 855.8 µs | 954.6 µs | -11.6% |
| entity-labels.extreme/plain/teardown | 5.98 ms | 6.35 ms | -8.3% |
| entity-labels.large/compose/burst | 10.76 ms | 12.22 ms | -1.8% |
| entity-labels.large/compose/cold | 8.80 ms | 10.63 ms | +7.0% |
| entity-labels.large/compose/counts | 42.93 ms | 42.93 ms | +0.6% |
| entity-labels.large/compose/settle | 1.3 µs | 2.4 µs | +4.5% |
| entity-labels.large/compose/steady | 6.27 ms | 6.73 ms | -0.9% |
| entity-labels.large/compose/teardown | 3.70 ms | 4.02 ms | +0.8% |
| entity-labels.large/memory/mounted | 6969 KiB | 6969 KiB | +0.0% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.large/plain/burst | 2.72 ms | 4.68 ms | -24.3% |
| entity-labels.large/plain/cold | 2.84 ms | 4.17 ms | +35.2% |
| entity-labels.large/plain/settle | 1.2 µs | 1.4 µs | +3.2% |
| entity-labels.large/plain/steady | 345.3 µs | 405.3 µs | +1.2% |
| entity-labels.large/plain/teardown | 1.65 ms | 2.00 ms | -0.4% |
| entity-labels.medium/compose/burst | 5.61 ms | 7.21 ms | +18.0% |
| entity-labels.medium/compose/cold | 5.13 ms | 8.88 ms | +21.9% |
| entity-labels.medium/compose/counts | 25.54 ms | 25.54 ms | +18.6% |
| entity-labels.medium/compose/settle | 0.7 µs | 0.9 µs | -35.3% |
| entity-labels.medium/compose/steady | 4.88 ms | 5.32 ms | +30.8% |
| entity-labels.medium/compose/teardown | 1.50 ms | 2.34 ms | +5.3% |
| entity-labels.medium/memory/mounted | 3088 KiB | 3088 KiB | -0.0% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.54 ms | 2.59 ms | +20.1% |
| entity-labels.medium/plain/cold | 1.45 ms | 4.65 ms | -14.1% |
| entity-labels.medium/plain/settle | 0.7 µs | 1.3 µs | -34.1% |
| entity-labels.medium/plain/steady | 223.4 µs | 279.1 µs | +14.0% |
| entity-labels.medium/plain/teardown | 562.1 µs | 667.3 µs | +14.4% |
| events/compose | 8.54 ms | 9.33 ms | +4.0% |
| events/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 7.05 ms | 8.71 ms | -4.8% |
| inspector.extreme/compose/burst | 5.40 ms | 6.38 ms | -4.4% |
| inspector.extreme/compose/cold | 12.21 ms | 19.81 ms | -3.4% |
| inspector.extreme/compose/counts | 24.13 ms | 24.13 ms | +0.8% |
| inspector.extreme/compose/settle | 1.2 µs | 1.8 µs | -1.8% |
| inspector.extreme/compose/steady | 147.4 µs | 160.8 µs | -5.9% |
| inspector.extreme/compose/teardown | 1.84 ms | 3.00 ms | -7.2% |
| inspector.extreme/memory/mounted | 18671 KiB | 18671 KiB | +0.0% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| inspector.extreme/plain/burst | 1.01 ms | 1.41 ms | -0.6% |
| inspector.extreme/plain/cold | 4.85 ms | 6.09 ms | -7.2% |
| inspector.extreme/plain/settle | 0.8 µs | 1.2 µs | +0.6% |
| inspector.extreme/plain/steady | 60.0 µs | 74.5 µs | +1.1% |
| inspector.extreme/plain/teardown | 4.50 ms | 4.79 ms | -0.7% |
| inspector.large/compose/burst | 3.63 ms | 4.32 ms | +20.4% |
| inspector.large/compose/cold | 7.55 ms | 13.11 ms | +14.1% |
| inspector.large/compose/counts | 16.07 ms | 16.07 ms | +11.7% |
| inspector.large/compose/settle | 0.7 µs | 5.5 µs | -11.3% |
| inspector.large/compose/steady | 191.4 µs | 216.5 µs | +5.0% |
| inspector.large/compose/teardown | 1.05 ms | 1.57 ms | +9.8% |
| inspector.large/memory/mounted | 6669 KiB | 6669 KiB | +0.0% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 804.1 µs | 921.1 µs | +44.8% |
| inspector.large/plain/cold | 3.05 ms | 4.00 ms | +3.1% |
| inspector.large/plain/settle | 0.6 µs | 0.7 µs | +5.3% |
| inspector.large/plain/steady | 64.1 µs | 69.6 µs | +26.5% |
| inspector.large/plain/teardown | 1.56 ms | 1.68 ms | +10.1% |
| inspector.medium/compose/burst | 718.3 µs | 791.6 µs | -30.2% |
| inspector.medium/compose/cold | 1.27 ms | 2.80 ms | -23.5% |
| inspector.medium/compose/counts | 3.58 ms | 3.58 ms | -20.2% |
| inspector.medium/compose/settle | 0.6 µs | 0.7 µs | +20.4% |
| inspector.medium/compose/steady | 120.6 µs | 155.1 µs | -23.8% |
| inspector.medium/compose/teardown | 268.6 µs | 649.9 µs | -21.3% |
| inspector.medium/memory/mounted | 1916 KiB | 1916 KiB | -0.4% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 159.6 µs | 198.8 µs | -15.8% |
| inspector.medium/plain/cold | 699.0 µs | 2.30 ms | -16.7% |
| inspector.medium/plain/settle | 0.4 µs | 0.6 µs | +29.1% |
| inspector.medium/plain/steady | 43.0 µs | 75.7 µs | -7.4% |
| inspector.medium/plain/teardown | 265.6 µs | 414.8 µs | -10.8% |
| keyed-append/compose | 725.1 µs | 1.26 ms | +1.5% |
| keyed-append/memory/mounted | 2313 KiB | 2313 KiB | +0.3% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-append/plain | 1.10 ms | 1.20 ms | -3.6% |
| keyed-insert/compose | 1.59 ms | 1.84 ms | -38.2% |
| keyed-insert/memory/mounted | 2313 KiB | 2313 KiB | +0.0% |
| keyed-insert/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-insert/plain | 1.38 ms | 1.59 ms | -19.8% |
| keyed-prepend/compose | 2.27 ms | 2.71 ms | -2.5% |
| keyed-prepend/memory/mounted | 2305 KiB | 2305 KiB | +0.0% |
| keyed-prepend/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-prepend/plain | 1.32 ms | 1.58 ms | +0.9% |
| keyed-remove/compose | 2.41 ms | 2.90 ms | +31.9% |
| keyed-remove/memory/mounted | 2317 KiB | 2317 KiB | +0.3% |
| keyed-remove/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-remove/plain | 1.65 ms | 2.01 ms | +35.1% |
| keyed-replace/compose | 33.56 ms | 41.60 ms | +3.5% |
| keyed-replace/memory/mounted | 2356 KiB | 2356 KiB | +0.0% |
| keyed-replace/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-replace/plain | 19.66 ms | 26.10 ms | +2.0% |
| keyed-reverse/compose | 1.54 ms | 1.65 ms | -47.0% |
| keyed-reverse/memory/mounted | 2325 KiB | 2325 KiB | +0.0% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 1.02 ms | 1.08 ms | -27.0% |
| keyed-rotate/compose | 1.52 ms | 1.59 ms | -0.8% |
| keyed-rotate/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-rotate/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-rotate/plain | 982.6 µs | 1.07 ms | +2.7% |
| keyed-shuffle/compose | 1.56 ms | 1.70 ms | -28.9% |
| keyed-shuffle/memory/mounted | 2317 KiB | 2317 KiB | -0.3% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.05 ms | 1.20 ms | -7.7% |
| mount-cycles/compose | 15.28 ms | 19.46 ms | +3.0% |
| mount-cycles/memory/mounted | 1 KiB | 1 KiB | -88.9% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | — |
| mount-cycles/plain | 12.28 ms | 13.47 ms | +16.6% |
| mount-dispose/compose | 8.76 ms | 12.86 ms | +25.7% |
| mount-dispose/memory/mounted | 0 KiB | 0 KiB | — |
| mount-dispose/memory/teardown | 1 KiB | 1 KiB | — |
| mount-dispose/plain | 6.68 ms | 9.26 ms | +29.3% |
| ordered-window-scroll/compose | 250.4 µs | 267.5 µs | +19.9% |
| ordered-window-scroll/memory/mounted | 1189 KiB | 1189 KiB | +0.0% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/compose | 6.50 ms | 7.29 ms | -3.8% |
| projection-keyed-append-500/memory/mounted | 3410 KiB | 3410 KiB | -0.2% |
| projection-keyed-append-500/memory/teardown | 8 KiB | 8 KiB | — |
| projection-keyed-append-500/plain | 1.71 ms | 2.39 ms | -13.7% |
| projection-observe-100/compose | 1.24 ms | 1.64 ms | +19.8% |
| projection-observe-100/memory/mounted | 66 KiB | 66 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 1.36 ms | 1.41 ms | +18.5% |
| projection-selection-500/memory/mounted | 4343 KiB | 4343 KiB | +0.0% |
| projection-selection-500/memory/teardown | 9 KiB | 9 KiB | — |
| projection-selection-500/plain | 173.8 µs | 181.3 µs | +13.5% |
| scene-2d.extreme/compose/burst | 27.83 ms | 36.71 ms | +2.7% |
| scene-2d.extreme/compose/cold | 12.00 ms | 17.01 ms | +6.5% |
| scene-2d.extreme/compose/counts | 217.47 ms | 217.47 ms | +14.6% |
| scene-2d.extreme/compose/settle | 1.6 µs | 2.2 µs | -34.1% |
| scene-2d.extreme/compose/steady | 88.57 ms | 100.82 ms | +22.0% |
| scene-2d.extreme/compose/teardown | 1.08 ms | 1.70 ms | +1.4% |
| scene-2d.extreme/memory/mounted | 10257 KiB | 10257 KiB | -0.1% |
| scene-2d.extreme/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| scene-2d.extreme/plain/burst | 8.72 ms | 20.07 ms | +5.8% |
| scene-2d.extreme/plain/cold | 1.50 ms | 2.56 ms | +10.7% |
| scene-2d.extreme/plain/settle | 1.2 µs | 1.7 µs | -32.1% |
| scene-2d.extreme/plain/steady | 51.04 ms | 56.15 ms | +15.6% |
| scene-2d.extreme/plain/teardown | 527.3 µs | 707.7 µs | -3.8% |
| scene-2d.large/compose/burst | 27.50 ms | 34.54 ms | +10.3% |
| scene-2d.large/compose/cold | 5.31 ms | 13.78 ms | +17.7% |
| scene-2d.large/compose/counts | 196.49 ms | 196.49 ms | +19.1% |
| scene-2d.large/compose/settle | 1.1 µs | 4.9 µs | -14.9% |
| scene-2d.large/compose/steady | 90.23 ms | 97.22 ms | +30.7% |
| scene-2d.large/compose/teardown | 1.16 ms | 1.53 ms | +13.5% |
| scene-2d.large/memory/mounted | 4287 KiB | 4287 KiB | +0.0% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.large/plain/burst | 8.69 ms | 11.41 ms | +0.6% |
| scene-2d.large/plain/cold | 2.27 ms | 2.72 ms | +20.3% |
| scene-2d.large/plain/settle | 0.9 µs | 1.4 µs | -32.3% |
| scene-2d.large/plain/steady | 53.40 ms | 58.45 ms | +30.7% |
| scene-2d.large/plain/teardown | 531.0 µs | 707.1 µs | +6.3% |
| scene-2d.medium/compose/burst | 21.15 ms | 27.35 ms | +10.2% |
| scene-2d.medium/compose/cold | 3.72 ms | 6.86 ms | +7.7% |
| scene-2d.medium/compose/counts | 148.76 ms | 148.76 ms | +20.0% |
| scene-2d.medium/compose/settle | 1.2 µs | 1.6 µs | -33.8% |
| scene-2d.medium/compose/steady | 67.22 ms | 70.71 ms | +24.3% |
| scene-2d.medium/compose/teardown | 889.4 µs | 1.69 ms | +8.9% |
| scene-2d.medium/memory/mounted | 2357 KiB | 2357 KiB | -0.0% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 7.47 ms | 9.33 ms | +1.9% |
| scene-2d.medium/plain/cold | 1.39 ms | 3.17 ms | +12.0% |
| scene-2d.medium/plain/settle | 1.0 µs | 1.4 µs | -33.2% |
| scene-2d.medium/plain/steady | 39.01 ms | 42.13 ms | +12.1% |
| scene-2d.medium/plain/teardown | 449.6 µs | 572.0 µs | +3.7% |
| scene-3d/compose | 8.44 ms | 9.39 ms | +32.9% |
| scene-3d/memory/mounted | 1366 KiB | 1366 KiB | +1.2% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-3d/plain | 3.67 ms | 4.51 ms | +18.8% |
| session-cycle.extreme/compose/burst | 93.75 ms | 162.32 ms | -12.1% |
| session-cycle.extreme/compose/cold | 3.9 µs | 8.2 µs | -18.6% |
| session-cycle.extreme/compose/counts | 335.08 ms | 335.08 ms | +3.0% |
| session-cycle.extreme/compose/settle | 2.1 µs | 2.6 µs | -3.9% |
| session-cycle.extreme/compose/steady | 197.17 ms | 241.94 ms | -0.8% |
| session-cycle.extreme/compose/teardown | 2.2 µs | 2.4 µs | -5.2% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| session-cycle.extreme/plain/burst | 121.24 ms | 161.94 ms | -15.8% |
| session-cycle.extreme/plain/cold | 4.0 µs | 7.0 µs | -16.1% |
| session-cycle.extreme/plain/settle | 2.2 µs | 2.8 µs | -16.8% |
| session-cycle.extreme/plain/steady | 200.51 ms | 239.26 ms | +6.1% |
| session-cycle.extreme/plain/teardown | 2.1 µs | 2.7 µs | -17.0% |
| session-cycle.large/compose/burst | 56.05 ms | 64.84 ms | +25.8% |
| session-cycle.large/compose/cold | 3.4 µs | 6.5 µs | -18.4% |
| session-cycle.large/compose/counts | 118.70 ms | 118.70 ms | +1.0% |
| session-cycle.large/compose/settle | 1.5 µs | 14.5 µs | -17.9% |
| session-cycle.large/compose/steady | 59.68 ms | 82.91 ms | +0.5% |
| session-cycle.large/compose/teardown | 1.8 µs | 2.1 µs | -14.7% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | +100.0% |
| session-cycle.large/memory/teardown | 1 KiB | 1 KiB | — |
| session-cycle.large/plain/burst | 43.55 ms | 49.94 ms | +18.0% |
| session-cycle.large/plain/cold | 3.8 µs | 5.6 µs | -17.9% |
| session-cycle.large/plain/settle | 1.8 µs | 2.6 µs | -9.8% |
| session-cycle.large/plain/steady | 62.88 ms | 81.57 ms | +0.8% |
| session-cycle.large/plain/teardown | 1.7 µs | 2.2 µs | -13.9% |
| session-cycle.medium/compose/burst | 15.62 ms | 21.91 ms | +20.5% |
| session-cycle.medium/compose/cold | 3.0 µs | 8.4 µs | -8.3% |
| session-cycle.medium/compose/counts | 41.62 ms | 41.62 ms | +21.6% |
| session-cycle.medium/compose/settle | 1.1 µs | 2.3 µs | -20.4% |
| session-cycle.medium/compose/steady | 18.89 ms | 31.55 ms | +32.8% |
| session-cycle.medium/compose/teardown | 1.1 µs | 1.9 µs | -22.6% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | — |
| session-cycle.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| session-cycle.medium/plain/burst | 11.28 ms | 17.53 ms | +11.2% |
| session-cycle.medium/plain/cold | 3.0 µs | 3.8 µs | +0.4% |
| session-cycle.medium/plain/settle | 1.1 µs | 1.6 µs | -11.7% |
| session-cycle.medium/plain/steady | 13.46 ms | 23.35 ms | -17.8% |
| session-cycle.medium/plain/teardown | 0.9 µs | 1.4 µs | -18.9% |
| spatial-scene.extreme/compose/burst | 81.63 ms | 94.79 ms | -4.2% |
| spatial-scene.extreme/compose/cold | 10.76 ms | 12.95 ms | +59.9% |
| spatial-scene.extreme/compose/counts | 164.83 ms | 164.83 ms | -8.8% |
| spatial-scene.extreme/compose/settle | 1.5 µs | 2.0 µs | +13.8% |
| spatial-scene.extreme/compose/steady | 40.09 ms | 47.56 ms | +10.2% |
| spatial-scene.extreme/compose/teardown | 2.96 ms | 4.08 ms | +7.5% |
| spatial-scene.extreme/memory/mounted | 7196 KiB | 7196 KiB | -2.2% |
| spatial-scene.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| spatial-scene.extreme/plain/burst | 38.26 ms | 47.93 ms | -11.9% |
| spatial-scene.extreme/plain/cold | 2.32 ms | 5.58 ms | -14.3% |
| spatial-scene.extreme/plain/settle | 1.6 µs | 2.4 µs | -14.5% |
| spatial-scene.extreme/plain/steady | 54.71 ms | 61.56 ms | -0.5% |
| spatial-scene.extreme/plain/teardown | 1.43 ms | 2.14 ms | +4.8% |
| spatial-scene.large/compose/burst | 35.41 ms | 38.76 ms | +31.2% |
| spatial-scene.large/compose/cold | 3.26 ms | 7.14 ms | +25.5% |
| spatial-scene.large/compose/counts | 73.99 ms | 73.99 ms | +29.4% |
| spatial-scene.large/compose/settle | 0.9 µs | 1.2 µs | -20.4% |
| spatial-scene.large/compose/steady | 19.47 ms | 22.54 ms | +39.5% |
| spatial-scene.large/compose/teardown | 891.5 µs | 1.75 ms | +31.1% |
| spatial-scene.large/memory/mounted | 1864 KiB | 1864 KiB | +0.4% |
| spatial-scene.large/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.large/plain/burst | 10.58 ms | 18.52 ms | +1.2% |
| spatial-scene.large/plain/cold | 1.03 ms | 3.90 ms | -0.3% |
| spatial-scene.large/plain/settle | 0.9 µs | 1.6 µs | +3.4% |
| spatial-scene.large/plain/steady | 24.16 ms | 25.80 ms | +29.6% |
| spatial-scene.large/plain/teardown | 337.0 µs | 406.1 µs | +33.5% |
| spatial-scene.medium/compose/burst | 8.91 ms | 13.37 ms | -32.7% |
| spatial-scene.medium/compose/cold | 898.2 µs | 1.53 ms | -33.4% |
| spatial-scene.medium/compose/counts | 25.13 ms | 25.13 ms | -30.5% |
| spatial-scene.medium/compose/settle | 1.2 µs | 1.6 µs | +6.7% |
| spatial-scene.medium/compose/steady | 6.49 ms | 8.05 ms | -36.6% |
| spatial-scene.medium/compose/teardown | 231.8 µs | 415.0 µs | -28.0% |
| spatial-scene.medium/memory/mounted | 741 KiB | 741 KiB | +0.0% |
| spatial-scene.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| spatial-scene.medium/plain/burst | 3.56 ms | 5.18 ms | -19.9% |
| spatial-scene.medium/plain/cold | 289.9 µs | 689.3 µs | -26.9% |
| spatial-scene.medium/plain/settle | 1.2 µs | 1.5 µs | +30.0% |
| spatial-scene.medium/plain/steady | 6.65 ms | 7.37 ms | -27.0% |
| spatial-scene.medium/plain/teardown | 92.9 µs | 200.2 µs | -6.8% |
| status-panel/compose | 352.5 µs | 396.2 µs | +0.6% |
| status-panel/memory/mounted | 50 KiB | 50 KiB | +0.0% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 62.1 µs | 341.7 µs | +4.3% |
| unwind/compose | 4.64 ms | 5.48 ms | +7.0% |
| unwind/memory/mounted | 0 KiB | 0 KiB | — |
| unwind/memory/teardown | 0 KiB | 0 KiB | — |
| unwind/plain | 3.65 ms | 4.93 ms | +4.9% |
| update-batched/compose | 2.32 ms | 2.61 ms | +41.4% |
| update-batched/memory/mounted | 2016 KiB | 2016 KiB | +0.0% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 1.01 ms | 1.14 ms | +34.6% |
| update-fanout/compose | 934.3 µs | 975.9 µs | -24.0% |
| update-fanout/memory/mounted | 1990 KiB | 1990 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 547.4 µs | 559.2 µs | -17.4% |
| update-leaf/compose | 30.7 µs | 51.5 µs | +1.7% |
| update-leaf/memory/mounted | 3026 KiB | 3026 KiB | +0.0% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-leaf/plain | 15.7 µs | 31.2 µs | -1.9% |
| update-repeated/compose | 259.8 µs | 274.7 µs | +14.0% |
| update-repeated/memory/mounted | 17 KiB | 17 KiB | -29.2% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-repeated/plain | 43.9 µs | 44.4 µs | +18.5% |
| virtual-filtered-list.extreme/compose/burst | 584.17 ms | 615.99 ms | -7.6% |
| virtual-filtered-list.extreme/compose/cold | 341.55 ms | 362.81 ms | -10.6% |
| virtual-filtered-list.extreme/compose/counts | 933.53 ms | 933.53 ms | -9.9% |
| virtual-filtered-list.extreme/compose/settle | 3.4 µs | 4.1 µs | +40.3% |
| virtual-filtered-list.extreme/compose/steady | 8.88 ms | 12.00 ms | -2.6% |
| virtual-filtered-list.extreme/compose/teardown | 573.6 µs | 684.4 µs | +7.4% |
| virtual-filtered-list.extreme/memory/mounted | 29108 KiB | 29108 KiB | +0.1% |
| virtual-filtered-list.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| virtual-filtered-list.extreme/plain/burst | 523.43 ms | 577.95 ms | -11.6% |
| virtual-filtered-list.extreme/plain/cold | 326.39 ms | 362.94 ms | -11.5% |
| virtual-filtered-list.extreme/plain/settle | 3.5 µs | 9.9 µs | +34.6% |
| virtual-filtered-list.extreme/plain/steady | 7.98 ms | 15.38 ms | -8.0% |
| virtual-filtered-list.extreme/plain/teardown | 232.2 µs | 554.8 µs | +46.8% |
| virtual-filtered-list.large/compose/burst | 84.16 ms | 88.29 ms | -3.8% |
| virtual-filtered-list.large/compose/cold | 49.32 ms | 51.90 ms | -1.4% |
| virtual-filtered-list.large/compose/counts | 148.91 ms | 148.91 ms | -1.1% |
| virtual-filtered-list.large/compose/settle | 1.6 µs | 17.9 µs | -6.1% |
| virtual-filtered-list.large/compose/steady | 8.24 ms | 13.31 ms | +2.6% |
| virtual-filtered-list.large/compose/teardown | 265.7 µs | 594.4 µs | +7.4% |
| virtual-filtered-list.large/memory/mounted | 6532 KiB | 6532 KiB | +0.1% |
| virtual-filtered-list.large/memory/teardown | 0 KiB | 0 KiB | — |
| virtual-filtered-list.large/plain/burst | 75.93 ms | 78.11 ms | +2.5% |
| virtual-filtered-list.large/plain/cold | 47.37 ms | 51.32 ms | +1.3% |
| virtual-filtered-list.large/plain/settle | 1.9 µs | 2.2 µs | +56.5% |
| virtual-filtered-list.large/plain/steady | 4.63 ms | 7.85 ms | -13.9% |
| virtual-filtered-list.large/plain/teardown | 89.3 µs | 121.6 µs | +25.9% |
| virtual-filtered-list.medium/compose/burst | 24.18 ms | 26.01 ms | +9.2% |
| virtual-filtered-list.medium/compose/cold | 12.05 ms | 12.72 ms | +20.4% |
| virtual-filtered-list.medium/compose/counts | 53.92 ms | 53.92 ms | +21.2% |
| virtual-filtered-list.medium/compose/settle | 0.7 µs | 1.0 µs | -38.6% |
| virtual-filtered-list.medium/compose/steady | 11.60 ms | 13.51 ms | +44.2% |
| virtual-filtered-list.medium/compose/teardown | 223.4 µs | 242.0 µs | +17.4% |
| virtual-filtered-list.medium/memory/mounted | 1658 KiB | 1658 KiB | +0.5% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | — |
| virtual-filtered-list.medium/plain/burst | 18.71 ms | 20.56 ms | +18.5% |
| virtual-filtered-list.medium/plain/cold | 11.19 ms | 11.61 ms | +22.6% |
| virtual-filtered-list.medium/plain/settle | 0.7 µs | 1.1 µs | -35.9% |
| virtual-filtered-list.medium/plain/steady | 4.90 ms | 7.53 ms | +14.1% |
| virtual-filtered-list.medium/plain/teardown | 66.0 µs | 97.2 µs | +23.8% |

## Trends over the last 3 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 3
    line [5309.1, 3930.7, 2825.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [3258.4, 4532.7, 4595.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [6300.8, 6879.1, 5534.5]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [39322.4, 39055.0, 40096.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.5, 0.9, 0.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [12225.0, 13538.2, 13764.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1139.8, 1618.4, 1664.9]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [2531.8, 1775.5, 1773.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [3507.7, 3820.0, 4369.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [42614.6, 29082.1, 30741.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.6, 0.7, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [15652.8, 10726.8, 10772.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [907.6, 734.1, 840.2]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [855.0, 1082.2, 597.2]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [2012.2, 1484.5, 980.0]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [17411.7, 20674.8, 11676.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.0, 0.6, 0.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [5968.8, 7851.1, 4546.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [486.5, 349.8, 220.2]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 3
    line [2500.0, 2445.7, 2552.2]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 3
    line [625.7, 593.2, 553.0]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 3
    line [6577.0, 7311.7, 7794.2]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 3
    line [110736.8, 92567.8, 107819.9]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [741803.2, 833069.7, 646100.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [448922.9, 495198.1, 366116.4]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [1261835.8, 1380213.8, 1048610.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.4, 2.2, 3.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [12042.9, 16924.0, 9783.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1297.7, 1490.0, 1240.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [107366.7, 90474.6, 91154.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [60597.7, 50873.8, 50626.4]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [187195.8, 155968.0, 159034.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.7, 1.2, 1.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [9406.9, 7679.9, 9842.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [494.4, 467.0, 483.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [37079.7, 42528.1, 41736.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [20437.5, 22692.4, 22261.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [67948.5, 86389.4, 83366.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.7, 1.2, 1.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [6830.0, 9426.0, 8612.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [189.7, 227.9, 241.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [15859.4, 11369.8, 11380.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [617.0, 395.0, 402.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [19888.8, 17984.6, 15943.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.8, 0.7, 1.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [1031.3, 809.0, 611.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [534.2, 427.7, 383.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [5969.8, 4400.4, 4461.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [267.1, 244.0, 228.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [11158.1, 7452.1, 8912.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.6, 0.9, 0.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [832.7, 605.9, 629.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [214.7, 181.6, 184.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [2465.9, 3169.8, 1842.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [205.7, 227.7, 167.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [4367.6, 5450.8, 3653.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.6, 0.6, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [836.2, 1000.5, 638.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [102.9, 118.0, 89.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [54152.9, 38892.5, 45185.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [36900.6, 31896.7, 31671.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [231825.1, 148883.4, 168242.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.6, 1.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [65539.5, 39402.9, 49010.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1840.1, 1039.8, 1397.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [8829.0, 11203.0, 9607.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [7156.8, 6599.3, 7889.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [32372.8, 41535.4, 40845.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.8, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [8861.5, 12010.3, 11616.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [249.7, 298.8, 297.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [6648.1, 8948.4, 5421.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4388.3, 7160.6, 5002.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [27526.7, 39401.4, 30670.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.1, 1.1, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [6512.3, 8710.6, 5612.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [186.7, 261.4, 188.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [32152.0, 32352.8, 30723.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [18926.3, 18025.8, 18617.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [235510.7, 220474.6, 233726.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.7, 1.9, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [110593.1, 123523.4, 120306.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [840.0, 950.1, 941.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [19771.0, 13105.3, 15625.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [11531.2, 11559.5, 10430.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [138481.5, 95590.1, 110374.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.8, 2.0, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [63489.7, 42617.3, 48311.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [598.3, 385.9, 475.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [7274.4, 5968.9, 5774.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4498.9, 3389.8, 3180.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [47630.5, 43461.1, 42686.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 1.1, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [19165.7, 17078.7, 16195.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [227.6, 185.0, 192.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [47282.1, 39873.7, 41379.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [30851.5, 17725.6, 23982.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [217514.2, 163017.7, 181183.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.2, 1.5, 1.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [72057.9, 67266.9, 73735.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1221.8, 1013.4, 1116.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [14497.1, 15063.9, 12724.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [10648.3, 12250.2, 7900.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [82788.8, 102189.2, 68158.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.0, 1.8, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [26448.7, 31174.5, 24215.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [413.7, 438.2, 354.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [4432.0, 6096.5, 5293.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [3171.3, 3527.2, 3206.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [20153.5, 29228.1, 29605.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.8, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [7376.7, 8990.8, 9108.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [130.3, 162.1, 174.1]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [15580.6, 20270.6, 15467.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [92065.5, 96593.1, 115131.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [314246.7, 304359.4, 353318.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.0, 2.3, 1.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [85114.5, 86145.4, 83442.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [57234.6, 57364.2, 50976.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [7439.6, 7781.5, 7894.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [33029.2, 29556.5, 30212.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [135531.8, 117804.6, 122729.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.5, 1.2, 1.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [37117.6, 34009.4, 34700.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [13188.6, 11168.8, 11285.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [5859.2, 7296.3, 6313.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [17188.8, 17946.9, 13707.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [79142.3, 97523.6, 66630.0]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.6, 1.3, 1.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [29631.9, 38628.0, 27959.1]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [7159.0, 7520.6, 6676.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [50373.1, 56168.2, 57526.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [20514.4, 18001.8, 19193.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [150804.7, 166373.4, 166312.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.7, 1.7, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [27089.9, 42399.3, 38830.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [9680.6, 10738.5, 10642.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [17769.5, 20721.5, 20183.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [6322.1, 7554.1, 7115.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [46158.2, 72940.6, 74148.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.1, 1.4, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [8837.0, 11942.8, 12587.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2067.3, 2443.3, 2359.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [14073.0, 11126.3, 13590.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [6365.9, 4274.1, 5561.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [43165.9, 27743.2, 37889.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.1, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [8343.0, 6289.1, 7630.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1354.1, 1018.9, 1101.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [172645.3, 110678.3, 133676.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [29472.4, 31457.8, 32170.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [436124.2, 329656.0, 369693.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.6, 2.1, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [153499.9, 94572.1, 122687.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [15300.6, 11756.0, 13180.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [27012.3, 37780.6, 34417.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [6346.2, 7629.0, 7444.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [76461.3, 95000.5, 96401.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.4, 1.5, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [24619.0, 33180.5, 35598.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2513.6, 2848.3, 2749.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [19371.1, 21235.8, 19321.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4788.9, 4801.1, 5434.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [60064.8, 68514.5, 75731.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.8, 1.6, 1.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [16543.8, 19316.0, 21200.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1354.8, 1114.5, 1199.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [24998.5, 21857.9, 22023.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [21655.9, 15455.1, 17076.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [91880.3, 75132.1, 77791.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.8, 1.5, 1.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [2635.3, 2111.4, 2184.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [11502.9, 9802.1, 10003.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [11400.3, 9328.7, 10035.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [8946.3, 7253.0, 7720.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [36052.9, 29772.9, 29928.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.9, 1.1, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [1350.8, 1077.0, 1158.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [3694.4, 3254.3, 3584.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [4961.9, 4190.0, 3395.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4691.8, 3205.8, 2808.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [15850.9, 14071.7, 12183.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.7, 0.7, 1.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [766.9, 579.7, 486.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1294.3, 1111.9, 1027.4]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [30156.0, 29602.0, 34049.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [26498.2, 25075.2, 29166.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [113983.9, 107944.6, 141142.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.0, 1.8, 1.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [19961.2, 17398.3, 25421.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [12564.4, 13720.0, 13550.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [12993.8, 10954.3, 10755.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [11531.8, 8227.8, 8802.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [55953.0, 42679.6, 42929.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 1.2, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [8515.9, 6320.8, 6266.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [4406.1, 3670.3, 3698.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [5559.5, 4755.3, 5611.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4587.1, 4209.3, 5133.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [23151.0, 21534.7, 25536.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.3, 1.1, 0.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [3863.7, 3730.1, 4877.6]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1452.2, 1423.7, 1499.5]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 3
    line [7603.8, 8214.2, 8541.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [4239.5, 5652.2, 5401.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [12201.6, 12637.6, 12208.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [22665.0, 23928.6, 24130.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.8, 1.2, 1.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [134.9, 156.6, 147.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1523.0, 1981.0, 1839.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [4013.2, 3010.9, 3625.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [9183.5, 6611.0, 7545.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [17436.2, 14392.6, 16070.8]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.1, 0.8, 0.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [256.6, 182.3, 191.4]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1398.8, 959.0, 1053.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [1351.8, 1028.8, 718.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [2494.4, 1653.1, 1265.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [4643.4, 4488.3, 3579.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.6, 0.5, 0.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [186.2, 158.3, 120.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [402.3, 341.1, 268.6]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 3
    line [793.1, 714.6, 725.1]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 3
    line [2001.0, 2575.8, 1591.6]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 3
    line [2226.6, 2332.0, 2272.6]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 3
    line [2624.0, 1826.4, 2409.4]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 3
    line [45807.2, 32439.3, 33564.2]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 3
    line [2283.3, 2903.9, 1539.8]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 3
    line [2207.1, 1527.5, 1515.4]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 3
    line [2890.9, 2192.6, 1559.1]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 3
    line [17493.8, 14826.1, 15277.9]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 3
    line [10202.5, 6970.8, 8762.4]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 3
    line [251.6, 208.9, 250.4]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 3
    line [11157.0, 6752.9, 6498.6]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 3
    line [1309.1, 1036.5, 1241.6]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 3
    line [1184.8, 1151.2, 1364.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [23462.1, 27107.7, 27832.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [8646.0, 11268.1, 11998.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [173314.8, 189758.3, 217468.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.4, 2.4, 1.6]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [70400.8, 72616.1, 88573.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1019.3, 1061.0, 1076.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [27885.9, 24935.9, 27500.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [5491.5, 4515.3, 5313.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [203204.0, 165009.0, 196486.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.8, 1.3, 1.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [94418.2, 69019.5, 90228.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1245.3, 1021.0, 1158.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [17594.9, 19195.3, 21149.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [3358.0, 3454.0, 3719.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [121139.4, 123927.9, 148763.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 1.9, 1.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [51610.0, 54093.7, 67222.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [817.1, 816.7, 889.4]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 3
    line [7420.4, 6352.0, 8443.6]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [120648.0, 106676.5, 93746.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4.5, 4.7, 3.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [471065.8, 325182.0, 335080.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.4, 2.2, 2.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [173883.9, 198837.5, 197169.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2.4, 2.3, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [47742.0, 44568.5, 56047.4]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4.4, 4.2, 3.4]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [133047.6, 117560.2, 118695.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.9, 1.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [60508.7, 59375.2, 59684.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2.3, 2.1, 1.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [13079.7, 12967.9, 15622.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [3.9, 3.3, 3.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [41601.7, 34221.7, 41619.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.9, 1.4, 1.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [25697.9, 14219.8, 18890.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.4, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [102628.5, 85180.6, 81629.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [9488.7, 6726.8, 10757.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [200550.8, 180814.3, 164834.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.5, 1.3, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [44072.2, 36388.5, 40088.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2878.1, 2756.5, 2964.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [39252.1, 26988.1, 35414.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [3473.1, 2596.8, 3258.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [80467.3, 57165.5, 73986.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.6, 1.1, 0.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [20767.6, 13962.4, 19474.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [928.2, 680.1, 891.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [10647.5, 13235.2, 8908.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [1130.3, 1348.3, 898.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [27366.3, 36150.4, 25133.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.5, 1.1, 1.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [7448.8, 10234.8, 6487.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [291.6, 322.2, 231.8]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 3
    line [415.1, 350.4, 352.5]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 3
    line [3620.9, 4338.4, 4640.8]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 3
    line [1686.4, 1638.8, 2317.7]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 3
    line [1803.6, 1229.0, 934.3]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 3
    line [22.6, 30.2, 30.7]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 3
    line [221.9, 228.0, 259.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [724842.7, 632002.3, 584169.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [446844.8, 381898.4, 341546.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [1192075.0, 1035528.5, 933528.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.0, 2.4, 3.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [12791.7, 9114.9, 8878.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [645.1, 534.3, 573.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [74141.3, 87476.1, 84161.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [45256.4, 50046.8, 49322.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [131246.7, 150494.7, 148912.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.1, 1.7, 1.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [6298.8, 8037.8, 8243.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [212.0, 247.3, 265.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [28196.6, 22145.1, 24177.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [13119.1, 10001.6, 12045.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [62105.4, 44490.1, 53915.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.0, 1.1, 0.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [12840.1, 8042.8, 11595.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [286.6, 190.4, 223.4]
```
