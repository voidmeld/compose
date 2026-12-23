# Compose performance

Latest: `081d7b10d95d5f1006da1f62c1189d1c46b34f84` on 2026-12-23T024129Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 2.89 ms | 3.01 ms | +2.3% |
| animate-many/memory/mounted | 2074 KiB | 2074 KiB | -0.3% |
| animate-many/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| animate-many/plain | 1.07 ms | 1.11 ms | +4.1% |
| animated-navigation.extreme/compose/burst | 4.46 ms | 4.58 ms | -2.9% |
| animated-navigation.extreme/compose/cold | 7.40 ms | 9.46 ms | +33.8% |
| animated-navigation.extreme/compose/counts | 42.57 ms | 42.57 ms | +6.2% |
| animated-navigation.extreme/compose/settle | 0.7 µs | 0.8 µs | -22.1% |
| animated-navigation.extreme/compose/steady | 13.76 ms | 14.07 ms | -0.1% |
| animated-navigation.extreme/compose/teardown | 1.79 ms | 2.12 ms | +7.5% |
| animated-navigation.extreme/memory/mounted | 6509 KiB | 6509 KiB | -0.1% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.extreme/plain/burst | 748.7 µs | 780.1 µs | -1.0% |
| animated-navigation.extreme/plain/cold | 3.26 ms | 5.25 ms | +7.9% |
| animated-navigation.extreme/plain/settle | 0.4 µs | 0.5 µs | -29.3% |
| animated-navigation.extreme/plain/steady | 10.09 ms | 10.32 ms | +0.2% |
| animated-navigation.extreme/plain/teardown | 2.87 ms | 3.05 ms | +7.3% |
| animated-navigation.large/compose/burst | 3.20 ms | 3.35 ms | +80.7% |
| animated-navigation.large/compose/cold | 5.97 ms | 7.94 ms | +36.6% |
| animated-navigation.large/compose/counts | 53.89 ms | 53.89 ms | +75.3% |
| animated-navigation.large/compose/settle | 0.8 µs | 1.1 µs | +7.0% |
| animated-navigation.large/compose/steady | 20.84 ms | 21.45 ms | +93.5% |
| animated-navigation.large/compose/teardown | 1.24 ms | 1.75 ms | +47.7% |
| animated-navigation.large/memory/mounted | 3253 KiB | 3253 KiB | -0.0% |
| animated-navigation.large/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.large/plain/burst | 720.8 µs | 815.4 µs | +84.0% |
| animated-navigation.large/plain/cold | 2.81 ms | 5.47 ms | +104.4% |
| animated-navigation.large/plain/settle | 0.8 µs | 1.3 µs | +72.5% |
| animated-navigation.large/plain/steady | 9.20 ms | 9.73 ms | +77.2% |
| animated-navigation.large/plain/teardown | 1.33 ms | 1.68 ms | +61.5% |
| animated-navigation.medium/compose/burst | 599.4 µs | 637.7 µs | +0.4% |
| animated-navigation.medium/compose/cold | 1.28 ms | 1.85 ms | +30.2% |
| animated-navigation.medium/compose/counts | 11.81 ms | 11.81 ms | +1.1% |
| animated-navigation.medium/compose/settle | 0.4 µs | 0.5 µs | -15.7% |
| animated-navigation.medium/compose/steady | 4.43 ms | 4.66 ms | -2.6% |
| animated-navigation.medium/compose/teardown | 217.4 µs | 322.3 µs | -1.3% |
| animated-navigation.medium/memory/mounted | 1067 KiB | 1067 KiB | -0.1% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.medium/plain/burst | 152.9 µs | 175.0 µs | +3.2% |
| animated-navigation.medium/plain/cold | 417.5 µs | 1.38 ms | -29.6% |
| animated-navigation.medium/plain/settle | 0.3 µs | 0.7 µs | -26.3% |
| animated-navigation.medium/plain/steady | 1.81 ms | 1.90 ms | -2.3% |
| animated-navigation.medium/plain/teardown | 170.5 µs | 236.2 µs | +5.3% |
| branch-swap/compose | 2.58 ms | 4.80 ms | +1.3% |
| branch-swap/memory/mounted | 23 KiB | 23 KiB | +4.5% |
| branch-swap/memory/teardown | 1 KiB | 1 KiB | — |
| branch-swap/plain | 2.52 ms | 2.91 ms | +14.6% |
| cold-mount-100/compose | 541.3 µs | 679.3 µs | -2.1% |
| cold-mount-100/memory/mounted | 2455 KiB | 2455 KiB | +0.0% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-100/plain | 423.2 µs | 787.2 µs | -22.2% |
| cold-mount-1000/compose | 5.38 ms | 8.62 ms | -31.0% |
| cold-mount-1000/memory/mounted | 24043 KiB | 24043 KiB | -0.0% |
| cold-mount-1000/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| cold-mount-1000/plain | 4.39 ms | 7.99 ms | +21.7% |
| cold-mount-10000/compose | 84.93 ms | 117.99 ms | -21.2% |
| cold-mount-10000/memory/mounted | 245521 KiB | 245521 KiB | -0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-10000/plain | 64.86 ms | 87.55 ms | +19.0% |
| data-grid.extreme/compose/burst | 544.07 ms | 564.96 ms | -15.8% |
| data-grid.extreme/compose/cold | 319.85 ms | 335.62 ms | -12.6% |
| data-grid.extreme/compose/counts | 880.49 ms | 880.49 ms | -16.0% |
| data-grid.extreme/compose/settle | 1.3 µs | 1.5 µs | -59.1% |
| data-grid.extreme/compose/steady | 8.75 ms | 16.87 ms | -10.6% |
| data-grid.extreme/compose/teardown | 1.15 ms | 1.31 ms | -7.2% |
| data-grid.extreme/memory/mounted | 30383 KiB | 30383 KiB | +0.0% |
| data-grid.extreme/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| data-grid.extreme/plain/burst | 494.20 ms | 500.39 ms | -14.9% |
| data-grid.extreme/plain/cold | 305.06 ms | 320.05 ms | -13.0% |
| data-grid.extreme/plain/settle | 1.3 µs | 2.2 µs | -57.3% |
| data-grid.extreme/plain/steady | 12.60 ms | 18.90 ms | +6.7% |
| data-grid.extreme/plain/teardown | 474.6 µs | 639.0 µs | -30.0% |
| data-grid.large/compose/burst | 141.20 ms | 151.19 ms | +54.9% |
| data-grid.large/compose/cold | 78.69 ms | 81.71 ms | +55.4% |
| data-grid.large/compose/counts | 245.68 ms | 245.68 ms | +54.5% |
| data-grid.large/compose/settle | 1.9 µs | 2.4 µs | +9.7% |
| data-grid.large/compose/steady | 16.11 ms | 21.78 ms | +63.7% |
| data-grid.large/compose/teardown | 648.6 µs | 731.3 µs | +34.1% |
| data-grid.large/memory/mounted | 7046 KiB | 7046 KiB | +0.0% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.large/plain/burst | 120.37 ms | 129.70 ms | +56.1% |
| data-grid.large/plain/cold | 73.01 ms | 77.73 ms | +55.5% |
| data-grid.large/plain/settle | 1.9 µs | 2.5 µs | +18.9% |
| data-grid.large/plain/steady | 11.54 ms | 14.97 ms | +68.9% |
| data-grid.large/plain/teardown | 205.1 µs | 273.6 µs | +35.6% |
| data-grid.medium/compose/burst | 43.20 ms | 48.11 ms | +3.5% |
| data-grid.medium/compose/cold | 23.21 ms | 25.90 ms | +4.2% |
| data-grid.medium/compose/counts | 86.38 ms | 86.38 ms | +3.6% |
| data-grid.medium/compose/settle | 1.7 µs | 2.0 µs | +36.7% |
| data-grid.medium/compose/steady | 9.08 ms | 13.15 ms | +5.5% |
| data-grid.medium/compose/teardown | 261.6 µs | 482.5 µs | +8.5% |
| data-grid.medium/memory/mounted | 3676 KiB | 3676 KiB | +0.2% |
| data-grid.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| data-grid.medium/plain/burst | 35.74 ms | 37.09 ms | -0.7% |
| data-grid.medium/plain/cold | 21.14 ms | 24.35 ms | +0.4% |
| data-grid.medium/plain/settle | 1.2 µs | 2.1 µs | -8.3% |
| data-grid.medium/plain/steady | 4.75 ms | 6.41 ms | +3.7% |
| data-grid.medium/plain/teardown | 81.0 µs | 222.6 µs | -7.5% |
| dense-dashboard.extreme/compose/burst | 10.02 ms | 10.64 ms | -11.9% |
| dense-dashboard.extreme/compose/cold | 337.7 µs | 665.1 µs | -16.1% |
| dense-dashboard.extreme/compose/counts | 16.61 ms | 16.61 ms | +4.2% |
| dense-dashboard.extreme/compose/settle | 0.8 µs | 0.9 µs | -26.9% |
| dense-dashboard.extreme/compose/steady | 626.9 µs | 663.1 µs | +2.5% |
| dense-dashboard.extreme/compose/teardown | 382.9 µs | 436.1 µs | -0.0% |
| dense-dashboard.extreme/memory/mounted | 1307 KiB | 1307 KiB | -0.6% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.extreme/plain/burst | 4.40 ms | 7.24 ms | +9.6% |
| dense-dashboard.extreme/plain/cold | 139.0 µs | 374.3 µs | -17.7% |
| dense-dashboard.extreme/plain/settle | 0.9 µs | 1.0 µs | -22.5% |
| dense-dashboard.extreme/plain/steady | 94.6 µs | 122.4 µs | +3.8% |
| dense-dashboard.extreme/plain/teardown | 165.0 µs | 219.2 µs | -13.5% |
| dense-dashboard.large/compose/burst | 8.93 ms | 12.39 ms | +100.2% |
| dense-dashboard.large/compose/cold | 361.3 µs | 1.15 ms | +58.4% |
| dense-dashboard.large/compose/counts | 14.39 ms | 14.39 ms | +61.4% |
| dense-dashboard.large/compose/settle | 0.9 µs | 1.2 µs | -9.0% |
| dense-dashboard.large/compose/steady | 1.00 ms | 1.09 ms | +59.4% |
| dense-dashboard.large/compose/teardown | 323.0 µs | 523.2 µs | +75.0% |
| dense-dashboard.large/memory/mounted | 692 KiB | 692 KiB | +0.1% |
| dense-dashboard.large/memory/teardown | 1 KiB | 1 KiB | — |
| dense-dashboard.large/plain/burst | 3.89 ms | 5.32 ms | +134.0% |
| dense-dashboard.large/plain/cold | 136.3 µs | 306.2 µs | +62.4% |
| dense-dashboard.large/plain/settle | 0.6 µs | 0.7 µs | -44.2% |
| dense-dashboard.large/plain/steady | 138.7 µs | 144.9 µs | +46.0% |
| dense-dashboard.large/plain/teardown | 112.9 µs | 235.2 µs | +52.7% |
| dense-dashboard.medium/compose/burst | 2.10 ms | 2.98 ms | +13.9% |
| dense-dashboard.medium/compose/cold | 169.0 µs | 486.8 µs | +0.7% |
| dense-dashboard.medium/compose/counts | 4.62 ms | 4.62 ms | +26.4% |
| dense-dashboard.medium/compose/settle | 0.7 µs | 0.8 µs | -27.7% |
| dense-dashboard.medium/compose/steady | 626.6 µs | 641.2 µs | -1.9% |
| dense-dashboard.medium/compose/teardown | 94.8 µs | 107.9 µs | +5.6% |
| dense-dashboard.medium/memory/mounted | 337 KiB | 337 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 700.1 µs | 1.64 ms | -16.4% |
| dense-dashboard.medium/plain/cold | 60.3 µs | 164.6 µs | -48.7% |
| dense-dashboard.medium/plain/settle | 0.7 µs | 0.9 µs | -19.6% |
| dense-dashboard.medium/plain/steady | 91.4 µs | 107.6 µs | +0.3% |
| dense-dashboard.medium/plain/teardown | 36.6 µs | 64.5 µs | -3.9% |
| entities-identity-churn-10.extreme/compose/burst | 47.14 ms | 53.50 ms | +4.3% |
| entities-identity-churn-10.extreme/compose/cold | 40.34 ms | 50.24 ms | +27.4% |
| entities-identity-churn-10.extreme/compose/counts | 204.53 ms | 204.53 ms | +21.6% |
| entities-identity-churn-10.extreme/compose/settle | 1.6 µs | 1.9 µs | -11.1% |
| entities-identity-churn-10.extreme/compose/steady | 49.70 ms | 61.37 ms | +1.4% |
| entities-identity-churn-10.extreme/compose/teardown | 1.33 ms | 1.52 ms | -4.8% |
| entities-identity-churn-10.extreme/memory/mounted | 4486 KiB | 4486 KiB | -0.2% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 16.07 ms | 24.57 ms | -5.8% |
| entities-identity-churn-10.extreme/plain/cold | 10.38 ms | 20.50 ms | +57.2% |
| entities-identity-churn-10.extreme/plain/settle | 1.5 µs | 1.8 µs | +22.3% |
| entities-identity-churn-10.extreme/plain/steady | 30.45 ms | 36.78 ms | +3.3% |
| entities-identity-churn-10.extreme/plain/teardown | 388.3 µs | 491.1 µs | +6.3% |
| entities-identity-churn-10.large/compose/burst | 10.55 ms | 16.36 ms | +9.8% |
| entities-identity-churn-10.large/compose/cold | 7.97 ms | 13.59 ms | +1.0% |
| entities-identity-churn-10.large/compose/counts | 44.90 ms | 44.90 ms | +9.9% |
| entities-identity-churn-10.large/compose/settle | 1.2 µs | 1.4 µs | +10.5% |
| entities-identity-churn-10.large/compose/steady | 12.99 ms | 14.46 ms | +11.8% |
| entities-identity-churn-10.large/compose/teardown | 322.5 µs | 520.0 µs | +8.5% |
| entities-identity-churn-10.large/memory/mounted | 1809 KiB | 1809 KiB | -0.9% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.large/plain/burst | 3.76 ms | 5.52 ms | +3.6% |
| entities-identity-churn-10.large/plain/cold | 2.69 ms | 4.18 ms | +67.2% |
| entities-identity-churn-10.large/plain/settle | 0.9 µs | 1.0 µs | -18.2% |
| entities-identity-churn-10.large/plain/steady | 7.27 ms | 11.94 ms | +1.1% |
| entities-identity-churn-10.large/plain/teardown | 86.1 µs | 137.4 µs | -8.8% |
| entities-identity-churn-10.medium/compose/burst | 4.79 ms | 6.81 ms | -11.7% |
| entities-identity-churn-10.medium/compose/cold | 3.19 ms | 6.18 ms | -36.2% |
| entities-identity-churn-10.medium/compose/counts | 27.23 ms | 27.23 ms | -11.2% |
| entities-identity-churn-10.medium/compose/settle | 0.8 µs | 0.9 µs | -25.4% |
| entities-identity-churn-10.medium/compose/steady | 4.95 ms | 6.89 ms | -11.8% |
| entities-identity-churn-10.medium/compose/teardown | 150.9 µs | 202.2 µs | -20.1% |
| entities-identity-churn-10.medium/memory/mounted | 967 KiB | 967 KiB | -1.6% |
| entities-identity-churn-10.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.medium/plain/burst | 1.69 ms | 2.49 ms | +4.9% |
| entities-identity-churn-10.medium/plain/cold | 914.3 µs | 1.94 ms | -1.6% |
| entities-identity-churn-10.medium/plain/settle | 0.8 µs | 1.0 µs | -20.3% |
| entities-identity-churn-10.medium/plain/steady | 3.26 ms | 4.09 ms | -5.9% |
| entities-identity-churn-10.medium/plain/teardown | 41.4 µs | 79.0 µs | -12.7% |
| entities-identity-churn-50.extreme/compose/burst | 34.19 ms | 50.42 ms | +11.3% |
| entities-identity-churn-50.extreme/compose/cold | 20.29 ms | 39.22 ms | +9.0% |
| entities-identity-churn-50.extreme/compose/counts | 263.46 ms | 263.46 ms | +12.7% |
| entities-identity-churn-50.extreme/compose/settle | 2.0 µs | 2.4 µs | +41.8% |
| entities-identity-churn-50.extreme/compose/steady | 135.74 ms | 147.69 ms | +12.8% |
| entities-identity-churn-50.extreme/compose/teardown | 1.01 ms | 2.14 ms | +7.3% |
| entities-identity-churn-50.extreme/memory/mounted | 4489 KiB | 4489 KiB | +0.0% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 15.15 ms | 30.40 ms | +14.6% |
| entities-identity-churn-50.extreme/plain/cold | 5.01 ms | 11.48 ms | -19.8% |
| entities-identity-churn-50.extreme/plain/settle | 2.0 µs | 2.5 µs | +50.5% |
| entities-identity-churn-50.extreme/plain/steady | 60.23 ms | 77.05 ms | +9.6% |
| entities-identity-churn-50.extreme/plain/teardown | 356.8 µs | 796.9 µs | +20.9% |
| entities-identity-churn-50.large/compose/burst | 18.65 ms | 26.28 ms | +19.3% |
| entities-identity-churn-50.large/compose/cold | 11.04 ms | 24.62 ms | +5.9% |
| entities-identity-churn-50.large/compose/counts | 118.13 ms | 118.13 ms | +7.0% |
| entities-identity-churn-50.large/compose/settle | 1.3 µs | 1.9 µs | +0.1% |
| entities-identity-churn-50.large/compose/steady | 53.59 ms | 69.66 ms | +10.9% |
| entities-identity-churn-50.large/compose/teardown | 479.2 µs | 541.7 µs | +0.8% |
| entities-identity-churn-50.large/memory/mounted | 1915 KiB | 1915 KiB | -0.4% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.large/plain/burst | 5.61 ms | 7.41 ms | +17.4% |
| entities-identity-churn-50.large/plain/cold | 4.12 ms | 6.47 ms | +52.0% |
| entities-identity-churn-50.large/plain/settle | 1.0 µs | 1.4 µs | +5.1% |
| entities-identity-churn-50.large/plain/steady | 21.46 ms | 25.07 ms | +5.0% |
| entities-identity-churn-50.large/plain/teardown | 126.2 µs | 169.6 µs | +3.1% |
| entities-identity-churn-50.medium/compose/burst | 9.98 ms | 17.29 ms | +72.8% |
| entities-identity-churn-50.medium/compose/cold | 7.01 ms | 8.54 ms | +120.5% |
| entities-identity-churn-50.medium/compose/counts | 71.25 ms | 71.25 ms | +66.9% |
| entities-identity-churn-50.medium/compose/settle | 1.4 µs | 1.8 µs | +35.9% |
| entities-identity-churn-50.medium/compose/steady | 24.76 ms | 37.11 ms | +52.9% |
| entities-identity-churn-50.medium/compose/teardown | 323.1 µs | 332.2 µs | +67.9% |
| entities-identity-churn-50.medium/memory/mounted | 1085 KiB | 1085 KiB | +0.7% |
| entities-identity-churn-50.medium/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-identity-churn-50.medium/plain/burst | 3.00 ms | 7.41 ms | +35.0% |
| entities-identity-churn-50.medium/plain/cold | 1.44 ms | 4.68 ms | +73.1% |
| entities-identity-churn-50.medium/plain/settle | 0.9 µs | 1.2 µs | -19.1% |
| entities-identity-churn-50.medium/plain/steady | 11.54 ms | 18.82 ms | +70.1% |
| entities-identity-churn-50.medium/plain/teardown | 86.2 µs | 99.7 µs | +66.9% |
| entities-identity-churn.extreme/compose/burst | 55.88 ms | 72.41 ms | +35.0% |
| entities-identity-churn.extreme/compose/cold | 38.07 ms | 54.92 ms | +58.8% |
| entities-identity-churn.extreme/compose/counts | 254.53 ms | 254.53 ms | +40.5% |
| entities-identity-churn.extreme/compose/settle | 1.7 µs | 2.2 µs | -9.6% |
| entities-identity-churn.extreme/compose/steady | 90.64 ms | 115.23 ms | +22.9% |
| entities-identity-churn.extreme/compose/teardown | 1.48 ms | 2.14 ms | +32.9% |
| entities-identity-churn.extreme/memory/mounted | 4824 KiB | 4824 KiB | -0.2% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.extreme/plain/burst | 17.58 ms | 27.47 ms | +25.1% |
| entities-identity-churn.extreme/plain/cold | 10.47 ms | 17.80 ms | +29.6% |
| entities-identity-churn.extreme/plain/settle | 1.8 µs | 1.9 µs | +26.0% |
| entities-identity-churn.extreme/plain/steady | 43.85 ms | 57.81 ms | +15.2% |
| entities-identity-churn.extreme/plain/teardown | 456.4 µs | 2.38 ms | -4.3% |
| entities-identity-churn.large/compose/burst | 10.63 ms | 17.01 ms | -16.4% |
| entities-identity-churn.large/compose/cold | 7.15 ms | 10.25 ms | -9.5% |
| entities-identity-churn.large/compose/counts | 69.68 ms | 69.68 ms | +2.2% |
| entities-identity-churn.large/compose/settle | 1.1 µs | 1.3 µs | -29.6% |
| entities-identity-churn.large/compose/steady | 21.32 ms | 27.59 ms | -11.9% |
| entities-identity-churn.large/compose/teardown | 313.6 µs | 567.4 µs | -11.5% |
| entities-identity-churn.large/memory/mounted | 1799 KiB | 1799 KiB | -0.1% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.large/plain/burst | 3.86 ms | 4.87 ms | -14.0% |
| entities-identity-churn.large/plain/cold | 1.76 ms | 4.72 ms | -38.9% |
| entities-identity-churn.large/plain/settle | 0.9 µs | 1.2 µs | -32.8% |
| entities-identity-churn.large/plain/steady | 9.99 ms | 14.10 ms | -8.5% |
| entities-identity-churn.large/plain/teardown | 84.6 µs | 147.7 µs | -10.7% |
| entities-identity-churn.medium/compose/burst | 6.58 ms | 9.74 ms | +24.4% |
| entities-identity-churn.medium/compose/cold | 3.59 ms | 4.94 ms | +12.0% |
| entities-identity-churn.medium/compose/counts | 32.02 ms | 32.02 ms | +8.2% |
| entities-identity-churn.medium/compose/settle | 1.0 µs | 1.1 µs | -2.6% |
| entities-identity-churn.medium/compose/steady | 9.36 ms | 12.92 ms | +2.7% |
| entities-identity-churn.medium/compose/teardown | 173.5 µs | 206.9 µs | -0.3% |
| entities-identity-churn.medium/memory/mounted | 1033 KiB | 1033 KiB | +0.7% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.medium/plain/burst | 1.85 ms | 3.50 ms | +10.4% |
| entities-identity-churn.medium/plain/cold | 1.28 ms | 2.73 ms | +15.2% |
| entities-identity-churn.medium/plain/settle | 0.8 µs | 1.0 µs | -18.4% |
| entities-identity-churn.medium/plain/steady | 5.81 ms | 8.09 ms | +12.2% |
| entities-identity-churn.medium/plain/teardown | 53.6 µs | 76.9 µs | +17.0% |
| entities-integrated.extreme/compose/burst | 19.17 ms | 22.66 ms | +23.9% |
| entities-integrated.extreme/compose/cold | 105.56 ms | 128.68 ms | -8.3% |
| entities-integrated.extreme/compose/counts | 319.11 ms | 319.11 ms | -9.7% |
| entities-integrated.extreme/compose/settle | 2.1 µs | 2.7 µs | +24.3% |
| entities-integrated.extreme/compose/steady | 94.82 ms | 133.81 ms | +13.6% |
| entities-integrated.extreme/compose/teardown | 62.71 ms | 74.74 ms | +23.0% |
| entities-integrated.extreme/memory/mounted | 45306 KiB | 45306 KiB | -0.1% |
| entities-integrated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.extreme/plain/burst | 6.74 ms | 8.13 ms | +12.9% |
| entities-integrated.extreme/plain/cold | 28.65 ms | 53.49 ms | -8.7% |
| entities-integrated.extreme/plain/settle | 2.0 µs | 2.5 µs | +55.9% |
| entities-integrated.extreme/plain/steady | 27.62 ms | 39.72 ms | +17.6% |
| entities-integrated.extreme/plain/teardown | 24.12 ms | 27.33 ms | +4.2% |
| entities-integrated.large/compose/burst | 9.25 ms | 14.94 ms | +17.2% |
| entities-integrated.large/compose/cold | 42.72 ms | 58.74 ms | +41.4% |
| entities-integrated.large/compose/counts | 163.78 ms | 163.78 ms | +33.4% |
| entities-integrated.large/compose/settle | 1.5 µs | 1.7 µs | +15.4% |
| entities-integrated.large/compose/steady | 55.05 ms | 67.39 ms | +58.7% |
| entities-integrated.large/compose/teardown | 16.83 ms | 22.11 ms | +49.1% |
| entities-integrated.large/memory/mounted | 18706 KiB | 18706 KiB | -0.1% |
| entities-integrated.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.large/plain/burst | 3.14 ms | 5.06 ms | +49.3% |
| entities-integrated.large/plain/cold | 12.48 ms | 21.68 ms | +68.2% |
| entities-integrated.large/plain/settle | 0.9 µs | 2.1 µs | -28.0% |
| entities-integrated.large/plain/steady | 13.41 ms | 17.71 ms | +29.3% |
| entities-integrated.large/plain/teardown | 5.85 ms | 7.54 ms | +30.1% |
| entities-integrated.medium/compose/burst | 4.94 ms | 6.42 ms | -21.8% |
| entities-integrated.medium/compose/cold | 14.94 ms | 19.43 ms | +9.0% |
| entities-integrated.medium/compose/counts | 57.67 ms | 57.67 ms | -13.5% |
| entities-integrated.medium/compose/settle | 0.8 µs | 0.9 µs | -58.5% |
| entities-integrated.medium/compose/steady | 23.69 ms | 26.80 ms | -15.3% |
| entities-integrated.medium/compose/teardown | 5.18 ms | 6.06 ms | -22.4% |
| entities-integrated.medium/memory/mounted | 10119 KiB | 10119 KiB | +0.0% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.medium/plain/burst | 1.51 ms | 1.96 ms | -2.1% |
| entities-integrated.medium/plain/cold | 3.17 ms | 7.38 ms | -44.5% |
| entities-integrated.medium/plain/settle | 0.8 µs | 0.9 µs | -40.6% |
| entities-integrated.medium/plain/steady | 6.86 ms | 8.65 ms | -13.1% |
| entities-integrated.medium/plain/teardown | 1.71 ms | 2.12 ms | -22.1% |
| entities-relevance-saturated.extreme/compose/burst | 66.73 ms | 85.46 ms | +16.0% |
| entities-relevance-saturated.extreme/compose/cold | 23.56 ms | 39.77 ms | +22.8% |
| entities-relevance-saturated.extreme/compose/counts | 187.72 ms | 187.72 ms | +12.9% |
| entities-relevance-saturated.extreme/compose/settle | 2.3 µs | 2.7 µs | +7.8% |
| entities-relevance-saturated.extreme/compose/steady | 46.89 ms | 61.91 ms | +20.7% |
| entities-relevance-saturated.extreme/compose/teardown | 12.57 ms | 13.57 ms | +18.1% |
| entities-relevance-saturated.extreme/memory/mounted | 13621 KiB | 13621 KiB | -0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.extreme/plain/burst | 14.54 ms | 18.69 ms | +1.4% |
| entities-relevance-saturated.extreme/plain/cold | 7.95 ms | 14.84 ms | +41.6% |
| entities-relevance-saturated.extreme/plain/settle | 2.0 µs | 2.3 µs | -2.1% |
| entities-relevance-saturated.extreme/plain/steady | 84.85 ms | 103.55 ms | +6.7% |
| entities-relevance-saturated.extreme/plain/teardown | 1.92 ms | 3.17 ms | +3.1% |
| entities-relevance-saturated.large/compose/burst | 22.35 ms | 30.34 ms | +10.8% |
| entities-relevance-saturated.large/compose/cold | 8.74 ms | 12.42 ms | +22.9% |
| entities-relevance-saturated.large/compose/counts | 57.04 ms | 57.04 ms | -23.1% |
| entities-relevance-saturated.large/compose/settle | 1.3 µs | 1.6 µs | -12.5% |
| entities-relevance-saturated.large/compose/steady | 12.29 ms | 22.55 ms | -2.4% |
| entities-relevance-saturated.large/compose/teardown | 2.48 ms | 3.14 ms | +5.2% |
| entities-relevance-saturated.large/memory/mounted | 5419 KiB | 5419 KiB | -0.1% |
| entities-relevance-saturated.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-saturated.large/plain/burst | 4.73 ms | 7.55 ms | +21.3% |
| entities-relevance-saturated.large/plain/cold | 2.10 ms | 8.16 ms | -29.9% |
| entities-relevance-saturated.large/plain/settle | 1.2 µs | 1.8 µs | -15.9% |
| entities-relevance-saturated.large/plain/steady | 23.44 ms | 33.19 ms | +4.8% |
| entities-relevance-saturated.large/plain/teardown | 875.6 µs | 1.25 ms | +27.5% |
| entities-relevance-saturated.medium/compose/burst | 13.78 ms | 18.33 ms | +1.4% |
| entities-relevance-saturated.medium/compose/cold | 6.74 ms | 12.53 ms | +21.1% |
| entities-relevance-saturated.medium/compose/counts | 36.91 ms | 36.91 ms | -2.6% |
| entities-relevance-saturated.medium/compose/settle | 0.8 µs | 1.1 µs | -17.3% |
| entities-relevance-saturated.medium/compose/steady | 8.04 ms | 12.80 ms | +5.4% |
| entities-relevance-saturated.medium/compose/teardown | 1.14 ms | 1.39 ms | +3.1% |
| entities-relevance-saturated.medium/memory/mounted | 2708 KiB | 2708 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-relevance-saturated.medium/plain/burst | 3.00 ms | 5.22 ms | +12.9% |
| entities-relevance-saturated.medium/plain/cold | 2.43 ms | 2.84 ms | +43.6% |
| entities-relevance-saturated.medium/plain/settle | 0.7 µs | 1.2 µs | -2.8% |
| entities-relevance-saturated.medium/plain/steady | 17.16 ms | 21.52 ms | -2.1% |
| entities-relevance-saturated.medium/plain/teardown | 433.6 µs | 614.8 µs | +23.4% |
| entities-relevance-sweep.extreme/compose/burst | 133.90 ms | 159.07 ms | +0.2% |
| entities-relevance-sweep.extreme/compose/cold | 29.10 ms | 60.37 ms | -9.5% |
| entities-relevance-sweep.extreme/compose/counts | 372.38 ms | 372.38 ms | +0.7% |
| entities-relevance-sweep.extreme/compose/settle | 1.8 µs | 2.1 µs | +0.0% |
| entities-relevance-sweep.extreme/compose/steady | 122.36 ms | 161.69 ms | -0.3% |
| entities-relevance-sweep.extreme/compose/teardown | 12.94 ms | 15.01 ms | -1.8% |
| entities-relevance-sweep.extreme/memory/mounted | 13777 KiB | 13777 KiB | +0.0% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.extreme/plain/burst | 33.13 ms | 42.69 ms | -7.5% |
| entities-relevance-sweep.extreme/plain/cold | 10.66 ms | 22.78 ms | +5.7% |
| entities-relevance-sweep.extreme/plain/settle | 1.6 µs | 2.1 µs | -15.7% |
| entities-relevance-sweep.extreme/plain/steady | 26.76 ms | 39.61 ms | -0.2% |
| entities-relevance-sweep.extreme/plain/teardown | 3.36 ms | 4.75 ms | +1.4% |
| entities-relevance-sweep.large/compose/burst | 38.42 ms | 43.25 ms | +11.6% |
| entities-relevance-sweep.large/compose/cold | 7.76 ms | 15.56 ms | +4.3% |
| entities-relevance-sweep.large/compose/counts | 101.75 ms | 101.75 ms | +5.6% |
| entities-relevance-sweep.large/compose/settle | 1.8 µs | 2.2 µs | +16.3% |
| entities-relevance-sweep.large/compose/steady | 35.75 ms | 45.40 ms | +0.4% |
| entities-relevance-sweep.large/compose/teardown | 2.85 ms | 3.65 ms | +3.7% |
| entities-relevance-sweep.large/memory/mounted | 5531 KiB | 5531 KiB | +0.1% |
| entities-relevance-sweep.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-sweep.large/plain/burst | 7.61 ms | 10.85 ms | -10.0% |
| entities-relevance-sweep.large/plain/cold | 2.39 ms | 5.66 ms | -10.8% |
| entities-relevance-sweep.large/plain/settle | 1.1 µs | 1.6 µs | -16.1% |
| entities-relevance-sweep.large/plain/steady | 7.95 ms | 17.13 ms | +18.1% |
| entities-relevance-sweep.large/plain/teardown | 728.7 µs | 933.1 µs | +12.8% |
| entities-relevance-sweep.medium/compose/burst | 20.69 ms | 27.04 ms | +7.1% |
| entities-relevance-sweep.medium/compose/cold | 4.50 ms | 9.83 ms | -17.2% |
| entities-relevance-sweep.medium/compose/counts | 62.46 ms | 62.46 ms | -17.5% |
| entities-relevance-sweep.medium/compose/settle | 2.1 µs | 2.4 µs | +70.8% |
| entities-relevance-sweep.medium/compose/steady | 17.98 ms | 26.18 ms | -15.2% |
| entities-relevance-sweep.medium/compose/teardown | 1.24 ms | 1.62 ms | +3.0% |
| entities-relevance-sweep.medium/memory/mounted | 2780 KiB | 2780 KiB | +0.3% |
| entities-relevance-sweep.medium/memory/teardown | 8 KiB | 8 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 6.56 ms | 8.17 ms | +29.5% |
| entities-relevance-sweep.medium/plain/cold | 1.80 ms | 5.69 ms | +8.3% |
| entities-relevance-sweep.medium/plain/settle | 1.3 µs | 1.5 µs | +47.4% |
| entities-relevance-sweep.medium/plain/steady | 5.03 ms | 9.01 ms | +6.5% |
| entities-relevance-sweep.medium/plain/teardown | 546.5 µs | 742.2 µs | +45.5% |
| entity-labels-sparse.extreme/compose/burst | 34.31 ms | 42.59 ms | +55.8% |
| entity-labels-sparse.extreme/compose/cold | 26.34 ms | 36.70 ms | +54.2% |
| entity-labels-sparse.extreme/compose/counts | 113.80 ms | 113.80 ms | +46.3% |
| entity-labels-sparse.extreme/compose/settle | 1.8 µs | 2.4 µs | +22.7% |
| entity-labels-sparse.extreme/compose/steady | 3.43 ms | 3.89 ms | +57.0% |
| entity-labels-sparse.extreme/compose/teardown | 14.18 ms | 17.59 ms | +41.7% |
| entity-labels-sparse.extreme/memory/mounted | 12709 KiB | 12709 KiB | -0.1% |
| entity-labels-sparse.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.extreme/plain/burst | 11.07 ms | 12.47 ms | +69.7% |
| entity-labels-sparse.extreme/plain/cold | 10.52 ms | 19.36 ms | +89.7% |
| entity-labels-sparse.extreme/plain/settle | 1.0 µs | 1.7 µs | -21.3% |
| entity-labels-sparse.extreme/plain/steady | 984.0 µs | 1.22 ms | +31.5% |
| entity-labels-sparse.extreme/plain/teardown | 6.35 ms | 6.78 ms | +19.0% |
| entity-labels-sparse.large/compose/burst | 14.06 ms | 25.34 ms | +40.1% |
| entity-labels-sparse.large/compose/cold | 13.06 ms | 18.29 ms | +69.1% |
| entity-labels-sparse.large/compose/counts | 45.69 ms | 45.69 ms | +52.7% |
| entity-labels-sparse.large/compose/settle | 1.2 µs | 1.6 µs | -6.5% |
| entity-labels-sparse.large/compose/steady | 1.59 ms | 1.75 ms | +37.2% |
| entity-labels-sparse.large/compose/teardown | 4.81 ms | 6.11 ms | +34.1% |
| entity-labels-sparse.large/memory/mounted | 6603 KiB | 6603 KiB | +0.0% |
| entity-labels-sparse.large/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| entity-labels-sparse.large/plain/burst | 4.32 ms | 6.23 ms | +36.9% |
| entity-labels-sparse.large/plain/cold | 5.11 ms | 7.22 ms | +73.1% |
| entity-labels-sparse.large/plain/settle | 0.7 µs | 1.0 µs | -41.0% |
| entity-labels-sparse.large/plain/steady | 447.6 µs | 512.7 µs | +26.6% |
| entity-labels-sparse.large/plain/teardown | 1.80 ms | 2.10 ms | +6.9% |
| entity-labels-sparse.medium/compose/burst | 3.90 ms | 5.61 ms | +15.0% |
| entity-labels-sparse.medium/compose/cold | 2.84 ms | 5.67 ms | +1.1% |
| entity-labels-sparse.medium/compose/counts | 14.44 ms | 14.44 ms | +18.5% |
| entity-labels-sparse.medium/compose/settle | 0.8 µs | 1.1 µs | -19.8% |
| entity-labels-sparse.medium/compose/steady | 517.4 µs | 608.8 µs | +6.4% |
| entity-labels-sparse.medium/compose/teardown | 1.11 ms | 1.40 ms | +8.2% |
| entity-labels-sparse.medium/memory/mounted | 2921 KiB | 2921 KiB | +0.0% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.medium/plain/burst | 1.38 ms | 2.17 ms | +40.9% |
| entity-labels-sparse.medium/plain/cold | 883.4 µs | 1.73 ms | -7.6% |
| entity-labels-sparse.medium/plain/settle | 0.8 µs | 1.0 µs | -20.8% |
| entity-labels-sparse.medium/plain/steady | 148.9 µs | 200.9 µs | +0.7% |
| entity-labels-sparse.medium/plain/teardown | 419.0 µs | 584.2 µs | +5.1% |
| entity-labels.extreme/compose/burst | 32.48 ms | 35.81 ms | -4.6% |
| entity-labels.extreme/compose/cold | 23.36 ms | 33.06 ms | -19.9% |
| entity-labels.extreme/compose/counts | 97.62 ms | 97.62 ms | -30.8% |
| entity-labels.extreme/compose/settle | 2.1 µs | 2.8 µs | +36.8% |
| entity-labels.extreme/compose/steady | 15.88 ms | 23.59 ms | -37.5% |
| entity-labels.extreme/compose/teardown | 13.09 ms | 15.58 ms | -3.4% |
| entity-labels.extreme/memory/mounted | 13421 KiB | 13421 KiB | -0.0% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.extreme/plain/burst | 9.63 ms | 14.59 ms | +20.7% |
| entity-labels.extreme/plain/cold | 7.13 ms | 12.72 ms | -25.0% |
| entity-labels.extreme/plain/settle | 1.1 µs | 1.8 µs | +16.5% |
| entity-labels.extreme/plain/steady | 936.1 µs | 1.22 ms | +9.4% |
| entity-labels.extreme/plain/teardown | 6.21 ms | 6.89 ms | +3.9% |
| entity-labels.large/compose/burst | 17.13 ms | 24.11 ms | +59.2% |
| entity-labels.large/compose/cold | 14.29 ms | 20.69 ms | +62.3% |
| entity-labels.large/compose/counts | 79.48 ms | 79.48 ms | +85.1% |
| entity-labels.large/compose/settle | 1.8 µs | 2.5 µs | +36.0% |
| entity-labels.large/compose/steady | 13.25 ms | 18.89 ms | +111.4% |
| entity-labels.large/compose/teardown | 5.72 ms | 8.59 ms | +54.6% |
| entity-labels.large/memory/mounted | 6970 KiB | 6970 KiB | +0.0% |
| entity-labels.large/memory/teardown | 1 KiB | 1 KiB | — |
| entity-labels.large/plain/burst | 4.16 ms | 10.34 ms | +53.2% |
| entity-labels.large/plain/cold | 5.26 ms | 7.22 ms | +85.5% |
| entity-labels.large/plain/settle | 1.0 µs | 1.9 µs | -18.9% |
| entity-labels.large/plain/steady | 502.8 µs | 546.7 µs | +45.6% |
| entity-labels.large/plain/teardown | 1.92 ms | 2.37 ms | +16.3% |
| entity-labels.medium/compose/burst | 4.91 ms | 6.99 ms | -12.5% |
| entity-labels.medium/compose/cold | 3.83 ms | 6.72 ms | -25.4% |
| entity-labels.medium/compose/counts | 17.59 ms | 17.59 ms | -31.1% |
| entity-labels.medium/compose/settle | 0.9 µs | 1.2 µs | +18.6% |
| entity-labels.medium/compose/steady | 3.27 ms | 4.21 ms | -33.0% |
| entity-labels.medium/compose/teardown | 1.33 ms | 1.64 ms | -11.0% |
| entity-labels.medium/memory/mounted | 3097 KiB | 3097 KiB | +0.3% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.48 ms | 2.05 ms | -3.6% |
| entity-labels.medium/plain/cold | 1.88 ms | 4.50 ms | +29.4% |
| entity-labels.medium/plain/settle | 0.8 µs | 0.9 µs | +14.7% |
| entity-labels.medium/plain/steady | 169.4 µs | 220.1 µs | -24.2% |
| entity-labels.medium/plain/teardown | 487.7 µs | 561.9 µs | -13.2% |
| events/compose | 9.42 ms | 12.02 ms | +10.3% |
| events/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 7.83 ms | 10.40 ms | +11.0% |
| inspector.extreme/compose/burst | 5.57 ms | 6.47 ms | +3.1% |
| inspector.extreme/compose/cold | 13.62 ms | 22.20 ms | +11.6% |
| inspector.extreme/compose/counts | 26.53 ms | 26.53 ms | +9.9% |
| inspector.extreme/compose/settle | 1.1 µs | 1.3 µs | -9.9% |
| inspector.extreme/compose/steady | 150.4 µs | 181.0 µs | +2.0% |
| inspector.extreme/compose/teardown | 1.95 ms | 3.18 ms | +6.3% |
| inspector.extreme/memory/mounted | 18656 KiB | 18656 KiB | -0.1% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.extreme/plain/burst | 1.24 ms | 1.82 ms | +22.7% |
| inspector.extreme/plain/cold | 5.86 ms | 10.80 ms | +20.8% |
| inspector.extreme/plain/settle | 0.9 µs | 1.2 µs | +7.4% |
| inspector.extreme/plain/steady | 78.2 µs | 119.3 µs | +30.5% |
| inspector.extreme/plain/teardown | 4.86 ms | 5.78 ms | +8.0% |
| inspector.large/compose/burst | 3.68 ms | 4.25 ms | +1.6% |
| inspector.large/compose/cold | 7.16 ms | 11.49 ms | -5.1% |
| inspector.large/compose/counts | 19.55 ms | 19.55 ms | +21.7% |
| inspector.large/compose/settle | 0.6 µs | 0.7 µs | -17.2% |
| inspector.large/compose/steady | 193.5 µs | 214.3 µs | +1.1% |
| inspector.large/compose/teardown | 1.08 ms | 1.58 ms | +2.5% |
| inspector.large/memory/mounted | 6661 KiB | 6661 KiB | -0.1% |
| inspector.large/memory/teardown | 1 KiB | 1 KiB | — |
| inspector.large/plain/burst | 793.0 µs | 901.1 µs | -1.4% |
| inspector.large/plain/cold | 2.97 ms | 4.58 ms | -2.7% |
| inspector.large/plain/settle | 0.5 µs | 0.6 µs | -20.0% |
| inspector.large/plain/steady | 64.9 µs | 81.6 µs | +1.2% |
| inspector.large/plain/teardown | 1.56 ms | 1.76 ms | +0.5% |
| inspector.medium/compose/burst | 745.1 µs | 842.0 µs | +3.7% |
| inspector.medium/compose/cold | 1.25 ms | 2.57 ms | -1.0% |
| inspector.medium/compose/counts | 3.66 ms | 3.66 ms | +2.2% |
| inspector.medium/compose/settle | 0.5 µs | 0.8 µs | -15.9% |
| inspector.medium/compose/steady | 121.0 µs | 155.1 µs | +0.3% |
| inspector.medium/compose/teardown | 274.4 µs | 496.2 µs | +2.2% |
| inspector.medium/memory/mounted | 1924 KiB | 1924 KiB | +0.4% |
| inspector.medium/memory/teardown | 1 KiB | 1 KiB | — |
| inspector.medium/plain/burst | 164.4 µs | 223.5 µs | +3.0% |
| inspector.medium/plain/cold | 636.0 µs | 2.00 ms | -9.0% |
| inspector.medium/plain/settle | 0.4 µs | 0.6 µs | -11.3% |
| inspector.medium/plain/steady | 48.9 µs | 68.3 µs | +13.8% |
| inspector.medium/plain/teardown | 257.0 µs | 345.7 µs | -3.2% |
| keyed-append/compose | 1.14 ms | 1.55 ms | +57.3% |
| keyed-append/memory/mounted | 2313 KiB | 2313 KiB | +0.0% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-append/plain | 1.72 ms | 1.90 ms | +56.1% |
| keyed-insert/compose | 1.44 ms | 2.00 ms | -9.5% |
| keyed-insert/memory/mounted | 2305 KiB | 2305 KiB | -0.3% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-insert/plain | 1.19 ms | 1.59 ms | -14.0% |
| keyed-prepend/compose | 2.44 ms | 2.69 ms | +7.4% |
| keyed-prepend/memory/mounted | 2305 KiB | 2305 KiB | +0.0% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-prepend/plain | 1.33 ms | 1.71 ms | +0.6% |
| keyed-remove/compose | 2.65 ms | 2.86 ms | +10.0% |
| keyed-remove/memory/mounted | 2309 KiB | 2309 KiB | -0.3% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-remove/plain | 1.69 ms | 2.07 ms | +2.5% |
| keyed-replace/compose | 55.34 ms | 62.80 ms | +64.9% |
| keyed-replace/memory/mounted | 2357 KiB | 2357 KiB | +0.0% |
| keyed-replace/memory/teardown | 9 KiB | 9 KiB | — |
| keyed-replace/plain | 32.69 ms | 38.36 ms | +66.3% |
| keyed-reverse/compose | 1.50 ms | 1.61 ms | -2.4% |
| keyed-reverse/memory/mounted | 2317 KiB | 2317 KiB | -0.3% |
| keyed-reverse/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-reverse/plain | 1.02 ms | 1.10 ms | -0.9% |
| keyed-rotate/compose | 2.97 ms | 3.13 ms | +95.9% |
| keyed-rotate/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-rotate/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-rotate/plain | 1.43 ms | 1.63 ms | +45.1% |
| keyed-shuffle/compose | 1.62 ms | 1.74 ms | +3.7% |
| keyed-shuffle/memory/mounted | 2325 KiB | 2325 KiB | +0.3% |
| keyed-shuffle/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-shuffle/plain | 1.05 ms | 1.15 ms | +0.4% |
| mount-cycles/compose | 22.95 ms | 25.28 ms | +50.2% |
| mount-cycles/memory/mounted | 9 KiB | 9 KiB | +800.0% |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | — |
| mount-cycles/plain | 23.40 ms | 24.62 ms | +90.5% |
| mount-dispose/compose | 9.34 ms | 12.80 ms | +6.5% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | — |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| mount-dispose/plain | 7.40 ms | 8.25 ms | +10.8% |
| ordered-window-scroll/compose | 248.1 µs | 263.2 µs | -0.9% |
| ordered-window-scroll/memory/mounted | 1182 KiB | 1182 KiB | -0.6% |
| ordered-window-scroll/memory/teardown | 1 KiB | 1 KiB | — |
| projection-keyed-append-500/compose | 5.86 ms | 6.80 ms | -9.8% |
| projection-keyed-append-500/memory/mounted | 3409 KiB | 3409 KiB | -0.0% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/plain | 1.81 ms | 2.28 ms | +5.4% |
| projection-observe-100/compose | 1.30 ms | 2.18 ms | +4.9% |
| projection-observe-100/memory/mounted | 65 KiB | 65 KiB | -1.5% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 941.9 µs | 1.00 ms | -31.0% |
| projection-selection-500/memory/mounted | 4334 KiB | 4334 KiB | -0.2% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-selection-500/plain | 131.7 µs | 161.1 µs | -24.2% |
| scene-2d.extreme/compose/burst | 26.20 ms | 35.46 ms | -5.9% |
| scene-2d.extreme/compose/cold | 8.19 ms | 17.84 ms | -31.7% |
| scene-2d.extreme/compose/counts | 161.71 ms | 161.71 ms | -25.6% |
| scene-2d.extreme/compose/settle | 2.4 µs | 2.9 µs | +54.6% |
| scene-2d.extreme/compose/steady | 64.14 ms | 72.69 ms | -27.6% |
| scene-2d.extreme/compose/teardown | 1.10 ms | 1.77 ms | +2.3% |
| scene-2d.extreme/memory/mounted | 10257 KiB | 10257 KiB | +0.0% |
| scene-2d.extreme/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| scene-2d.extreme/plain/burst | 7.32 ms | 14.27 ms | -16.1% |
| scene-2d.extreme/plain/cold | 1.30 ms | 5.53 ms | -13.5% |
| scene-2d.extreme/plain/settle | 2.5 µs | 2.8 µs | +108.4% |
| scene-2d.extreme/plain/steady | 36.03 ms | 41.92 ms | -29.4% |
| scene-2d.extreme/plain/teardown | 636.7 µs | 945.6 µs | +20.7% |
| scene-2d.large/compose/burst | 29.63 ms | 36.81 ms | +7.7% |
| scene-2d.large/compose/cold | 5.88 ms | 13.68 ms | +10.7% |
| scene-2d.large/compose/counts | 196.94 ms | 196.94 ms | +0.2% |
| scene-2d.large/compose/settle | 1.4 µs | 1.8 µs | +18.4% |
| scene-2d.large/compose/steady | 90.29 ms | 98.24 ms | +0.1% |
| scene-2d.large/compose/teardown | 1.28 ms | 1.77 ms | +10.8% |
| scene-2d.large/memory/mounted | 4279 KiB | 4279 KiB | -0.2% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.large/plain/burst | 9.63 ms | 13.08 ms | +10.8% |
| scene-2d.large/plain/cold | 2.06 ms | 2.45 ms | -9.3% |
| scene-2d.large/plain/settle | 1.2 µs | 1.4 µs | +27.7% |
| scene-2d.large/plain/steady | 56.51 ms | 57.57 ms | +5.8% |
| scene-2d.large/plain/teardown | 498.6 µs | 722.3 µs | -6.1% |
| scene-2d.medium/compose/burst | 15.73 ms | 22.90 ms | -25.6% |
| scene-2d.medium/compose/cold | 4.97 ms | 6.95 ms | +33.7% |
| scene-2d.medium/compose/counts | 111.11 ms | 111.11 ms | -25.3% |
| scene-2d.medium/compose/settle | 1.5 µs | 2.3 µs | +24.5% |
| scene-2d.medium/compose/steady | 45.39 ms | 50.51 ms | -32.5% |
| scene-2d.medium/compose/teardown | 892.7 µs | 1.44 ms | +0.4% |
| scene-2d.medium/memory/mounted | 2358 KiB | 2358 KiB | +0.0% |
| scene-2d.medium/memory/teardown | 1 KiB | 1 KiB | — |
| scene-2d.medium/plain/burst | 7.70 ms | 9.41 ms | +3.0% |
| scene-2d.medium/plain/cold | 1.16 ms | 2.96 ms | -16.6% |
| scene-2d.medium/plain/settle | 1.8 µs | 2.5 µs | +80.0% |
| scene-2d.medium/plain/steady | 29.62 ms | 32.44 ms | -24.1% |
| scene-2d.medium/plain/teardown | 400.1 µs | 679.3 µs | -11.0% |
| scene-3d/compose | 5.23 ms | 7.78 ms | -38.1% |
| scene-3d/memory/mounted | 1357 KiB | 1357 KiB | -0.7% |
| scene-3d/memory/teardown | 8 KiB | 8 KiB | — |
| scene-3d/plain | 2.69 ms | 3.31 ms | -26.8% |
| session-cycle.extreme/compose/burst | 152.70 ms | 199.38 ms | +62.9% |
| session-cycle.extreme/compose/cold | 4.8 µs | 15.8 µs | +25.6% |
| session-cycle.extreme/compose/counts | 317.62 ms | 317.62 ms | -5.2% |
| session-cycle.extreme/compose/settle | 2.4 µs | 2.9 µs | +12.4% |
| session-cycle.extreme/compose/steady | 176.14 ms | 243.32 ms | -10.7% |
| session-cycle.extreme/compose/teardown | 2.3 µs | 3.7 µs | +4.8% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.extreme/plain/burst | 124.75 ms | 204.97 ms | +2.9% |
| session-cycle.extreme/plain/cold | 4.8 µs | 8.0 µs | +19.5% |
| session-cycle.extreme/plain/settle | 2.6 µs | 3.1 µs | +19.6% |
| session-cycle.extreme/plain/steady | 215.73 ms | 260.59 ms | +7.6% |
| session-cycle.extreme/plain/teardown | 2.7 µs | 3.6 µs | +32.8% |
| session-cycle.large/compose/burst | 51.37 ms | 89.63 ms | -8.3% |
| session-cycle.large/compose/cold | 5.0 µs | 8.5 µs | +46.2% |
| session-cycle.large/compose/counts | 114.56 ms | 114.56 ms | -3.5% |
| session-cycle.large/compose/settle | 2.4 µs | 2.8 µs | +59.1% |
| session-cycle.large/compose/steady | 65.27 ms | 93.01 ms | +9.4% |
| session-cycle.large/compose/teardown | 2.7 µs | 3.9 µs | +54.8% |
| session-cycle.large/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.large/plain/burst | 46.64 ms | 59.96 ms | +7.1% |
| session-cycle.large/plain/cold | 4.6 µs | 7.4 µs | +20.4% |
| session-cycle.large/plain/settle | 2.4 µs | 2.7 µs | +28.0% |
| session-cycle.large/plain/steady | 67.41 ms | 89.05 ms | +7.2% |
| session-cycle.large/plain/teardown | 2.1 µs | 2.7 µs | +23.4% |
| session-cycle.medium/compose/burst | 10.82 ms | 22.18 ms | -30.8% |
| session-cycle.medium/compose/cold | 3.3 µs | 6.6 µs | +10.4% |
| session-cycle.medium/compose/counts | 37.42 ms | 37.42 ms | -10.1% |
| session-cycle.medium/compose/settle | 1.1 µs | 1.9 µs | -0.9% |
| session-cycle.medium/compose/steady | 23.22 ms | 29.56 ms | +22.9% |
| session-cycle.medium/compose/teardown | 1.3 µs | 1.7 µs | +23.6% |
| session-cycle.medium/memory/mounted | 2 KiB | 2 KiB | — |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/plain/burst | 11.91 ms | 14.82 ms | +5.7% |
| session-cycle.medium/plain/cold | 3.2 µs | 7.6 µs | +5.9% |
| session-cycle.medium/plain/settle | 1.2 µs | 1.5 µs | +12.4% |
| session-cycle.medium/plain/steady | 17.35 ms | 21.91 ms | +28.9% |
| session-cycle.medium/plain/teardown | 1.2 µs | 1.5 µs | +31.2% |
| spatial-scene.extreme/compose/burst | 140.74 ms | 152.33 ms | +72.4% |
| spatial-scene.extreme/compose/cold | 12.08 ms | 20.33 ms | +12.3% |
| spatial-scene.extreme/compose/counts | 286.11 ms | 286.11 ms | +73.6% |
| spatial-scene.extreme/compose/settle | 1.5 µs | 2.0 µs | -1.0% |
| spatial-scene.extreme/compose/steady | 57.55 ms | 75.04 ms | +43.6% |
| spatial-scene.extreme/compose/teardown | 5.05 ms | 8.13 ms | +70.4% |
| spatial-scene.extreme/memory/mounted | 7580 KiB | 7580 KiB | +5.3% |
| spatial-scene.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| spatial-scene.extreme/plain/burst | 50.16 ms | 64.09 ms | +31.1% |
| spatial-scene.extreme/plain/cold | 5.15 ms | 8.30 ms | +122.2% |
| spatial-scene.extreme/plain/settle | 1.8 µs | 2.7 µs | +12.5% |
| spatial-scene.extreme/plain/steady | 80.79 ms | 96.37 ms | +47.7% |
| spatial-scene.extreme/plain/teardown | 1.45 ms | 1.88 ms | +0.8% |
| spatial-scene.large/compose/burst | 39.66 ms | 43.96 ms | +12.0% |
| spatial-scene.large/compose/cold | 3.52 ms | 8.17 ms | +7.9% |
| spatial-scene.large/compose/counts | 74.72 ms | 74.72 ms | +1.0% |
| spatial-scene.large/compose/settle | 1.3 µs | 1.6 µs | +50.5% |
| spatial-scene.large/compose/steady | 19.49 ms | 22.05 ms | +0.1% |
| spatial-scene.large/compose/teardown | 1.07 ms | 1.46 ms | +19.7% |
| spatial-scene.large/memory/mounted | 1864 KiB | 1864 KiB | +0.0% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | — |
| spatial-scene.large/plain/burst | 13.42 ms | 17.50 ms | +26.8% |
| spatial-scene.large/plain/cold | 1.09 ms | 4.39 ms | +6.1% |
| spatial-scene.large/plain/settle | 1.4 µs | 1.8 µs | +51.2% |
| spatial-scene.large/plain/steady | 24.44 ms | 29.64 ms | +1.2% |
| spatial-scene.large/plain/teardown | 320.8 µs | 475.6 µs | -4.8% |
| spatial-scene.medium/compose/burst | 8.08 ms | 10.29 ms | -9.3% |
| spatial-scene.medium/compose/cold | 804.7 µs | 1.79 ms | -10.4% |
| spatial-scene.medium/compose/counts | 23.82 ms | 23.82 ms | -5.2% |
| spatial-scene.medium/compose/settle | 0.8 µs | 1.0 µs | -33.1% |
| spatial-scene.medium/compose/steady | 6.42 ms | 6.96 ms | -1.1% |
| spatial-scene.medium/compose/teardown | 212.3 µs | 351.9 µs | -8.4% |
| spatial-scene.medium/memory/mounted | 741 KiB | 741 KiB | +0.0% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.medium/plain/burst | 3.17 ms | 4.19 ms | -11.0% |
| spatial-scene.medium/plain/cold | 271.6 µs | 717.1 µs | -6.3% |
| spatial-scene.medium/plain/settle | 0.9 µs | 1.2 µs | -28.1% |
| spatial-scene.medium/plain/steady | 6.53 ms | 7.18 ms | -1.8% |
| spatial-scene.medium/plain/teardown | 69.0 µs | 127.0 µs | -25.8% |
| status-panel/compose | 597.7 µs | 639.8 µs | +69.6% |
| status-panel/memory/mounted | 51 KiB | 51 KiB | +2.0% |
| status-panel/memory/teardown | 9 KiB | 9 KiB | — |
| status-panel/plain | 97.5 µs | 103.1 µs | +57.1% |
| unwind/compose | 2.66 ms | 7.43 ms | -42.7% |
| unwind/memory/mounted | 2 KiB | 2 KiB | — |
| unwind/memory/teardown | 1 KiB | 1 KiB | — |
| unwind/plain | 3.05 ms | 4.24 ms | -16.4% |
| update-batched/compose | 1.30 ms | 1.37 ms | -43.9% |
| update-batched/memory/mounted | 2017 KiB | 2017 KiB | +0.0% |
| update-batched/memory/teardown | 1 KiB | 1 KiB | — |
| update-batched/plain | 596.4 µs | 610.6 µs | -40.9% |
| update-fanout/compose | 972.0 µs | 1.03 ms | +4.0% |
| update-fanout/memory/mounted | 1997 KiB | 1997 KiB | +0.4% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 571.5 µs | 605.4 µs | +4.4% |
| update-leaf/compose | 29.4 µs | 34.3 µs | -4.4% |
| update-leaf/memory/mounted | 3019 KiB | 3019 KiB | -0.2% |
| update-leaf/memory/teardown | 1 KiB | 1 KiB | — |
| update-leaf/plain | 14.4 µs | 16.4 µs | -8.2% |
| update-repeated/compose | 179.1 µs | 199.7 µs | -31.1% |
| update-repeated/memory/mounted | 16 KiB | 16 KiB | -5.9% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | — |
| update-repeated/plain | 28.1 µs | 28.3 µs | -36.0% |
| virtual-filtered-list.extreme/compose/burst | 555.45 ms | 571.76 ms | -4.9% |
| virtual-filtered-list.extreme/compose/cold | 324.41 ms | 330.55 ms | -5.0% |
| virtual-filtered-list.extreme/compose/counts | 876.60 ms | 876.60 ms | -6.1% |
| virtual-filtered-list.extreme/compose/settle | 2.1 µs | 2.7 µs | -38.2% |
| virtual-filtered-list.extreme/compose/steady | 9.62 ms | 10.27 ms | +8.3% |
| virtual-filtered-list.extreme/compose/teardown | 479.2 µs | 1.22 ms | -16.4% |
| virtual-filtered-list.extreme/memory/mounted | 29084 KiB | 29084 KiB | -0.1% |
| virtual-filtered-list.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| virtual-filtered-list.extreme/plain/burst | 517.77 ms | 530.71 ms | -1.1% |
| virtual-filtered-list.extreme/plain/cold | 324.51 ms | 336.19 ms | -0.6% |
| virtual-filtered-list.extreme/plain/settle | 2.2 µs | 2.8 µs | -35.8% |
| virtual-filtered-list.extreme/plain/steady | 6.65 ms | 8.06 ms | -16.6% |
| virtual-filtered-list.extreme/plain/teardown | 213.9 µs | 286.3 µs | -7.9% |
| virtual-filtered-list.large/compose/burst | 89.55 ms | 93.92 ms | +6.4% |
| virtual-filtered-list.large/compose/cold | 50.11 ms | 54.39 ms | +1.6% |
| virtual-filtered-list.large/compose/counts | 153.19 ms | 153.19 ms | +2.9% |
| virtual-filtered-list.large/compose/settle | 1.7 µs | 2.1 µs | +9.7% |
| virtual-filtered-list.large/compose/steady | 7.80 ms | 13.16 ms | -5.4% |
| virtual-filtered-list.large/compose/teardown | 281.3 µs | 362.7 µs | +5.9% |
| virtual-filtered-list.large/memory/mounted | 6524 KiB | 6524 KiB | -0.1% |
| virtual-filtered-list.large/memory/teardown | 0 KiB | 0 KiB | — |
| virtual-filtered-list.large/plain/burst | 78.64 ms | 81.12 ms | +3.6% |
| virtual-filtered-list.large/plain/cold | 48.21 ms | 51.58 ms | +1.8% |
| virtual-filtered-list.large/plain/settle | 1.9 µs | 2.5 µs | -0.2% |
| virtual-filtered-list.large/plain/steady | 5.29 ms | 7.57 ms | +14.4% |
| virtual-filtered-list.large/plain/teardown | 109.1 µs | 152.2 µs | +22.2% |
| virtual-filtered-list.medium/compose/burst | 24.07 ms | 26.29 ms | -0.4% |
| virtual-filtered-list.medium/compose/cold | 12.82 ms | 15.70 ms | +6.4% |
| virtual-filtered-list.medium/compose/counts | 58.41 ms | 58.41 ms | +8.3% |
| virtual-filtered-list.medium/compose/settle | 1.0 µs | 1.9 µs | +41.5% |
| virtual-filtered-list.medium/compose/steady | 11.45 ms | 14.60 ms | -1.3% |
| virtual-filtered-list.medium/compose/teardown | 234.4 µs | 275.6 µs | +4.9% |
| virtual-filtered-list.medium/memory/mounted | 1649 KiB | 1649 KiB | -0.5% |
| virtual-filtered-list.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.medium/plain/burst | 19.04 ms | 20.35 ms | +1.8% |
| virtual-filtered-list.medium/plain/cold | 11.16 ms | 12.59 ms | -0.3% |
| virtual-filtered-list.medium/plain/settle | 1.0 µs | 1.4 µs | +51.5% |
| virtual-filtered-list.medium/plain/steady | 5.93 ms | 8.01 ms | +21.0% |
| virtual-filtered-list.medium/plain/teardown | 68.1 µs | 92.9 µs | +3.2% |

## Trends over the last 4 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 4
    line [5309.1, 3930.7, 2825.2, 2889.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [3258.4, 4532.7, 4595.4, 4462.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [6300.8, 6879.1, 5534.5, 7403.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [39322.4, 39055.0, 40096.3, 42568.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.5, 0.9, 0.9, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [12225.0, 13538.2, 13764.1, 13756.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1139.8, 1618.4, 1664.9, 1790.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [2531.8, 1775.5, 1773.1, 3204.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [3507.7, 3820.0, 4369.6, 5967.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [42614.6, 29082.1, 30741.2, 53890.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.6, 0.7, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [15652.8, 10726.8, 10772.6, 20843.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [907.6, 734.1, 840.2, 1241.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [855.0, 1082.2, 597.2, 599.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [2012.2, 1484.5, 980.0, 1275.9]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [17411.7, 20674.8, 11676.3, 11807.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.0, 0.6, 0.5, 0.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [5968.8, 7851.1, 4546.6, 4426.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [486.5, 349.8, 220.2, 217.4]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 4
    line [2500.0, 2445.7, 2552.2, 2584.1]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 4
    line [625.7, 593.2, 553.0, 541.3]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 4
    line [6577.0, 7311.7, 7794.2, 5376.9]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 4
    line [110736.8, 92567.8, 107819.9, 84935.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [741803.2, 833069.7, 646100.1, 544074.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [448922.9, 495198.1, 366116.4, 319854.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [1261835.8, 1380213.8, 1048610.2, 880494.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.4, 2.2, 3.1, 1.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [12042.9, 16924.0, 9783.0, 8745.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1297.7, 1490.0, 1240.3, 1151.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [107366.7, 90474.6, 91154.9, 141199.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [60597.7, 50873.8, 50626.4, 78694.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [187195.8, 155968.0, 159034.9, 245684.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.7, 1.2, 1.7, 1.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [9406.9, 7679.9, 9842.1, 16109.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [494.4, 467.0, 483.7, 648.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [37079.7, 42528.1, 41736.2, 43197.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [20437.5, 22692.4, 22261.8, 23207.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [67948.5, 86389.4, 83366.7, 86380.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.7, 1.2, 1.3, 1.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [6830.0, 9426.0, 8612.6, 9083.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [189.7, 227.9, 241.1, 261.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [15859.4, 11369.8, 11380.2, 10023.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [617.0, 395.0, 402.7, 337.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [19888.8, 17984.6, 15943.5, 16606.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.8, 0.7, 1.1, 0.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [1031.3, 809.0, 611.3, 626.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [534.2, 427.7, 383.1, 382.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [5969.8, 4400.4, 4461.2, 8933.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [267.1, 244.0, 228.0, 361.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [11158.1, 7452.1, 8912.4, 14389.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.6, 0.9, 0.9, 0.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [832.7, 605.9, 629.7, 1003.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [214.7, 181.6, 184.6, 323.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [2465.9, 3169.8, 1842.2, 2099.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [205.7, 227.7, 167.8, 169.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [4367.6, 5450.8, 3653.4, 4617.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.6, 0.6, 1.0, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [836.2, 1000.5, 638.5, 626.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [102.9, 118.0, 89.7, 94.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [54152.9, 38892.5, 45185.3, 47142.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [36900.6, 31896.7, 31671.4, 40341.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [231825.1, 148883.4, 168242.3, 204527.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.6, 1.8, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [65539.5, 39402.9, 49010.2, 49698.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1840.1, 1039.8, 1397.4, 1330.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [8829.0, 11203.0, 9607.5, 10546.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [7156.8, 6599.3, 7889.1, 7969.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [32372.8, 41535.4, 40845.1, 44895.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.8, 1.2, 1.1, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [8861.5, 12010.3, 11616.5, 12986.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [249.7, 298.8, 297.1, 322.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [6648.1, 8948.4, 5421.7, 4786.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4388.3, 7160.6, 5002.4, 3189.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [27526.7, 39401.4, 30670.0, 27233.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.1, 1.1, 1.0, 0.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [6512.3, 8710.6, 5612.2, 4949.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [186.7, 261.4, 188.8, 150.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [32152.0, 32352.8, 30723.8, 34186.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [18926.3, 18025.8, 18617.9, 20286.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [235510.7, 220474.6, 233726.3, 263457.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.7, 1.9, 1.4, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [110593.1, 123523.4, 120306.0, 135736.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [840.0, 950.1, 941.4, 1010.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [19771.0, 13105.3, 15625.6, 18647.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [11531.2, 11559.5, 10430.0, 11043.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [138481.5, 95590.1, 110374.4, 118134.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.8, 2.0, 1.3, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [63489.7, 42617.3, 48311.1, 53591.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [598.3, 385.9, 475.5, 479.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [7274.4, 5968.9, 5774.0, 9975.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4498.9, 3389.8, 3180.7, 7014.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [47630.5, 43461.1, 42686.5, 71245.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 1.1, 1.0, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [19165.7, 17078.7, 16195.7, 24764.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [227.6, 185.0, 192.4, 323.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [47282.1, 39873.7, 41379.4, 55880.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [30851.5, 17725.6, 23982.8, 38074.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [217514.2, 163017.7, 181183.2, 254528.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.2, 1.5, 1.9, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [72057.9, 67266.9, 73735.7, 90642.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1221.8, 1013.4, 1116.9, 1484.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [14497.1, 15063.9, 12724.1, 10633.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [10648.3, 12250.2, 7900.3, 7148.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [82788.8, 102189.2, 68158.2, 69677.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.0, 1.8, 1.6, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [26448.7, 31174.5, 24215.6, 21323.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [413.7, 438.2, 354.6, 313.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [4432.0, 6096.5, 5293.2, 6583.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [3171.3, 3527.2, 3206.4, 3590.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [20153.5, 29228.1, 29605.3, 32019.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.8, 1.0, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [7376.7, 8990.8, 9108.4, 9358.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [130.3, 162.1, 174.1, 173.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [15580.6, 20270.6, 15467.3, 19165.8]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [92065.5, 96593.1, 115131.3, 105560.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [314246.7, 304359.4, 353318.6, 319106.2]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.0, 2.3, 1.7, 2.1]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [85114.5, 86145.4, 83442.4, 94815.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [57234.6, 57364.2, 50976.0, 62707.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [7439.6, 7781.5, 7894.2, 9254.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [33029.2, 29556.5, 30212.6, 42716.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [135531.8, 117804.6, 122729.5, 163778.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.5, 1.2, 1.3, 1.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [37117.6, 34009.4, 34700.5, 55052.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [13188.6, 11168.8, 11285.8, 16826.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [5859.2, 7296.3, 6313.2, 4939.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [17188.8, 17946.9, 13707.8, 14936.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [79142.3, 97523.6, 66630.0, 57667.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.6, 1.3, 1.8, 0.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [29631.9, 38628.0, 27959.1, 23687.4]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [7159.0, 7520.6, 6676.9, 5181.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [50373.1, 56168.2, 57526.7, 66727.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [20514.4, 18001.8, 19193.5, 23563.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [150804.7, 166373.4, 166312.3, 187719.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.7, 1.7, 2.1, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [27089.9, 42399.3, 38830.1, 46886.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [9680.6, 10738.5, 10642.6, 12567.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [17769.5, 20721.5, 20183.6, 22353.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [6322.1, 7554.1, 7115.6, 8742.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [46158.2, 72940.6, 74148.4, 57040.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.1, 1.4, 1.5, 1.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [8837.0, 11942.8, 12587.5, 12290.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2067.3, 2443.3, 2359.5, 2481.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [14073.0, 11126.3, 13590.7, 13781.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [6365.9, 4274.1, 5561.2, 6735.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [43165.9, 27743.2, 37889.8, 36914.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.1, 1.0, 0.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [8343.0, 6289.1, 7630.6, 8039.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1354.1, 1018.9, 1101.2, 1135.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [172645.3, 110678.3, 133676.5, 133898.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [29472.4, 31457.8, 32170.1, 29102.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [436124.2, 329656.0, 369693.5, 372379.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.6, 2.1, 1.8, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [153499.9, 94572.1, 122687.3, 122361.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [15300.6, 11756.0, 13180.0, 12944.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [27012.3, 37780.6, 34417.8, 38416.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [6346.2, 7629.0, 7444.6, 7763.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [76461.3, 95000.5, 96401.6, 101752.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.4, 1.5, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [24619.0, 33180.5, 35598.7, 35746.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2513.6, 2848.3, 2749.4, 2850.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [19371.1, 21235.8, 19321.5, 20690.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4788.9, 4801.1, 5434.9, 4501.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [60064.8, 68514.5, 75731.2, 62459.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.8, 1.6, 1.2, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [16543.8, 19316.0, 21200.4, 17984.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1354.8, 1114.5, 1199.5, 1235.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [24998.5, 21857.9, 22023.1, 34306.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [21655.9, 15455.1, 17076.8, 26338.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [91880.3, 75132.1, 77791.4, 113796.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.8, 1.5, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [2635.3, 2111.4, 2184.9, 3429.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [11502.9, 9802.1, 10003.8, 14180.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [11400.3, 9328.7, 10035.4, 14058.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [8946.3, 7253.0, 7720.8, 13055.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [36052.9, 29772.9, 29928.4, 45693.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.9, 1.1, 1.3, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [1350.8, 1077.0, 1158.7, 1589.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [3694.4, 3254.3, 3584.7, 4808.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [4961.9, 4190.0, 3395.0, 3904.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4691.8, 3205.8, 2808.0, 2838.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [15850.9, 14071.7, 12183.2, 14437.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.7, 0.7, 1.0, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [766.9, 579.7, 486.5, 517.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1294.3, 1111.9, 1027.4, 1111.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [30156.0, 29602.0, 34049.5, 32478.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [26498.2, 25075.2, 29166.9, 23356.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [113983.9, 107944.6, 141142.8, 97621.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.0, 1.8, 1.6, 2.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [19961.2, 17398.3, 25421.0, 15878.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [12564.4, 13720.0, 13550.5, 13094.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [12993.8, 10954.3, 10755.2, 17126.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [11531.8, 8227.8, 8802.4, 14288.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [55953.0, 42679.6, 42929.6, 79484.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 1.2, 1.3, 1.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [8515.9, 6320.8, 6266.6, 13250.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [4406.1, 3670.3, 3698.0, 5718.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [5559.5, 4755.3, 5611.7, 4907.9]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4587.1, 4209.3, 5133.0, 3831.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [23151.0, 21534.7, 25536.3, 17586.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.3, 1.1, 0.7, 0.9]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [3863.7, 3730.1, 4877.6, 3268.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1452.2, 1423.7, 1499.5, 1334.9]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 4
    line [7603.8, 8214.2, 8541.0, 9421.9]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [4239.5, 5652.2, 5401.4, 5568.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [12201.6, 12637.6, 12208.4, 13622.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [22665.0, 23928.6, 24130.6, 26528.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.8, 1.2, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [134.9, 156.6, 147.4, 150.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1523.0, 1981.0, 1839.2, 1954.4]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [4013.2, 3010.9, 3625.5, 3683.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [9183.5, 6611.0, 7545.9, 7161.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [17436.2, 14392.6, 16070.8, 19555.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.1, 0.8, 0.7, 0.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [256.6, 182.3, 191.4, 193.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1398.8, 959.0, 1053.2, 1079.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [1351.8, 1028.8, 718.3, 745.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [2494.4, 1653.1, 1265.2, 1253.0]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [4643.4, 4488.3, 3579.6, 3657.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [0.6, 0.5, 0.6, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [186.2, 158.3, 120.6, 121.0]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [402.3, 341.1, 268.6, 274.4]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 4
    line [793.1, 714.6, 725.1, 1140.9]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 4
    line [2001.0, 2575.8, 1591.6, 1440.0]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 4
    line [2226.6, 2332.0, 2272.6, 2440.0]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 4
    line [2624.0, 1826.4, 2409.4, 2651.5]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 4
    line [45807.2, 32439.3, 33564.2, 55337.4]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 4
    line [2283.3, 2903.9, 1539.8, 1503.0]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 4
    line [2207.1, 1527.5, 1515.4, 2968.5]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 4
    line [2890.9, 2192.6, 1559.1, 1616.3]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 4
    line [17493.8, 14826.1, 15277.9, 22953.1]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 4
    line [10202.5, 6970.8, 8762.4, 9335.8]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 4
    line [251.6, 208.9, 250.4, 248.1]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 4
    line [11157.0, 6752.9, 6498.6, 5861.3]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 4
    line [1309.1, 1036.5, 1241.6, 1302.5]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 4
    line [1184.8, 1151.2, 1364.1, 941.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [23462.1, 27107.7, 27832.2, 26197.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [8646.0, 11268.1, 11998.9, 8193.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [173314.8, 189758.3, 217468.5, 161706.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.4, 2.4, 1.6, 2.4]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [70400.8, 72616.1, 88573.3, 64140.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1019.3, 1061.0, 1076.3, 1101.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [27885.9, 24935.9, 27500.9, 29629.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [5491.5, 4515.3, 5313.5, 5883.8]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [203204.0, 165009.0, 196486.3, 196944.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.8, 1.3, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [94418.2, 69019.5, 90228.2, 90289.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [1245.3, 1021.0, 1158.7, 1284.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [17594.9, 19195.3, 21149.9, 15727.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [3358.0, 3454.0, 3719.1, 4971.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [121139.4, 123927.9, 148763.9, 111114.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.2, 1.9, 1.2, 1.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [51610.0, 54093.7, 67222.8, 45391.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [817.1, 816.7, 889.4, 892.7]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 4
    line [7420.4, 6352.0, 8443.6, 5227.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [120648.0, 106676.5, 93746.0, 152704.6]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4.5, 4.7, 3.9, 4.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [471065.8, 325182.0, 335080.1, 317619.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.4, 2.2, 2.1, 2.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [173883.9, 198837.5, 197169.9, 176141.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2.4, 2.3, 2.2, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [47742.0, 44568.5, 56047.4, 51371.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [4.4, 4.2, 3.4, 5.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [133047.6, 117560.2, 118695.0, 114562.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.9, 1.5, 2.4]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [60508.7, 59375.2, 59684.9, 65271.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2.3, 2.1, 1.8, 2.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [13079.7, 12967.9, 15622.1, 10816.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [3.9, 3.3, 3.0, 3.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [41601.7, 34221.7, 41619.1, 37420.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.9, 1.4, 1.1, 1.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [25697.9, 14219.8, 18890.0, 23217.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2.1, 1.4, 1.1, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [102628.5, 85180.6, 81629.4, 140739.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [9488.7, 6726.8, 10757.8, 12077.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [200550.8, 180814.3, 164834.8, 286106.9]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.5, 1.3, 1.5, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [44072.2, 36388.5, 40088.4, 57554.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [2878.1, 2756.5, 2964.0, 5051.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [39252.1, 26988.1, 35414.2, 39659.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [3473.1, 2596.8, 3258.6, 3516.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [80467.3, 57165.5, 73986.9, 74720.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.6, 1.1, 0.9, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [20767.6, 13962.4, 19474.5, 19492.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [928.2, 680.1, 891.5, 1067.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [10647.5, 13235.2, 8908.7, 8081.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [1130.3, 1348.3, 898.2, 804.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [27366.3, 36150.4, 25133.2, 23823.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.5, 1.1, 1.2, 0.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [7448.8, 10234.8, 6487.2, 6417.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [291.6, 322.2, 231.8, 212.3]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 4
    line [415.1, 350.4, 352.5, 597.7]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 4
    line [3620.9, 4338.4, 4640.8, 2656.9]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 4
    line [1686.4, 1638.8, 2317.7, 1299.2]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 4
    line [1803.6, 1229.0, 934.3, 972.0]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 4
    line [22.6, 30.2, 30.7, 29.4]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 4
    line [221.9, 228.0, 259.8, 179.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 4
    line [724842.7, 632002.3, 584169.5, 555454.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 4
    line [446844.8, 381898.4, 341546.6, 324406.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 4
    line [1192075.0, 1035528.5, 933528.3, 876601.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.0, 2.4, 3.4, 2.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 4
    line [12791.7, 9114.9, 8878.9, 9617.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [645.1, 534.3, 573.6, 479.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 4
    line [74141.3, 87476.1, 84161.5, 89554.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 4
    line [45256.4, 50046.8, 49322.3, 50108.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 4
    line [131246.7, 150494.7, 148912.6, 153193.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 4
    line [1.1, 1.7, 1.6, 1.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 4
    line [6298.8, 8037.8, 8243.5, 7799.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [212.0, 247.3, 265.7, 281.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 4
    line [28196.6, 22145.1, 24177.6, 24074.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 4
    line [13119.1, 10001.6, 12045.1, 12819.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 4
    line [62105.4, 44490.1, 53915.7, 58410.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 4
    line [2.0, 1.1, 0.7, 1.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 4
    line [12840.1, 8042.8, 11595.4, 11447.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 4
    line [286.6, 190.4, 223.4, 234.4]
```
