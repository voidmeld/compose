# Compose performance

Latest: `92884bcc3ccb9aa2ac170207664956acebc91e5b` on 2026-12-23T085321Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 2.89 ms | 2.94 ms | -45.9% |
| animate-many/memory/mounted | 2076 KiB | 2076 KiB | +0.1% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 1.09 ms | 1.13 ms | -33.2% |
| animated-navigation.extreme/compose/burst | 3.61 ms | 3.90 ms | -21.2% |
| animated-navigation.extreme/compose/cold | 8.27 ms | 12.33 ms | -0.4% |
| animated-navigation.extreme/compose/counts | 45.16 ms | 45.16 ms | +7.3% |
| animated-navigation.extreme/compose/settle | 0.9 µs | 1.5 µs | +21.7% |
| animated-navigation.extreme/compose/steady | 13.41 ms | 14.05 ms | -4.7% |
| animated-navigation.extreme/compose/teardown | 2.46 ms | 4.03 ms | +36.2% |
| animated-navigation.extreme/memory/mounted | 6495 KiB | 6495 KiB | -0.1% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.extreme/plain/burst | 799.9 µs | 1.46 ms | +3.8% |
| animated-navigation.extreme/plain/cold | 4.50 ms | 9.47 ms | +29.6% |
| animated-navigation.extreme/plain/settle | 1.3 µs | 1.8 µs | +126.6% |
| animated-navigation.extreme/plain/steady | 9.86 ms | 17.82 ms | -3.4% |
| animated-navigation.extreme/plain/teardown | 3.76 ms | 7.02 ms | +24.0% |
| animated-navigation.large/compose/burst | 1.75 ms | 1.83 ms | -0.7% |
| animated-navigation.large/compose/cold | 3.60 ms | 6.55 ms | -0.4% |
| animated-navigation.large/compose/counts | 29.77 ms | 29.77 ms | +1.7% |
| animated-navigation.large/compose/settle | 1.2 µs | 1.4 µs | +133.7% |
| animated-navigation.large/compose/steady | 10.17 ms | 11.74 ms | -5.5% |
| animated-navigation.large/compose/teardown | 1.22 ms | 1.55 ms | +60.9% |
| animated-navigation.large/memory/mounted | 3250 KiB | 3250 KiB | -0.1% |
| animated-navigation.large/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.large/plain/burst | 354.0 µs | 453.3 µs | -6.8% |
| animated-navigation.large/plain/cold | 2.53 ms | 4.04 ms | +154.4% |
| animated-navigation.large/plain/settle | 0.8 µs | 1.1 µs | +104.7% |
| animated-navigation.large/plain/steady | 4.71 ms | 5.29 ms | -8.2% |
| animated-navigation.large/plain/teardown | 1.03 ms | 1.33 ms | +26.4% |
| animated-navigation.medium/compose/burst | 870.7 µs | 917.3 µs | -22.6% |
| animated-navigation.medium/compose/cold | 1.40 ms | 3.07 ms | -19.6% |
| animated-navigation.medium/compose/counts | 16.27 ms | 16.27 ms | -20.2% |
| animated-navigation.medium/compose/settle | 0.8 µs | 1.1 µs | +18.3% |
| animated-navigation.medium/compose/steady | 5.84 ms | 6.14 ms | -26.5% |
| animated-navigation.medium/compose/teardown | 407.1 µs | 526.5 µs | -3.2% |
| animated-navigation.medium/memory/mounted | 1062 KiB | 1062 KiB | -0.6% |
| animated-navigation.medium/memory/teardown | 1 KiB | 1 KiB | — |
| animated-navigation.medium/plain/burst | 177.5 µs | 254.5 µs | -23.4% |
| animated-navigation.medium/plain/cold | 530.0 µs | 1.59 ms | -24.5% |
| animated-navigation.medium/plain/settle | 0.3 µs | 0.8 µs | -11.1% |
| animated-navigation.medium/plain/steady | 2.18 ms | 2.28 ms | -15.1% |
| animated-navigation.medium/plain/teardown | 186.6 µs | 347.8 µs | -12.8% |
| branch-swap/compose | 3.21 ms | 5.01 ms | +31.6% |
| branch-swap/memory/mounted | 22 KiB | 22 KiB | -4.3% |
| branch-swap/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| branch-swap/plain | 2.83 ms | 3.96 ms | +14.4% |
| cold-mount-100/compose | 662.3 µs | 903.6 µs | +19.8% |
| cold-mount-100/memory/mounted | 2447 KiB | 2447 KiB | +0.0% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-100/plain | 421.2 µs | 856.2 µs | -3.5% |
| cold-mount-1000/compose | 5.21 ms | 8.70 ms | -31.9% |
| cold-mount-1000/memory/mounted | 24043 KiB | 24043 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| cold-mount-1000/plain | 6.36 ms | 7.09 ms | +2.3% |
| cold-mount-10000/compose | 93.68 ms | 114.06 ms | +63.2% |
| cold-mount-10000/memory/mounted | 245505 KiB | 245505 KiB | -0.0% |
| cold-mount-10000/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| cold-mount-10000/plain | 78.49 ms | 96.61 ms | +77.8% |
| data-grid.extreme/compose/burst | 891.60 ms | 927.81 ms | -2.4% |
| data-grid.extreme/compose/cold | 523.96 ms | 560.53 ms | -3.0% |
| data-grid.extreme/compose/counts | 1428.60 ms | 1428.60 ms | -0.3% |
| data-grid.extreme/compose/settle | 2.6 µs | 12.3 µs | +27.8% |
| data-grid.extreme/compose/steady | 12.09 ms | 14.17 ms | -27.8% |
| data-grid.extreme/compose/teardown | 1.56 ms | 2.86 ms | -7.8% |
| data-grid.extreme/memory/mounted | 30367 KiB | 30367 KiB | -0.0% |
| data-grid.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| data-grid.extreme/plain/burst | 795.03 ms | 838.78 ms | -1.9% |
| data-grid.extreme/plain/cold | 488.92 ms | 519.40 ms | -4.9% |
| data-grid.extreme/plain/settle | 2.5 µs | 3.3 µs | +22.1% |
| data-grid.extreme/plain/steady | 14.86 ms | 19.92 ms | -28.8% |
| data-grid.extreme/plain/teardown | 609.5 µs | 1.18 ms | +18.3% |
| data-grid.large/compose/burst | 115.25 ms | 126.05 ms | +25.3% |
| data-grid.large/compose/cold | 61.32 ms | 65.94 ms | +20.4% |
| data-grid.large/compose/counts | 188.20 ms | 188.20 ms | +20.7% |
| data-grid.large/compose/settle | 2.3 µs | 2.9 µs | +77.5% |
| data-grid.large/compose/steady | 9.39 ms | 13.41 ms | +18.1% |
| data-grid.large/compose/teardown | 688.0 µs | 1.05 ms | +40.6% |
| data-grid.large/memory/mounted | 7038 KiB | 7038 KiB | -0.1% |
| data-grid.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| data-grid.large/plain/burst | 90.05 ms | 94.94 ms | +16.0% |
| data-grid.large/plain/cold | 54.57 ms | 57.89 ms | +16.9% |
| data-grid.large/plain/settle | 2.4 µs | 3.0 µs | +127.4% |
| data-grid.large/plain/steady | 7.07 ms | 9.64 ms | -3.1% |
| data-grid.large/plain/teardown | 222.6 µs | 274.8 µs | +57.9% |
| data-grid.medium/compose/burst | 43.79 ms | 50.31 ms | -2.1% |
| data-grid.medium/compose/cold | 23.31 ms | 25.71 ms | +1.1% |
| data-grid.medium/compose/counts | 85.87 ms | 85.87 ms | -1.9% |
| data-grid.medium/compose/settle | 2.4 µs | 2.8 µs | +40.6% |
| data-grid.medium/compose/steady | 8.70 ms | 11.92 ms | -0.6% |
| data-grid.medium/compose/teardown | 272.4 µs | 324.8 µs | +8.3% |
| data-grid.medium/memory/mounted | 3668 KiB | 3668 KiB | +0.0% |
| data-grid.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| data-grid.medium/plain/burst | 35.12 ms | 38.78 ms | -0.7% |
| data-grid.medium/plain/cold | 20.97 ms | 22.66 ms | -1.3% |
| data-grid.medium/plain/settle | 2.1 µs | 2.4 µs | +43.7% |
| data-grid.medium/plain/steady | 4.81 ms | 8.16 ms | -4.2% |
| data-grid.medium/plain/teardown | 78.7 µs | 114.3 µs | -11.0% |
| dense-dashboard.extreme/compose/burst | 10.28 ms | 12.18 ms | -35.2% |
| dense-dashboard.extreme/compose/cold | 348.7 µs | 696.8 µs | -34.1% |
| dense-dashboard.extreme/compose/counts | 15.13 ms | 15.13 ms | -32.0% |
| dense-dashboard.extreme/compose/settle | 0.7 µs | 1.0 µs | +1.1% |
| dense-dashboard.extreme/compose/steady | 615.4 µs | 650.4 µs | -40.7% |
| dense-dashboard.extreme/compose/teardown | 350.0 µs | 527.9 µs | -34.2% |
| dense-dashboard.extreme/memory/mounted | 1315 KiB | 1315 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.extreme/plain/burst | 4.16 ms | 6.77 ms | -38.3% |
| dense-dashboard.extreme/plain/cold | 147.2 µs | 298.8 µs | -32.0% |
| dense-dashboard.extreme/plain/settle | 0.8 µs | 1.0 µs | +27.8% |
| dense-dashboard.extreme/plain/steady | 94.8 µs | 112.5 µs | -30.9% |
| dense-dashboard.extreme/plain/teardown | 164.3 µs | 220.7 µs | -29.4% |
| dense-dashboard.large/compose/burst | 5.58 ms | 8.29 ms | +9.2% |
| dense-dashboard.large/compose/cold | 297.5 µs | 854.8 µs | +31.1% |
| dense-dashboard.large/compose/counts | 8.57 ms | 8.57 ms | +3.0% |
| dense-dashboard.large/compose/settle | 1.0 µs | 1.6 µs | +26.8% |
| dense-dashboard.large/compose/steady | 561.3 µs | 593.2 µs | -9.4% |
| dense-dashboard.large/compose/teardown | 201.4 µs | 325.7 µs | +2.6% |
| dense-dashboard.large/memory/mounted | 692 KiB | 692 KiB | +0.0% |
| dense-dashboard.large/memory/teardown | 8 KiB | 8 KiB | — |
| dense-dashboard.large/plain/burst | 1.97 ms | 4.51 ms | +6.6% |
| dense-dashboard.large/plain/cold | 106.6 µs | 613.3 µs | +31.6% |
| dense-dashboard.large/plain/settle | 0.7 µs | 1.2 µs | -13.9% |
| dense-dashboard.large/plain/steady | 84.1 µs | 91.9 µs | -10.3% |
| dense-dashboard.large/plain/teardown | 99.7 µs | 215.6 µs | +18.7% |
| dense-dashboard.medium/compose/burst | 2.38 ms | 4.79 ms | -16.9% |
| dense-dashboard.medium/compose/cold | 250.7 µs | 718.1 µs | +8.6% |
| dense-dashboard.medium/compose/counts | 5.99 ms | 5.99 ms | -15.3% |
| dense-dashboard.medium/compose/settle | 0.7 µs | 1.1 µs | +25.0% |
| dense-dashboard.medium/compose/steady | 814.2 µs | 854.8 µs | -20.2% |
| dense-dashboard.medium/compose/teardown | 108.2 µs | 224.8 µs | -10.3% |
| dense-dashboard.medium/memory/mounted | 338 KiB | 338 KiB | -2.0% |
| dense-dashboard.medium/memory/teardown | 1 KiB | 1 KiB | — |
| dense-dashboard.medium/plain/burst | 1.40 ms | 2.76 ms | +15.7% |
| dense-dashboard.medium/plain/cold | 101.8 µs | 231.7 µs | -23.4% |
| dense-dashboard.medium/plain/settle | 0.5 µs | 1.3 µs | -25.5% |
| dense-dashboard.medium/plain/steady | 111.3 µs | 131.5 µs | -18.6% |
| dense-dashboard.medium/plain/teardown | 50.2 µs | 66.8 µs | -13.1% |
| entities-identity-churn-10.extreme/compose/burst | 39.20 ms | 46.87 ms | +24.9% |
| entities-identity-churn-10.extreme/compose/cold | 21.34 ms | 33.99 ms | +15.7% |
| entities-identity-churn-10.extreme/compose/counts | 160.33 ms | 160.33 ms | +31.0% |
| entities-identity-churn-10.extreme/compose/settle | 1.6 µs | 2.4 µs | +54.1% |
| entities-identity-churn-10.extreme/compose/steady | 42.76 ms | 46.31 ms | +17.9% |
| entities-identity-churn-10.extreme/compose/teardown | 1.01 ms | 2.08 ms | +9.2% |
| entities-identity-churn-10.extreme/memory/mounted | 4485 KiB | 4485 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 14.47 ms | 16.47 ms | +31.3% |
| entities-identity-churn-10.extreme/plain/cold | 7.69 ms | 14.70 ms | +39.4% |
| entities-identity-churn-10.extreme/plain/settle | 1.4 µs | 1.5 µs | +36.4% |
| entities-identity-churn-10.extreme/plain/steady | 26.77 ms | 31.34 ms | +6.5% |
| entities-identity-churn-10.extreme/plain/teardown | 452.0 µs | 650.7 µs | +50.5% |
| entities-identity-churn-10.large/compose/burst | 14.73 ms | 22.08 ms | +36.7% |
| entities-identity-churn-10.large/compose/cold | 9.24 ms | 18.63 ms | +4.2% |
| entities-identity-churn-10.large/compose/counts | 62.16 ms | 62.16 ms | +32.3% |
| entities-identity-churn-10.large/compose/settle | 2.2 µs | 2.4 µs | +89.8% |
| entities-identity-churn-10.large/compose/steady | 15.77 ms | 18.03 ms | +18.3% |
| entities-identity-churn-10.large/compose/teardown | 516.8 µs | 680.7 µs | +65.3% |
| entities-identity-churn-10.large/memory/mounted | 1817 KiB | 1817 KiB | +0.4% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.large/plain/burst | 4.47 ms | 7.79 ms | +29.6% |
| entities-identity-churn-10.large/plain/cold | 4.38 ms | 8.72 ms | +107.6% |
| entities-identity-churn-10.large/plain/settle | 2.1 µs | 2.5 µs | +128.7% |
| entities-identity-churn-10.large/plain/steady | 8.32 ms | 10.16 ms | +14.4% |
| entities-identity-churn-10.large/plain/teardown | 120.6 µs | 168.1 µs | +39.1% |
| entities-identity-churn-10.medium/compose/burst | 6.64 ms | 9.48 ms | -21.8% |
| entities-identity-churn-10.medium/compose/cold | 5.49 ms | 10.71 ms | -3.5% |
| entities-identity-churn-10.medium/compose/counts | 34.87 ms | 34.87 ms | -23.5% |
| entities-identity-churn-10.medium/compose/settle | 1.8 µs | 2.3 µs | +22.3% |
| entities-identity-churn-10.medium/compose/steady | 7.47 ms | 11.51 ms | -21.7% |
| entities-identity-churn-10.medium/compose/teardown | 244.0 µs | 352.5 µs | -17.0% |
| entities-identity-churn-10.medium/memory/mounted | 975 KiB | 975 KiB | +0.9% |
| entities-identity-churn-10.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 2.05 ms | 4.63 ms | -8.8% |
| entities-identity-churn-10.medium/plain/cold | 1.27 ms | 3.85 ms | -6.7% |
| entities-identity-churn-10.medium/plain/settle | 1.0 µs | 1.9 µs | +17.9% |
| entities-identity-churn-10.medium/plain/steady | 4.19 ms | 7.24 ms | -22.6% |
| entities-identity-churn-10.medium/plain/teardown | 62.8 µs | 101.1 µs | +0.5% |
| entities-identity-churn-50.extreme/compose/burst | 37.87 ms | 52.07 ms | +9.1% |
| entities-identity-churn-50.extreme/compose/cold | 27.62 ms | 44.89 ms | +16.3% |
| entities-identity-churn-50.extreme/compose/counts | 297.02 ms | 297.02 ms | +14.0% |
| entities-identity-churn-50.extreme/compose/settle | 2.2 µs | 2.3 µs | +15.0% |
| entities-identity-churn-50.extreme/compose/steady | 126.37 ms | 162.34 ms | -5.3% |
| entities-identity-churn-50.extreme/compose/teardown | 1.32 ms | 2.07 ms | +27.4% |
| entities-identity-churn-50.extreme/memory/mounted | 4498 KiB | 4498 KiB | -0.2% |
| entities-identity-churn-50.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-identity-churn-50.extreme/plain/burst | 14.30 ms | 29.84 ms | +2.2% |
| entities-identity-churn-50.extreme/plain/cold | 6.31 ms | 15.19 ms | +22.1% |
| entities-identity-churn-50.extreme/plain/settle | 2.2 µs | 2.9 µs | +9.2% |
| entities-identity-churn-50.extreme/plain/steady | 52.29 ms | 71.38 ms | -9.8% |
| entities-identity-churn-50.extreme/plain/teardown | 289.1 µs | 493.4 µs | -20.2% |
| entities-identity-churn-50.large/compose/burst | 11.04 ms | 18.37 ms | +9.4% |
| entities-identity-churn-50.large/compose/cold | 7.03 ms | 12.55 ms | -6.0% |
| entities-identity-churn-50.large/compose/counts | 85.36 ms | 85.36 ms | +10.7% |
| entities-identity-churn-50.large/compose/settle | 1.0 µs | 1.2 µs | +16.9% |
| entities-identity-churn-50.large/compose/steady | 37.37 ms | 46.96 ms | +5.7% |
| entities-identity-churn-50.large/compose/teardown | 320.7 µs | 475.8 µs | +5.0% |
| entities-identity-churn-50.large/memory/mounted | 1923 KiB | 1923 KiB | +0.0% |
| entities-identity-churn-50.large/memory/teardown | 8 KiB | 8 KiB | — |
| entities-identity-churn-50.large/plain/burst | 5.27 ms | 9.01 ms | +50.1% |
| entities-identity-churn-50.large/plain/cold | 1.94 ms | 6.61 ms | +19.5% |
| entities-identity-churn-50.large/plain/settle | 0.9 µs | 1.4 µs | -6.7% |
| entities-identity-churn-50.large/plain/steady | 15.88 ms | 21.19 ms | -1.0% |
| entities-identity-churn-50.large/plain/teardown | 97.6 µs | 211.1 µs | +11.2% |
| entities-identity-churn-50.medium/compose/burst | 8.45 ms | 9.85 ms | +42.5% |
| entities-identity-churn-50.medium/compose/cold | 5.00 ms | 5.86 ms | +51.7% |
| entities-identity-churn-50.medium/compose/counts | 52.66 ms | 52.66 ms | +8.9% |
| entities-identity-churn-50.medium/compose/settle | 1.9 µs | 2.4 µs | +118.6% |
| entities-identity-churn-50.medium/compose/steady | 18.02 ms | 34.08 ms | +6.5% |
| entities-identity-churn-50.medium/compose/teardown | 232.0 µs | 477.9 µs | +20.8% |
| entities-identity-churn-50.medium/memory/mounted | 1077 KiB | 1077 KiB | -2.2% |
| entities-identity-churn-50.medium/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-identity-churn-50.medium/plain/burst | 2.35 ms | 4.12 ms | -8.2% |
| entities-identity-churn-50.medium/plain/cold | 1.08 ms | 2.34 ms | +31.1% |
| entities-identity-churn-50.medium/plain/settle | 1.5 µs | 2.2 µs | +72.8% |
| entities-identity-churn-50.medium/plain/steady | 8.50 ms | 12.88 ms | +24.6% |
| entities-identity-churn-50.medium/plain/teardown | 72.5 µs | 99.5 µs | +40.2% |
| entities-identity-churn.extreme/compose/burst | 54.02 ms | 62.35 ms | +31.5% |
| entities-identity-churn.extreme/compose/cold | 21.55 ms | 39.57 ms | -16.9% |
| entities-identity-churn.extreme/compose/counts | 198.41 ms | 198.41 ms | +18.3% |
| entities-identity-churn.extreme/compose/settle | 2.2 µs | 2.6 µs | +70.1% |
| entities-identity-churn.extreme/compose/steady | 83.53 ms | 92.86 ms | +15.4% |
| entities-identity-churn.extreme/compose/teardown | 1.51 ms | 2.17 ms | +39.3% |
| entities-identity-churn.extreme/memory/mounted | 4807 KiB | 4807 KiB | -0.3% |
| entities-identity-churn.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.extreme/plain/burst | 16.91 ms | 32.56 ms | +7.8% |
| entities-identity-churn.extreme/plain/cold | 6.20 ms | 15.85 ms | +0.5% |
| entities-identity-churn.extreme/plain/settle | 1.9 µs | 2.3 µs | +75.3% |
| entities-identity-churn.extreme/plain/steady | 32.54 ms | 39.33 ms | -21.1% |
| entities-identity-churn.extreme/plain/teardown | 361.3 µs | 615.0 µs | -1.2% |
| entities-identity-churn.large/compose/burst | 14.34 ms | 26.77 ms | -18.5% |
| entities-identity-churn.large/compose/cold | 9.57 ms | 14.82 ms | -27.1% |
| entities-identity-churn.large/compose/counts | 82.84 ms | 82.84 ms | -20.8% |
| entities-identity-churn.large/compose/settle | 1.7 µs | 2.2 µs | +3.7% |
| entities-identity-churn.large/compose/steady | 27.69 ms | 36.69 ms | -18.8% |
| entities-identity-churn.large/compose/teardown | 445.3 µs | 607.6 µs | -7.8% |
| entities-identity-churn.large/memory/mounted | 1807 KiB | 1807 KiB | +0.4% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.large/plain/burst | 4.98 ms | 11.10 ms | -1.8% |
| entities-identity-churn.large/plain/cold | 3.25 ms | 8.33 ms | -7.6% |
| entities-identity-churn.large/plain/settle | 1.9 µs | 2.4 µs | +26.3% |
| entities-identity-churn.large/plain/steady | 13.84 ms | 22.26 ms | -15.4% |
| entities-identity-churn.large/plain/teardown | 115.2 µs | 212.0 µs | -11.9% |
| entities-identity-churn.medium/compose/burst | 7.07 ms | 12.32 ms | +8.0% |
| entities-identity-churn.medium/compose/cold | 3.85 ms | 8.68 ms | +2.5% |
| entities-identity-churn.medium/compose/counts | 34.93 ms | 34.93 ms | +21.9% |
| entities-identity-churn.medium/compose/settle | 2.1 µs | 10.5 µs | +130.3% |
| entities-identity-churn.medium/compose/steady | 11.61 ms | 14.31 ms | +23.2% |
| entities-identity-churn.medium/compose/teardown | 246.7 µs | 308.8 µs | +41.0% |
| entities-identity-churn.medium/memory/mounted | 1026 KiB | 1026 KiB | -0.8% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.medium/plain/burst | 2.11 ms | 3.12 ms | +16.7% |
| entities-identity-churn.medium/plain/cold | 1.61 ms | 2.39 ms | +79.9% |
| entities-identity-churn.medium/plain/settle | 1.4 µs | 2.0 µs | +39.4% |
| entities-identity-churn.medium/plain/steady | 5.09 ms | 8.90 ms | -3.1% |
| entities-identity-churn.medium/plain/teardown | 54.1 µs | 87.7 µs | +12.6% |
| entities-integrated.extreme/compose/burst | 13.57 ms | 19.48 ms | -16.2% |
| entities-integrated.extreme/compose/cold | 86.30 ms | 119.06 ms | -23.7% |
| entities-integrated.extreme/compose/counts | 280.55 ms | 280.55 ms | -20.8% |
| entities-integrated.extreme/compose/settle | 1.5 µs | 1.9 µs | -0.6% |
| entities-integrated.extreme/compose/steady | 78.35 ms | 104.44 ms | -14.7% |
| entities-integrated.extreme/compose/teardown | 50.85 ms | 60.81 ms | -2.2% |
| entities-integrated.extreme/memory/mounted | 45323 KiB | 45323 KiB | +0.0% |
| entities-integrated.extreme/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| entities-integrated.extreme/plain/burst | 4.90 ms | 8.31 ms | -17.3% |
| entities-integrated.extreme/plain/cold | 29.39 ms | 39.49 ms | -8.4% |
| entities-integrated.extreme/plain/settle | 1.2 µs | 1.8 µs | -14.0% |
| entities-integrated.extreme/plain/steady | 19.24 ms | 37.23 ms | -22.9% |
| entities-integrated.extreme/plain/teardown | 22.11 ms | 31.68 ms | -7.0% |
| entities-integrated.large/compose/burst | 6.17 ms | 7.79 ms | -21.5% |
| entities-integrated.large/compose/cold | 34.37 ms | 45.14 ms | +22.0% |
| entities-integrated.large/compose/counts | 124.29 ms | 124.29 ms | +14.9% |
| entities-integrated.large/compose/settle | 1.8 µs | 2.0 µs | +90.4% |
| entities-integrated.large/compose/steady | 40.05 ms | 53.67 ms | +18.6% |
| entities-integrated.large/compose/teardown | 18.03 ms | 18.59 ms | +61.2% |
| entities-integrated.large/memory/mounted | 18706 KiB | 18706 KiB | -0.0% |
| entities-integrated.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.large/plain/burst | 2.06 ms | 4.86 ms | +5.8% |
| entities-integrated.large/plain/cold | 8.36 ms | 13.67 ms | -4.3% |
| entities-integrated.large/plain/settle | 1.6 µs | 2.0 µs | +83.6% |
| entities-integrated.large/plain/steady | 10.41 ms | 15.74 ms | +12.9% |
| entities-integrated.large/plain/teardown | 6.50 ms | 9.19 ms | +59.3% |
| entities-integrated.medium/compose/burst | 6.23 ms | 9.91 ms | -20.3% |
| entities-integrated.medium/compose/cold | 16.60 ms | 31.38 ms | -18.2% |
| entities-integrated.medium/compose/counts | 93.16 ms | 93.16 ms | -12.5% |
| entities-integrated.medium/compose/settle | 1.6 µs | 2.4 µs | +7.9% |
| entities-integrated.medium/compose/steady | 31.71 ms | 38.21 ms | -19.3% |
| entities-integrated.medium/compose/teardown | 9.19 ms | 9.78 ms | +8.9% |
| entities-integrated.medium/memory/mounted | 10103 KiB | 10103 KiB | -0.2% |
| entities-integrated.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.medium/plain/burst | 1.99 ms | 4.99 ms | -19.8% |
| entities-integrated.medium/plain/cold | 5.03 ms | 10.40 ms | -10.9% |
| entities-integrated.medium/plain/settle | 1.5 µs | 2.2 µs | +0.6% |
| entities-integrated.medium/plain/steady | 8.62 ms | 14.62 ms | -14.3% |
| entities-integrated.medium/plain/teardown | 2.92 ms | 4.50 ms | +5.7% |
| entities-relevance-saturated.extreme/compose/burst | 85.31 ms | 112.06 ms | +28.1% |
| entities-relevance-saturated.extreme/compose/cold | 22.67 ms | 38.21 ms | +15.3% |
| entities-relevance-saturated.extreme/compose/counts | 200.03 ms | 200.03 ms | +13.2% |
| entities-relevance-saturated.extreme/compose/settle | 2.6 µs | 2.9 µs | +32.7% |
| entities-relevance-saturated.extreme/compose/steady | 41.14 ms | 73.26 ms | +9.9% |
| entities-relevance-saturated.extreme/compose/teardown | 13.82 ms | 19.03 ms | +21.7% |
| entities-relevance-saturated.extreme/memory/mounted | 13621 KiB | 13621 KiB | +0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 15.43 ms | 31.86 ms | +4.0% |
| entities-relevance-saturated.extreme/plain/cold | 9.50 ms | 20.34 ms | +42.7% |
| entities-relevance-saturated.extreme/plain/settle | 2.6 µs | 3.3 µs | +40.5% |
| entities-relevance-saturated.extreme/plain/steady | 60.29 ms | 80.53 ms | -26.7% |
| entities-relevance-saturated.extreme/plain/teardown | 4.47 ms | 6.19 ms | +143.1% |
| entities-relevance-saturated.large/compose/burst | 24.68 ms | 38.62 ms | +8.2% |
| entities-relevance-saturated.large/compose/cold | 8.18 ms | 13.39 ms | +0.3% |
| entities-relevance-saturated.large/compose/counts | 60.35 ms | 60.35 ms | +2.1% |
| entities-relevance-saturated.large/compose/settle | 2.3 µs | 2.7 µs | +52.9% |
| entities-relevance-saturated.large/compose/steady | 12.10 ms | 18.92 ms | -3.4% |
| entities-relevance-saturated.large/compose/teardown | 3.21 ms | 4.01 ms | +24.6% |
| entities-relevance-saturated.large/memory/mounted | 5427 KiB | 5427 KiB | +0.1% |
| entities-relevance-saturated.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-relevance-saturated.large/plain/burst | 5.19 ms | 9.51 ms | +8.2% |
| entities-relevance-saturated.large/plain/cold | 4.02 ms | 9.08 ms | +93.9% |
| entities-relevance-saturated.large/plain/settle | 2.1 µs | 3.3 µs | +75.4% |
| entities-relevance-saturated.large/plain/steady | 21.99 ms | 29.14 ms | -9.2% |
| entities-relevance-saturated.large/plain/teardown | 1.38 ms | 1.61 ms | +75.6% |
| entities-relevance-saturated.medium/compose/burst | 9.05 ms | 14.31 ms | +2.8% |
| entities-relevance-saturated.medium/compose/cold | 4.56 ms | 6.16 ms | +46.2% |
| entities-relevance-saturated.medium/compose/counts | 24.21 ms | 24.21 ms | +0.6% |
| entities-relevance-saturated.medium/compose/settle | 1.0 µs | 1.2 µs | -5.7% |
| entities-relevance-saturated.medium/compose/steady | 6.78 ms | 11.20 ms | +24.0% |
| entities-relevance-saturated.medium/compose/teardown | 864.8 µs | 1.23 ms | +7.8% |
| entities-relevance-saturated.medium/memory/mounted | 2700 KiB | 2700 KiB | -0.3% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-relevance-saturated.medium/plain/burst | 2.35 ms | 4.36 ms | +16.0% |
| entities-relevance-saturated.medium/plain/cold | 1.66 ms | 3.65 ms | +23.4% |
| entities-relevance-saturated.medium/plain/settle | 0.9 µs | 1.0 µs | -10.9% |
| entities-relevance-saturated.medium/plain/steady | 10.17 ms | 13.15 ms | -2.8% |
| entities-relevance-saturated.medium/plain/teardown | 297.2 µs | 398.1 µs | +11.3% |
| entities-relevance-sweep.extreme/compose/burst | 106.61 ms | 122.36 ms | +21.8% |
| entities-relevance-sweep.extreme/compose/cold | 24.80 ms | 54.78 ms | +12.8% |
| entities-relevance-sweep.extreme/compose/counts | 344.75 ms | 344.75 ms | +31.2% |
| entities-relevance-sweep.extreme/compose/settle | 2.3 µs | 2.9 µs | +53.0% |
| entities-relevance-sweep.extreme/compose/steady | 114.10 ms | 147.18 ms | +17.9% |
| entities-relevance-sweep.extreme/compose/teardown | 11.77 ms | 13.41 ms | +14.3% |
| entities-relevance-sweep.extreme/memory/mounted | 13778 KiB | 13778 KiB | +0.0% |
| entities-relevance-sweep.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-sweep.extreme/plain/burst | 31.52 ms | 39.86 ms | +53.1% |
| entities-relevance-sweep.extreme/plain/cold | 8.40 ms | 19.05 ms | +41.5% |
| entities-relevance-sweep.extreme/plain/settle | 1.8 µs | 2.2 µs | +33.4% |
| entities-relevance-sweep.extreme/plain/steady | 35.42 ms | 42.13 ms | +75.0% |
| entities-relevance-sweep.extreme/plain/teardown | 2.13 ms | 3.92 ms | +12.4% |
| entities-relevance-sweep.large/compose/burst | 43.81 ms | 52.46 ms | +11.0% |
| entities-relevance-sweep.large/compose/cold | 10.32 ms | 19.22 ms | +36.0% |
| entities-relevance-sweep.large/compose/counts | 124.30 ms | 124.30 ms | +15.8% |
| entities-relevance-sweep.large/compose/settle | 2.0 µs | 2.6 µs | +4.9% |
| entities-relevance-sweep.large/compose/steady | 40.09 ms | 52.17 ms | +16.8% |
| entities-relevance-sweep.large/compose/teardown | 3.70 ms | 4.68 ms | +17.8% |
| entities-relevance-sweep.large/memory/mounted | 5603 KiB | 5603 KiB | +1.3% |
| entities-relevance-sweep.large/memory/teardown | 8 KiB | 8 KiB | — |
| entities-relevance-sweep.large/plain/burst | 8.46 ms | 9.59 ms | -14.6% |
| entities-relevance-sweep.large/plain/cold | 5.49 ms | 9.80 ms | +140.8% |
| entities-relevance-sweep.large/plain/settle | 2.5 µs | 3.1 µs | +94.7% |
| entities-relevance-sweep.large/plain/steady | 10.31 ms | 17.53 ms | +34.0% |
| entities-relevance-sweep.large/plain/teardown | 1.82 ms | 1.99 ms | +113.0% |
| entities-relevance-sweep.medium/compose/burst | 15.74 ms | 22.75 ms | -26.7% |
| entities-relevance-sweep.medium/compose/cold | 5.13 ms | 7.76 ms | -11.4% |
| entities-relevance-sweep.medium/compose/counts | 57.82 ms | 57.82 ms | -29.1% |
| entities-relevance-sweep.medium/compose/settle | 1.4 µs | 1.5 µs | +0.0% |
| entities-relevance-sweep.medium/compose/steady | 17.59 ms | 23.17 ms | -15.8% |
| entities-relevance-sweep.medium/compose/teardown | 1.22 ms | 1.71 ms | -7.7% |
| entities-relevance-sweep.medium/memory/mounted | 2772 KiB | 2772 KiB | -0.3% |
| entities-relevance-sweep.medium/memory/teardown | 8 KiB | 8 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 3.99 ms | 8.20 ms | -7.8% |
| entities-relevance-sweep.medium/plain/cold | 1.62 ms | 6.14 ms | -7.6% |
| entities-relevance-sweep.medium/plain/settle | 0.8 µs | 1.6 µs | -17.1% |
| entities-relevance-sweep.medium/plain/steady | 4.35 ms | 7.50 ms | -21.3% |
| entities-relevance-sweep.medium/plain/teardown | 358.2 µs | 660.4 µs | -19.8% |
| entity-labels-sparse.extreme/compose/burst | 30.17 ms | 38.77 ms | +31.3% |
| entity-labels-sparse.extreme/compose/cold | 18.54 ms | 28.07 ms | +11.3% |
| entity-labels-sparse.extreme/compose/counts | 102.47 ms | 102.47 ms | +25.1% |
| entity-labels-sparse.extreme/compose/settle | 2.1 µs | 2.7 µs | +81.1% |
| entity-labels-sparse.extreme/compose/steady | 2.99 ms | 3.26 ms | +25.9% |
| entity-labels-sparse.extreme/compose/teardown | 12.43 ms | 14.06 ms | +21.6% |
| entity-labels-sparse.extreme/memory/mounted | 12708 KiB | 12708 KiB | -0.0% |
| entity-labels-sparse.extreme/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| entity-labels-sparse.extreme/plain/burst | 11.16 ms | 22.93 ms | +64.5% |
| entity-labels-sparse.extreme/plain/cold | 7.85 ms | 29.17 ms | +41.5% |
| entity-labels-sparse.extreme/plain/settle | 1.9 µs | 2.6 µs | +87.4% |
| entity-labels-sparse.extreme/plain/steady | 957.1 µs | 3.42 ms | +25.5% |
| entity-labels-sparse.extreme/plain/teardown | 7.59 ms | 8.95 ms | +44.9% |
| entity-labels-sparse.large/compose/burst | 9.72 ms | 14.59 ms | -0.8% |
| entity-labels-sparse.large/compose/cold | 9.22 ms | 16.40 ms | +22.8% |
| entity-labels-sparse.large/compose/counts | 33.10 ms | 33.10 ms | +8.2% |
| entity-labels-sparse.large/compose/settle | 1.7 µs | 2.2 µs | +71.7% |
| entity-labels-sparse.large/compose/steady | 1.31 ms | 1.84 ms | +15.1% |
| entity-labels-sparse.large/compose/teardown | 3.97 ms | 4.54 ms | +14.0% |
| entity-labels-sparse.large/memory/mounted | 6602 KiB | 6602 KiB | +0.0% |
| entity-labels-sparse.large/memory/teardown | 8 KiB | 8 KiB | — |
| entity-labels-sparse.large/plain/burst | 3.59 ms | 5.94 ms | +2.5% |
| entity-labels-sparse.large/plain/cold | 4.75 ms | 6.20 ms | +141.0% |
| entity-labels-sparse.large/plain/settle | 1.0 µs | 1.5 µs | +8.0% |
| entity-labels-sparse.large/plain/steady | 353.9 µs | 518.8 µs | +4.7% |
| entity-labels-sparse.large/plain/teardown | 1.92 ms | 2.55 ms | +17.9% |
| entity-labels-sparse.medium/compose/burst | 3.78 ms | 4.46 ms | -28.5% |
| entity-labels-sparse.medium/compose/cold | 3.83 ms | 5.44 ms | -24.5% |
| entity-labels-sparse.medium/compose/counts | 13.10 ms | 13.10 ms | -39.7% |
| entity-labels-sparse.medium/compose/settle | 0.8 µs | 1.0 µs | +27.8% |
| entity-labels-sparse.medium/compose/steady | 511.4 µs | 649.3 µs | -33.4% |
| entity-labels-sparse.medium/compose/teardown | 1.09 ms | 1.37 ms | -18.2% |
| entity-labels-sparse.medium/memory/mounted | 2913 KiB | 2913 KiB | -0.3% |
| entity-labels-sparse.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.medium/plain/burst | 1.18 ms | 2.03 ms | -14.6% |
| entity-labels-sparse.medium/plain/cold | 943.9 µs | 1.67 ms | -29.7% |
| entity-labels-sparse.medium/plain/settle | 0.8 µs | 1.0 µs | +72.3% |
| entity-labels-sparse.medium/plain/steady | 147.5 µs | 170.5 µs | -29.9% |
| entity-labels-sparse.medium/plain/teardown | 453.5 µs | 653.4 µs | -9.7% |
| entity-labels.extreme/compose/burst | 27.46 ms | 35.10 ms | -25.7% |
| entity-labels.extreme/compose/cold | 26.42 ms | 28.96 ms | -12.0% |
| entity-labels.extreme/compose/counts | 123.40 ms | 123.40 ms | -10.6% |
| entity-labels.extreme/compose/settle | 1.5 µs | 2.1 µs | -11.6% |
| entity-labels.extreme/compose/steady | 18.31 ms | 24.77 ms | -33.0% |
| entity-labels.extreme/compose/teardown | 12.84 ms | 14.01 ms | -11.0% |
| entity-labels.extreme/memory/mounted | 13421 KiB | 13421 KiB | +0.1% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.extreme/plain/burst | 8.55 ms | 12.75 ms | -18.2% |
| entity-labels.extreme/plain/cold | 8.51 ms | 11.76 ms | -11.2% |
| entity-labels.extreme/plain/settle | 0.9 µs | 1.3 µs | -28.0% |
| entity-labels.extreme/plain/steady | 669.1 µs | 884.6 µs | -25.3% |
| entity-labels.extreme/plain/teardown | 5.52 ms | 6.64 ms | -11.8% |
| entity-labels.large/compose/burst | 11.48 ms | 18.52 ms | +6.9% |
| entity-labels.large/compose/cold | 9.94 ms | 14.14 ms | +27.3% |
| entity-labels.large/compose/counts | 53.76 ms | 53.76 ms | +17.1% |
| entity-labels.large/compose/settle | 2.0 µs | 2.4 µs | +88.4% |
| entity-labels.large/compose/steady | 7.06 ms | 13.93 ms | +13.1% |
| entity-labels.large/compose/teardown | 4.62 ms | 6.77 ms | +23.3% |
| entity-labels.large/memory/mounted | 6970 KiB | 6970 KiB | +0.0% |
| entity-labels.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels.large/plain/burst | 4.47 ms | 6.88 ms | +76.6% |
| entity-labels.large/plain/cold | 3.56 ms | 6.23 ms | +18.1% |
| entity-labels.large/plain/settle | 1.2 µs | 2.2 µs | +34.4% |
| entity-labels.large/plain/steady | 340.8 µs | 469.6 µs | -1.2% |
| entity-labels.large/plain/teardown | 1.95 ms | 2.38 ms | +19.7% |
| entity-labels.medium/compose/burst | 4.98 ms | 6.41 ms | -23.9% |
| entity-labels.medium/compose/cold | 4.32 ms | 5.44 ms | -27.5% |
| entity-labels.medium/compose/counts | 21.05 ms | 21.05 ms | -16.2% |
| entity-labels.medium/compose/settle | 0.6 µs | 0.8 µs | -50.0% |
| entity-labels.medium/compose/steady | 3.48 ms | 3.79 ms | -32.6% |
| entity-labels.medium/compose/teardown | 1.30 ms | 1.44 ms | -25.4% |
| entity-labels.medium/memory/mounted | 3089 KiB | 3089 KiB | +0.0% |
| entity-labels.medium/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entity-labels.medium/plain/burst | 1.34 ms | 2.30 ms | -30.7% |
| entity-labels.medium/plain/cold | 1.91 ms | 4.06 ms | +8.4% |
| entity-labels.medium/plain/settle | 0.4 µs | 0.6 µs | -29.6% |
| entity-labels.medium/plain/steady | 181.9 µs | 198.6 µs | -15.0% |
| entity-labels.medium/plain/teardown | 527.2 µs | 744.8 µs | -0.8% |
| events/compose | 10.52 ms | 26.20 ms | +26.6% |
| events/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| events/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| events/plain | 9.66 ms | 14.33 ms | +26.5% |
| inspector.extreme/compose/burst | 5.43 ms | 8.84 ms | -7.7% |
| inspector.extreme/compose/cold | 16.66 ms | 27.08 ms | +40.8% |
| inspector.extreme/compose/counts | 30.08 ms | 30.08 ms | +24.5% |
| inspector.extreme/compose/settle | 1.7 µs | 2.8 µs | +44.5% |
| inspector.extreme/compose/steady | 234.5 µs | 288.1 µs | +36.5% |
| inspector.extreme/compose/teardown | 2.70 ms | 4.40 ms | +19.1% |
| inspector.extreme/memory/mounted | 18640 KiB | 18640 KiB | -0.1% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| inspector.extreme/plain/burst | 1.33 ms | 1.63 ms | +21.1% |
| inspector.extreme/plain/cold | 7.41 ms | 10.70 ms | +27.9% |
| inspector.extreme/plain/settle | 1.0 µs | 1.2 µs | +12.3% |
| inspector.extreme/plain/steady | 82.4 µs | 97.0 µs | +25.0% |
| inspector.extreme/plain/teardown | 4.86 ms | 6.07 ms | +6.2% |
| inspector.large/compose/burst | 2.38 ms | 2.51 ms | +11.5% |
| inspector.large/compose/cold | 5.73 ms | 9.33 ms | +20.5% |
| inspector.large/compose/counts | 15.69 ms | 15.69 ms | +16.7% |
| inspector.large/compose/settle | 1.0 µs | 1.2 µs | +10.3% |
| inspector.large/compose/steady | 153.7 µs | 185.6 µs | +12.1% |
| inspector.large/compose/teardown | 900.9 µs | 1.11 ms | +6.9% |
| inspector.large/memory/mounted | 6661 KiB | 6661 KiB | -0.2% |
| inspector.large/memory/teardown | 9 KiB | 9 KiB | -43.8% |
| inspector.large/plain/burst | 515.2 µs | 605.1 µs | +7.3% |
| inspector.large/plain/cold | 2.25 ms | 3.74 ms | +2.7% |
| inspector.large/plain/settle | 0.5 µs | 0.7 µs | -4.2% |
| inspector.large/plain/steady | 56.8 µs | 68.7 µs | +2.3% |
| inspector.large/plain/teardown | 1.43 ms | 1.84 ms | +7.9% |
| inspector.medium/compose/burst | 737.1 µs | 819.8 µs | -45.8% |
| inspector.medium/compose/cold | 1.24 ms | 2.63 ms | -49.6% |
| inspector.medium/compose/counts | 3.27 ms | 3.27 ms | -44.2% |
| inspector.medium/compose/settle | 0.5 µs | 0.6 µs | -12.4% |
| inspector.medium/compose/steady | 122.7 µs | 160.0 µs | -35.5% |
| inspector.medium/compose/teardown | 258.8 µs | 444.2 µs | -35.1% |
| inspector.medium/memory/mounted | 1916 KiB | 1916 KiB | -0.4% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| inspector.medium/plain/burst | 166.2 µs | 206.6 µs | -35.2% |
| inspector.medium/plain/cold | 794.6 µs | 1.76 ms | -16.7% |
| inspector.medium/plain/settle | 0.3 µs | 0.5 µs | -17.8% |
| inspector.medium/plain/steady | 46.5 µs | 71.3 µs | -29.0% |
| inspector.medium/plain/teardown | 258.9 µs | 420.7 µs | -32.1% |
| keyed-append/compose | 650.7 µs | 970.1 µs | -7.5% |
| keyed-append/memory/mounted | 2313 KiB | 2313 KiB | +0.0% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-append/plain | 1.02 ms | 1.94 ms | -13.5% |
| keyed-insert/compose | 2.11 ms | 2.43 ms | -21.4% |
| keyed-insert/memory/mounted | 2305 KiB | 2305 KiB | +0.0% |
| keyed-insert/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-insert/plain | 1.42 ms | 2.50 ms | -30.3% |
| keyed-prepend/compose | 2.42 ms | 3.00 ms | -3.2% |
| keyed-prepend/memory/mounted | 2305 KiB | 2305 KiB | -0.3% |
| keyed-prepend/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-prepend/plain | 1.26 ms | 1.69 ms | -3.7% |
| keyed-remove/compose | 1.56 ms | 1.78 ms | +8.9% |
| keyed-remove/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-remove/plain | 1.10 ms | 1.47 ms | -1.8% |
| keyed-replace/compose | 44.68 ms | 52.03 ms | +35.2% |
| keyed-replace/memory/mounted | 2349 KiB | 2349 KiB | -0.3% |
| keyed-replace/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| keyed-replace/plain | 25.76 ms | 37.40 ms | +37.9% |
| keyed-reverse/compose | 2.16 ms | 2.40 ms | -29.1% |
| keyed-reverse/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-reverse/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-reverse/plain | 1.12 ms | 1.33 ms | -23.2% |
| keyed-rotate/compose | 1.48 ms | 1.91 ms | -2.0% |
| keyed-rotate/memory/mounted | 2325 KiB | 2325 KiB | +0.3% |
| keyed-rotate/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-rotate/plain | 860.7 µs | 982.1 µs | -12.6% |
| keyed-shuffle/compose | 1.59 ms | 1.73 ms | -45.0% |
| keyed-shuffle/memory/mounted | 2325 KiB | 2325 KiB | +0.7% |
| keyed-shuffle/memory/teardown | 9 KiB | 9 KiB | — |
| keyed-shuffle/plain | 1.06 ms | 1.14 ms | -29.6% |
| mount-cycles/compose | 18.24 ms | 22.16 ms | +31.6% |
| mount-cycles/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | — |
| mount-cycles/plain | 16.75 ms | 18.14 ms | +54.1% |
| mount-dispose/compose | 5.90 ms | 9.60 ms | +25.0% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | -88.9% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 5.51 ms | 6.41 ms | +7.2% |
| ordered-window-scroll/compose | 153.2 µs | 189.3 µs | -4.5% |
| ordered-window-scroll/memory/mounted | 1181 KiB | 1181 KiB | +0.0% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/compose | 5.88 ms | 6.81 ms | -47.8% |
| projection-keyed-append-500/memory/mounted | 3410 KiB | 3410 KiB | +0.0% |
| projection-keyed-append-500/memory/teardown | 8 KiB | 8 KiB | — |
| projection-keyed-append-500/plain | 1.97 ms | 2.62 ms | -22.5% |
| projection-observe-100/compose | 866.2 µs | 1.23 ms | +1.4% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 1.13 ms | 1.17 ms | -19.5% |
| projection-selection-500/memory/mounted | 4326 KiB | 4326 KiB | -0.2% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-selection-500/plain | 138.1 µs | 147.8 µs | -24.1% |
| scene-2d.extreme/compose/burst | 19.24 ms | 30.42 ms | -29.4% |
| scene-2d.extreme/compose/cold | 9.88 ms | 23.81 ms | -6.1% |
| scene-2d.extreme/compose/counts | 172.40 ms | 172.40 ms | -23.1% |
| scene-2d.extreme/compose/settle | 1.5 µs | 1.8 µs | -13.1% |
| scene-2d.extreme/compose/steady | 69.26 ms | 77.72 ms | -25.5% |
| scene-2d.extreme/compose/teardown | 987.1 µs | 1.24 ms | -20.3% |
| scene-2d.extreme/memory/mounted | 10241 KiB | 10241 KiB | +0.0% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.extreme/plain/burst | 8.36 ms | 12.63 ms | -2.9% |
| scene-2d.extreme/plain/cold | 1.36 ms | 5.61 ms | -16.2% |
| scene-2d.extreme/plain/settle | 1.0 µs | 1.7 µs | -27.8% |
| scene-2d.extreme/plain/steady | 40.88 ms | 43.63 ms | -20.4% |
| scene-2d.extreme/plain/teardown | 498.2 µs | 966.6 µs | -17.3% |
| scene-2d.large/compose/burst | 19.54 ms | 29.17 ms | +22.1% |
| scene-2d.large/compose/cold | 4.12 ms | 8.95 ms | -15.0% |
| scene-2d.large/compose/counts | 139.06 ms | 139.06 ms | +7.3% |
| scene-2d.large/compose/settle | 1.5 µs | 2.1 µs | +39.1% |
| scene-2d.large/compose/steady | 58.15 ms | 64.41 ms | +5.0% |
| scene-2d.large/compose/teardown | 886.9 µs | 1.42 ms | +18.4% |
| scene-2d.large/memory/mounted | 4287 KiB | 4287 KiB | +0.4% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.large/plain/burst | 9.11 ms | 10.95 ms | +69.1% |
| scene-2d.large/plain/cold | 1.19 ms | 2.82 ms | +25.3% |
| scene-2d.large/plain/settle | 1.3 µs | 1.7 µs | +19.8% |
| scene-2d.large/plain/steady | 31.95 ms | 40.68 ms | -4.8% |
| scene-2d.large/plain/teardown | 475.7 µs | 599.2 µs | +28.3% |
| scene-2d.medium/compose/burst | 17.37 ms | 21.53 ms | -21.2% |
| scene-2d.medium/compose/cold | 3.44 ms | 5.28 ms | -17.4% |
| scene-2d.medium/compose/counts | 120.20 ms | 120.20 ms | -19.7% |
| scene-2d.medium/compose/settle | 1.1 µs | 1.5 µs | -25.7% |
| scene-2d.medium/compose/steady | 51.88 ms | 55.76 ms | -23.8% |
| scene-2d.medium/compose/teardown | 792.9 µs | 988.3 µs | -20.3% |
| scene-2d.medium/memory/mounted | 2358 KiB | 2358 KiB | -0.3% |
| scene-2d.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.medium/plain/burst | 6.13 ms | 8.78 ms | +5.4% |
| scene-2d.medium/plain/cold | 1.11 ms | 4.97 ms | -52.7% |
| scene-2d.medium/plain/settle | 0.8 µs | 1.7 µs | -37.1% |
| scene-2d.medium/plain/steady | 31.77 ms | 34.29 ms | -23.0% |
| scene-2d.medium/plain/teardown | 357.5 µs | 635.4 µs | -27.9% |
| scene-3d/compose | 6.65 ms | 8.04 ms | -30.4% |
| scene-3d/memory/mounted | 1357 KiB | 1357 KiB | +0.0% |
| scene-3d/memory/teardown | 8 KiB | 8 KiB | — |
| scene-3d/plain | 2.65 ms | 3.82 ms | -32.6% |
| session-cycle.extreme/compose/burst | 98.70 ms | 128.01 ms | -21.2% |
| session-cycle.extreme/compose/cold | 4.3 µs | 6.7 µs | +9.4% |
| session-cycle.extreme/compose/counts | 296.40 ms | 296.40 ms | +0.8% |
| session-cycle.extreme/compose/settle | 1.9 µs | 2.2 µs | -1.1% |
| session-cycle.extreme/compose/steady | 190.65 ms | 226.44 ms | +3.2% |
| session-cycle.extreme/compose/teardown | 2.1 µs | 2.5 µs | -6.3% |
| session-cycle.extreme/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| session-cycle.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| session-cycle.extreme/plain/burst | 134.51 ms | 152.43 ms | +20.3% |
| session-cycle.extreme/plain/cold | 4.6 µs | 7.1 µs | +9.2% |
| session-cycle.extreme/plain/settle | 2.2 µs | 2.5 µs | +18.5% |
| session-cycle.extreme/plain/steady | 175.83 ms | 245.69 ms | -17.4% |
| session-cycle.extreme/plain/teardown | 2.1 µs | 2.4 µs | +12.3% |
| session-cycle.large/compose/burst | 44.36 ms | 52.53 ms | -14.6% |
| session-cycle.large/compose/cold | 3.7 µs | 6.0 µs | +8.8% |
| session-cycle.large/compose/counts | 108.60 ms | 108.60 ms | -19.8% |
| session-cycle.large/compose/settle | 1.6 µs | 2.1 µs | +2.5% |
| session-cycle.large/compose/steady | 63.08 ms | 78.03 ms | +0.7% |
| session-cycle.large/compose/teardown | 2.0 µs | 2.5 µs | +9.9% |
| session-cycle.large/memory/mounted | 10 KiB | 10 KiB | +0.0% |
| session-cycle.large/memory/teardown | 1 KiB | 1 KiB | — |
| session-cycle.large/plain/burst | 50.50 ms | 66.81 ms | +18.3% |
| session-cycle.large/plain/cold | 4.1 µs | 5.0 µs | -0.3% |
| session-cycle.large/plain/settle | 1.5 µs | 2.1 µs | -2.0% |
| session-cycle.large/plain/steady | 49.53 ms | 87.99 ms | -23.1% |
| session-cycle.large/plain/teardown | 1.9 µs | 2.7 µs | +6.2% |
| session-cycle.medium/compose/burst | 10.28 ms | 19.93 ms | +40.8% |
| session-cycle.medium/compose/cold | 2.6 µs | 5.6 µs | +32.5% |
| session-cycle.medium/compose/counts | 38.15 ms | 38.15 ms | +45.7% |
| session-cycle.medium/compose/settle | 1.0 µs | 2.1 µs | +25.5% |
| session-cycle.medium/compose/steady | 14.93 ms | 25.27 ms | +22.6% |
| session-cycle.medium/compose/teardown | 1.1 µs | 1.6 µs | +21.9% |
| session-cycle.medium/memory/mounted | 2 KiB | 2 KiB | — |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 12.22 ms | 19.47 ms | +95.0% |
| session-cycle.medium/plain/cold | 2.8 µs | 3.8 µs | +47.6% |
| session-cycle.medium/plain/settle | 1.0 µs | 1.4 µs | +13.0% |
| session-cycle.medium/plain/steady | 13.13 ms | 22.41 ms | +25.8% |
| session-cycle.medium/plain/teardown | 1.2 µs | 1.3 µs | +30.3% |
| spatial-scene.extreme/compose/burst | 116.43 ms | 124.91 ms | +23.7% |
| spatial-scene.extreme/compose/cold | 7.77 ms | 10.53 ms | -30.2% |
| spatial-scene.extreme/compose/counts | 204.60 ms | 204.60 ms | +26.9% |
| spatial-scene.extreme/compose/settle | 1.8 µs | 2.6 µs | +23.4% |
| spatial-scene.extreme/compose/steady | 36.23 ms | 38.88 ms | -13.5% |
| spatial-scene.extreme/compose/teardown | 4.16 ms | 7.66 ms | +3.8% |
| spatial-scene.extreme/memory/mounted | 5986 KiB | 5986 KiB | -17.7% |
| spatial-scene.extreme/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| spatial-scene.extreme/plain/burst | 48.25 ms | 73.49 ms | +10.2% |
| spatial-scene.extreme/plain/cold | 2.72 ms | 6.87 ms | +14.3% |
| spatial-scene.extreme/plain/settle | 2.5 µs | 3.0 µs | +63.2% |
| spatial-scene.extreme/plain/steady | 53.75 ms | 67.24 ms | -3.8% |
| spatial-scene.extreme/plain/teardown | 1.43 ms | 3.18 ms | -7.6% |
| spatial-scene.large/compose/burst | 26.82 ms | 29.99 ms | +20.9% |
| spatial-scene.large/compose/cold | 2.26 ms | 4.17 ms | +11.4% |
| spatial-scene.large/compose/counts | 50.16 ms | 50.16 ms | +10.9% |
| spatial-scene.large/compose/settle | 0.9 µs | 1.1 µs | +2.2% |
| spatial-scene.large/compose/steady | 13.53 ms | 15.30 ms | +2.1% |
| spatial-scene.large/compose/teardown | 620.6 µs | 826.0 µs | +6.5% |
| spatial-scene.large/memory/mounted | 1848 KiB | 1848 KiB | -0.5% |
| spatial-scene.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.large/plain/burst | 8.23 ms | 13.57 ms | +15.7% |
| spatial-scene.large/plain/cold | 1.23 ms | 1.73 ms | +83.2% |
| spatial-scene.large/plain/settle | 1.0 µs | 1.1 µs | +13.2% |
| spatial-scene.large/plain/steady | 18.00 ms | 20.45 ms | +6.9% |
| spatial-scene.large/plain/teardown | 288.2 µs | 427.8 µs | +39.5% |
| spatial-scene.medium/compose/burst | 11.02 ms | 14.84 ms | -23.8% |
| spatial-scene.medium/compose/cold | 1.12 ms | 1.93 ms | -20.7% |
| spatial-scene.medium/compose/counts | 25.34 ms | 25.34 ms | -29.5% |
| spatial-scene.medium/compose/settle | 1.6 µs | 1.9 µs | +25.9% |
| spatial-scene.medium/compose/steady | 7.32 ms | 8.57 ms | -29.6% |
| spatial-scene.medium/compose/teardown | 291.2 µs | 346.5 µs | -28.4% |
| spatial-scene.medium/memory/mounted | 741 KiB | 741 KiB | +0.0% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.medium/plain/burst | 4.62 ms | 7.14 ms | -9.3% |
| spatial-scene.medium/plain/cold | 420.7 µs | 814.8 µs | -4.4% |
| spatial-scene.medium/plain/settle | 1.2 µs | 1.8 µs | +41.1% |
| spatial-scene.medium/plain/steady | 7.34 ms | 9.35 ms | -22.3% |
| spatial-scene.medium/plain/teardown | 109.3 µs | 134.6 µs | -6.8% |
| status-panel/compose | 317.1 µs | 356.0 µs | -9.4% |
| status-panel/memory/mounted | 43 KiB | 43 KiB | -27.1% |
| status-panel/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| status-panel/plain | 56.5 µs | 246.2 µs | -20.6% |
| unwind/compose | 3.68 ms | 7.34 ms | -24.0% |
| unwind/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| unwind/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| unwind/plain | 2.61 ms | 3.03 ms | -33.3% |
| update-batched/compose | 1.65 ms | 1.74 ms | -29.6% |
| update-batched/memory/mounted | 2009 KiB | 2009 KiB | +0.0% |
| update-batched/memory/teardown | 1 KiB | 1 KiB | — |
| update-batched/plain | 687.4 µs | 714.0 µs | -32.3% |
| update-fanout/compose | 980.0 µs | 1.01 ms | -46.2% |
| update-fanout/memory/mounted | 1982 KiB | 1982 KiB | -0.4% |
| update-fanout/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| update-fanout/plain | 565.3 µs | 601.5 µs | -44.6% |
| update-leaf/compose | 26.9 µs | 33.0 µs | -11.2% |
| update-leaf/memory/mounted | 3027 KiB | 3027 KiB | +0.3% |
| update-leaf/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| update-leaf/plain | 12.5 µs | 13.6 µs | -16.4% |
| update-repeated/compose | 218.4 µs | 230.5 µs | -15.8% |
| update-repeated/memory/mounted | 16 KiB | 16 KiB | -5.9% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | — |
| update-repeated/plain | 32.2 µs | 41.7 µs | -25.8% |
| virtual-filtered-list.extreme/compose/burst | 548.26 ms | 582.18 ms | -28.9% |
| virtual-filtered-list.extreme/compose/cold | 327.08 ms | 345.63 ms | -31.1% |
| virtual-filtered-list.extreme/compose/counts | 876.02 ms | 876.02 ms | -31.8% |
| virtual-filtered-list.extreme/compose/settle | 2.3 µs | 2.5 µs | +21.6% |
| virtual-filtered-list.extreme/compose/steady | 8.02 ms | 16.32 ms | -35.9% |
| virtual-filtered-list.extreme/compose/teardown | 514.3 µs | 597.8 µs | -20.1% |
| virtual-filtered-list.extreme/memory/mounted | 29148 KiB | 29148 KiB | +0.2% |
| virtual-filtered-list.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| virtual-filtered-list.extreme/plain/burst | 504.00 ms | 516.32 ms | -31.8% |
| virtual-filtered-list.extreme/plain/cold | 315.49 ms | 322.61 ms | -33.1% |
| virtual-filtered-list.extreme/plain/settle | 2.2 µs | 2.5 µs | +17.3% |
| virtual-filtered-list.extreme/plain/steady | 8.09 ms | 13.72 ms | -23.4% |
| virtual-filtered-list.extreme/plain/teardown | 191.1 µs | 514.3 µs | +4.4% |
| virtual-filtered-list.large/compose/burst | 92.29 ms | 100.00 ms | +6.7% |
| virtual-filtered-list.large/compose/cold | 52.37 ms | 57.99 ms | +3.7% |
| virtual-filtered-list.large/compose/counts | 155.48 ms | 155.48 ms | +2.5% |
| virtual-filtered-list.large/compose/settle | 2.2 µs | 3.1 µs | +30.5% |
| virtual-filtered-list.large/compose/steady | 7.40 ms | 10.87 ms | -7.6% |
| virtual-filtered-list.large/compose/teardown | 288.1 µs | 364.3 µs | +6.0% |
| virtual-filtered-list.large/memory/mounted | 6532 KiB | 6532 KiB | +0.1% |
| virtual-filtered-list.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| virtual-filtered-list.large/plain/burst | 75.67 ms | 82.93 ms | +0.2% |
| virtual-filtered-list.large/plain/cold | 45.29 ms | 52.65 ms | -4.7% |
| virtual-filtered-list.large/plain/settle | 2.1 µs | 2.7 µs | +29.0% |
| virtual-filtered-list.large/plain/steady | 4.98 ms | 6.28 ms | -2.5% |
| virtual-filtered-list.large/plain/teardown | 79.3 µs | 864.7 µs | -8.2% |
| virtual-filtered-list.medium/compose/burst | 17.19 ms | 19.67 ms | +3.7% |
| virtual-filtered-list.medium/compose/cold | 8.27 ms | 9.95 ms | +2.6% |
| virtual-filtered-list.medium/compose/counts | 41.35 ms | 41.35 ms | +8.0% |
| virtual-filtered-list.medium/compose/settle | 0.8 µs | 0.9 µs | -3.5% |
| virtual-filtered-list.medium/compose/steady | 7.39 ms | 11.71 ms | +16.9% |
| virtual-filtered-list.medium/compose/teardown | 151.0 µs | 214.0 µs | -6.0% |
| virtual-filtered-list.medium/memory/mounted | 1650 KiB | 1650 KiB | +0.1% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | — |
| virtual-filtered-list.medium/plain/burst | 13.57 ms | 14.99 ms | +6.9% |
| virtual-filtered-list.medium/plain/cold | 8.07 ms | 8.71 ms | +10.1% |
| virtual-filtered-list.medium/plain/settle | 1.0 µs | 1.4 µs | +7.8% |
| virtual-filtered-list.medium/plain/steady | 4.62 ms | 6.46 ms | +20.3% |
| virtual-filtered-list.medium/plain/teardown | 50.3 µs | 77.8 µs | +18.3% |

## Trends over the last 7 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 7
    line [5309.1, 3930.7, 2825.2, 2889.8, 5398.3, 5340.9, 2889.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [3258.4, 4532.7, 4595.4, 4462.2, 6154.1, 4583.6, 3610.5]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [6300.8, 6879.1, 5534.5, 7403.3, 9660.9, 8303.3, 8269.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [39322.4, 39055.0, 40096.3, 42568.6, 58481.7, 42099.3, 45164.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.5, 0.9, 0.9, 0.7, 0.8, 0.8, 0.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [12225.0, 13538.2, 13764.1, 13756.1, 20383.8, 14067.6, 13407.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1139.8, 1618.4, 1664.9, 1790.5, 2328.2, 1806.3, 2459.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [2531.8, 1775.5, 1773.1, 3204.3, 1765.5, 1761.2, 1748.9]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [3507.7, 3820.0, 4369.6, 5967.2, 3478.5, 3610.3, 3596.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [42614.6, 29082.1, 30741.2, 53890.6, 27973.1, 29279.3, 29768.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.6, 0.7, 0.8, 0.8, 0.5, 0.5, 1.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [15652.8, 10726.8, 10772.6, 20843.1, 10657.6, 10766.2, 10171.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [907.6, 734.1, 840.2, 1241.4, 892.9, 759.3, 1221.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [855.0, 1082.2, 597.2, 599.4, 503.3, 1125.6, 870.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [2012.2, 1484.5, 980.0, 1275.9, 1128.4, 1745.1, 1403.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [17411.7, 20674.8, 11676.3, 11807.6, 10119.4, 20374.7, 16265.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.0, 0.6, 0.5, 0.4, 0.3, 0.7, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [5968.8, 7851.1, 4546.6, 4426.5, 3752.4, 7943.2, 5837.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [486.5, 349.8, 220.2, 217.4, 312.8, 420.7, 407.1]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 7
    line [2500.0, 2445.7, 2552.2, 2584.1, 4410.4, 2442.2, 3214.0]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 7
    line [625.7, 593.2, 553.0, 541.3, 741.3, 552.9, 662.3]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 7
    line [6577.0, 7311.7, 7794.2, 5376.9, 5041.7, 7658.2, 5213.0]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 7
    line [110736.8, 92567.8, 107819.9, 84935.0, 73265.0, 57387.2, 93681.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [741803.2, 833069.7, 646100.1, 544074.5, 609450.8, 913182.2, 891603.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [448922.9, 495198.1, 366116.4, 319854.6, 380590.7, 540140.9, 523962.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [1261835.8, 1380213.8, 1048610.2, 880494.6, 1098730.0, 1432804.5, 1428603.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.4, 2.2, 3.1, 1.3, 2.4, 2.0, 2.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [12042.9, 16924.0, 9783.0, 8745.2, 8969.9, 16735.5, 12085.9]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1297.7, 1490.0, 1240.3, 1151.5, 1389.2, 1690.5, 1559.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [107366.7, 90474.6, 91154.9, 141199.7, 94850.2, 91957.5, 115254.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [60597.7, 50873.8, 50626.4, 78694.9, 52600.9, 50924.4, 61320.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [187195.8, 155968.0, 159034.9, 245684.3, 163555.2, 155939.9, 188197.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.7, 1.2, 1.7, 1.9, 1.9, 1.3, 2.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [9406.9, 7679.9, 9842.1, 16109.3, 8295.5, 7951.0, 9390.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [494.4, 467.0, 483.7, 648.6, 526.3, 489.5, 688.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [37079.7, 42528.1, 41736.2, 43197.1, 59212.9, 44728.1, 43786.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [20437.5, 22692.4, 22261.8, 23207.3, 32563.6, 23058.3, 23307.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [67948.5, 86389.4, 83366.7, 86380.5, 117779.3, 87554.3, 85865.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.7, 1.2, 1.3, 1.7, 1.5, 1.7, 2.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [6830.0, 9426.0, 8612.6, 9083.6, 10443.2, 8751.1, 8701.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [189.7, 227.9, 241.1, 261.6, 322.1, 251.5, 272.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [15859.4, 11369.8, 11380.2, 10023.3, 13591.9, 15861.7, 10279.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [617.0, 395.0, 402.7, 337.7, 481.3, 529.5, 348.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [19888.8, 17984.6, 15943.5, 16606.2, 21599.4, 22249.6, 15134.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.8, 0.7, 1.1, 0.8, 0.6, 0.7, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [1031.3, 809.0, 611.3, 626.9, 1000.3, 1037.7, 615.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [534.2, 427.7, 383.1, 382.9, 503.3, 532.2, 350.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [5969.8, 4400.4, 4461.2, 8933.1, 5521.3, 5107.6, 5579.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [267.1, 244.0, 228.0, 361.3, 302.1, 226.9, 297.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [11158.1, 7452.1, 8912.4, 14389.0, 9160.6, 8319.2, 8571.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.6, 0.9, 0.9, 0.9, 0.8, 0.8, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [832.7, 605.9, 629.7, 1003.8, 632.3, 619.4, 561.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [214.7, 181.6, 184.6, 323.0, 213.7, 196.3, 201.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [2465.9, 3169.8, 1842.2, 2099.2, 1900.7, 2866.6, 2383.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [205.7, 227.7, 167.8, 169.0, 155.6, 230.9, 250.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [4367.6, 5450.8, 3653.4, 4617.8, 4004.6, 7072.1, 5991.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.6, 0.6, 1.0, 0.7, 0.4, 0.6, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [836.2, 1000.5, 638.5, 626.6, 527.0, 1020.5, 814.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [102.9, 118.0, 89.7, 94.8, 76.9, 120.6, 108.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [54152.9, 38892.5, 45185.3, 47142.3, 44867.9, 31397.6, 39200.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [36900.6, 31896.7, 31671.4, 40341.1, 25078.3, 18439.5, 21339.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [231825.1, 148883.4, 168242.3, 204527.4, 174981.4, 122423.0, 160334.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.6, 1.8, 1.6, 1.8, 1.0, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [65539.5, 39402.9, 49010.2, 49698.6, 47417.8, 36267.6, 42756.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1840.1, 1039.8, 1397.4, 1330.3, 1197.5, 925.1, 1010.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [8829.0, 11203.0, 9607.5, 10546.9, 14139.4, 10773.1, 14727.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [7156.8, 6599.3, 7889.1, 7969.4, 10691.0, 8874.9, 9243.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [32372.8, 41535.4, 40845.1, 44895.3, 62387.0, 46987.1, 62155.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.8, 1.2, 1.1, 1.2, 1.1, 1.2, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [8861.5, 12010.3, 11616.5, 12986.4, 17159.6, 13330.2, 15768.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [249.7, 298.8, 297.1, 322.5, 398.0, 312.6, 516.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [6648.1, 8948.4, 5421.7, 4786.0, 6755.3, 8499.6, 6643.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4388.3, 7160.6, 5002.4, 3189.6, 3711.4, 5687.6, 5488.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [27526.7, 39401.4, 30670.0, 27233.4, 26786.3, 45576.4, 34871.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.1, 1.1, 1.0, 0.8, 1.6, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [6512.3, 8710.6, 5612.2, 4949.7, 5137.2, 9536.1, 7468.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [186.7, 261.4, 188.8, 150.9, 191.4, 293.9, 244.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [32152.0, 32352.8, 30723.8, 34186.0, 43302.2, 34715.8, 37871.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [18926.3, 18025.8, 18617.9, 20286.8, 31043.0, 23756.6, 27619.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [235510.7, 220474.6, 233726.3, 263457.0, 302463.8, 260502.7, 297022.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.7, 1.9, 1.4, 2.0, 1.6, 1.9, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [110593.1, 123523.4, 120306.0, 135736.9, 141865.3, 133452.1, 126370.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [840.0, 950.1, 941.4, 1010.6, 1164.9, 1037.5, 1322.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [19771.0, 13105.3, 15625.6, 18647.1, 14850.5, 10093.8, 11044.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [11531.2, 11559.5, 10430.0, 11043.5, 11084.3, 7482.6, 7032.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [138481.5, 95590.1, 110374.4, 118134.7, 106454.0, 77108.3, 85361.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.8, 2.0, 1.3, 1.3, 1.6, 0.9, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [63489.7, 42617.3, 48311.1, 53591.3, 50617.4, 35360.4, 37367.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [598.3, 385.9, 475.5, 479.2, 436.2, 305.4, 320.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [7274.4, 5968.9, 5774.0, 9975.6, 6488.2, 5928.9, 8448.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4498.9, 3389.8, 3180.7, 7014.3, 3477.8, 3294.9, 4997.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [47630.5, 43461.1, 42686.5, 71245.1, 50559.2, 48359.3, 52657.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 1.1, 1.0, 1.4, 1.1, 0.9, 1.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [19165.7, 17078.7, 16195.7, 24764.9, 16821.1, 16917.1, 18024.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [227.6, 185.0, 192.4, 323.1, 207.1, 192.1, 232.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [47282.1, 39873.7, 41379.4, 55880.8, 44932.0, 41077.9, 54022.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [30851.5, 17725.6, 23982.8, 38074.2, 28499.3, 25924.0, 21550.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [217514.2, 163017.7, 181183.2, 254528.0, 190586.6, 167744.9, 198406.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.2, 1.5, 1.9, 1.7, 2.2, 1.3, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [72057.9, 67266.9, 73735.7, 90642.7, 79375.2, 72383.9, 83532.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1221.8, 1013.4, 1116.9, 1484.1, 1312.3, 1086.1, 1512.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [14497.1, 15063.9, 12724.1, 10633.5, 10739.4, 17596.1, 14340.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [10648.3, 12250.2, 7900.3, 7148.0, 8213.0, 13118.5, 9569.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [82788.8, 102189.2, 68158.2, 69677.4, 64984.2, 104550.3, 82843.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.0, 1.8, 1.6, 1.1, 1.4, 1.6, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [26448.7, 31174.5, 24215.6, 21323.6, 17910.0, 34109.7, 27687.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [413.7, 438.2, 354.6, 313.6, 266.8, 482.9, 445.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [4432.0, 6096.5, 5293.2, 6583.9, 8528.7, 6546.9, 7073.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [3171.3, 3527.2, 3206.4, 3590.1, 5190.5, 3758.8, 3852.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [20153.5, 29228.1, 29605.3, 32019.2, 38802.6, 28663.0, 34928.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.8, 1.0, 1.0, 1.0, 1.0, 0.9, 2.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [7376.7, 8990.8, 9108.4, 9358.4, 12963.4, 9426.3, 11610.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [130.3, 162.1, 174.1, 173.5, 222.6, 175.0, 246.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [15580.6, 20270.6, 15467.3, 19165.8, 8471.7, 16199.7, 13568.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [92065.5, 96593.1, 115131.3, 105560.3, 74542.3, 113119.3, 86302.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [314246.7, 304359.4, 353318.6, 319106.2, 194686.2, 354101.7, 280553.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.0, 2.3, 1.7, 2.1, 1.3, 1.5, 1.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [85114.5, 86145.4, 83442.4, 94815.6, 49461.7, 91811.7, 78353.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [57234.6, 57364.2, 50976.0, 62707.2, 35919.0, 51968.9, 50848.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [7439.6, 7781.5, 7894.2, 9254.7, 8970.8, 7855.9, 6167.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [33029.2, 29556.5, 30212.6, 42716.2, 31301.9, 28162.7, 34370.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [135531.8, 117804.6, 122729.5, 163778.0, 123227.4, 108135.4, 124291.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.5, 1.2, 1.3, 1.5, 1.7, 1.0, 1.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [37117.6, 34009.4, 34700.5, 55052.8, 41657.6, 33780.0, 40048.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [13188.6, 11168.8, 11285.8, 16826.3, 15888.8, 11180.9, 18027.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [5859.2, 7296.3, 6313.2, 4939.8, 4089.3, 7812.0, 6225.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [17188.8, 17946.9, 13707.8, 14936.3, 11112.2, 20291.1, 16595.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [79142.3, 97523.6, 66630.0, 57667.6, 58025.5, 106518.8, 93159.0]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.6, 1.3, 1.8, 0.8, 1.4, 1.5, 1.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [29631.9, 38628.0, 27959.1, 23687.4, 20137.8, 39301.9, 31713.0]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [7159.0, 7520.6, 6676.9, 5181.7, 5629.0, 8436.2, 9188.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [50373.1, 56168.2, 57526.7, 66727.8, 69085.1, 66585.1, 85309.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [20514.4, 18001.8, 19193.5, 23563.8, 25579.5, 19670.6, 22670.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [150804.7, 166373.4, 166312.3, 187719.1, 228405.5, 176733.0, 200030.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.7, 1.7, 2.1, 2.3, 1.7, 2.0, 2.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [27089.9, 42399.3, 38830.1, 46886.1, 50463.2, 37422.2, 41140.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [9680.6, 10738.5, 10642.6, 12567.8, 11561.9, 11354.7, 13822.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [17769.5, 20721.5, 20183.6, 22353.4, 27897.1, 22804.4, 24677.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [6322.1, 7554.1, 7115.6, 8742.3, 9900.9, 8157.4, 8183.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [46158.2, 72940.6, 74148.4, 57040.0, 79910.6, 59110.5, 60345.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.1, 1.4, 1.5, 1.3, 1.4, 1.5, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [8837.0, 11942.8, 12587.5, 12290.6, 15139.3, 12525.1, 12101.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2067.3, 2443.3, 2359.5, 2481.6, 2791.3, 2579.3, 3213.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [14073.0, 11126.3, 13590.7, 13781.9, 11842.3, 8799.5, 9047.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [6365.9, 4274.1, 5561.2, 6735.2, 4634.0, 3117.8, 4558.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [43165.9, 27743.2, 37889.8, 36914.5, 35217.7, 24067.7, 24211.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.1, 1.0, 0.8, 1.4, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [8343.0, 6289.1, 7630.6, 8039.6, 7880.4, 5464.4, 6776.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1354.1, 1018.9, 1101.2, 1135.0, 1067.4, 802.6, 864.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [172645.3, 110678.3, 133676.5, 133898.9, 133005.6, 87490.4, 106606.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [29472.4, 31457.8, 32170.1, 29102.3, 24601.6, 21981.7, 24803.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [436124.2, 329656.0, 369693.5, 372379.9, 360205.2, 262792.3, 344746.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.6, 2.1, 1.8, 1.8, 1.9, 1.5, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [153499.9, 94572.1, 122687.3, 122361.2, 121512.8, 96804.8, 114095.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [15300.6, 11756.0, 13180.0, 12944.1, 13842.6, 10301.6, 11774.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [27012.3, 37780.6, 34417.8, 38416.6, 44700.9, 39482.8, 43806.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [6346.2, 7629.0, 7444.6, 7763.2, 10019.4, 7591.3, 10321.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [76461.3, 95000.5, 96401.6, 101752.9, 136800.4, 107366.8, 124304.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.4, 1.5, 1.5, 1.8, 1.7, 1.9, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [24619.0, 33180.5, 35598.7, 35746.8, 46683.0, 34323.9, 40092.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2513.6, 2848.3, 2749.4, 2850.3, 2967.5, 3142.5, 3702.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [19371.1, 21235.8, 19321.5, 20690.8, 11139.6, 21476.9, 15735.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4788.9, 4801.1, 5434.9, 4501.5, 3229.9, 5794.3, 5132.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [60064.8, 68514.5, 75731.2, 62459.5, 33088.4, 81553.8, 57821.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.8, 1.6, 1.2, 2.1, 0.6, 1.4, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [16543.8, 19316.0, 21200.4, 17984.8, 10385.3, 20880.1, 17588.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1354.8, 1114.5, 1199.5, 1235.1, 663.8, 1323.0, 1221.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [24998.5, 21857.9, 22023.1, 34306.4, 26622.3, 22974.2, 30166.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [21655.9, 15455.1, 17076.8, 26338.4, 17532.4, 16650.0, 18539.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [91880.3, 75132.1, 77791.4, 113796.1, 83319.1, 81912.8, 102474.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.8, 1.5, 1.5, 1.8, 1.6, 1.2, 2.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [2635.3, 2111.4, 2184.9, 3429.3, 2606.9, 2371.0, 2986.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [11502.9, 9802.1, 10003.8, 14180.1, 11279.0, 10227.4, 12433.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [11400.3, 9328.7, 10035.4, 14058.0, 10630.0, 9791.3, 9716.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [8946.3, 7253.0, 7720.8, 13055.3, 7233.9, 7512.1, 9222.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [36052.9, 29772.9, 29928.4, 45693.8, 31462.3, 30594.5, 33096.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.9, 1.1, 1.3, 1.2, 1.2, 1.0, 1.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [1350.8, 1077.0, 1158.7, 1589.3, 1250.8, 1142.1, 1314.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [3694.4, 3254.3, 3584.7, 4808.5, 3623.3, 3480.1, 3966.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [4961.9, 4190.0, 3395.0, 3904.5, 5168.4, 5283.3, 3776.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4691.8, 3205.8, 2808.0, 2838.9, 5171.8, 5078.1, 3833.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [15850.9, 14071.7, 12183.2, 14437.0, 21245.3, 21733.7, 13100.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.7, 0.7, 1.0, 0.8, 0.6, 0.6, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [766.9, 579.7, 486.5, 517.4, 753.2, 767.4, 511.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1294.3, 1111.9, 1027.4, 1111.8, 1294.4, 1326.7, 1085.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [30156.0, 29602.0, 34049.5, 32478.5, 16138.3, 36963.7, 27462.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [26498.2, 25075.2, 29166.9, 23356.7, 16051.6, 30015.5, 26422.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [113983.9, 107944.6, 141142.8, 97621.7, 69509.1, 137994.0, 123401.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.0, 1.8, 1.6, 2.1, 0.8, 1.6, 1.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [19961.2, 17398.3, 25421.0, 15878.0, 10624.5, 27318.1, 18313.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [12564.4, 13720.0, 13550.5, 13094.5, 7941.2, 14420.5, 12837.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [12993.8, 10954.3, 10755.2, 17126.1, 11310.6, 10747.3, 11483.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [11531.8, 8227.8, 8802.4, 14288.9, 9279.8, 7810.5, 9940.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [55953.0, 42679.6, 42929.6, 79484.1, 47563.5, 45922.7, 53764.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 1.2, 1.3, 1.8, 1.1, 1.1, 2.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [8515.9, 6320.8, 6266.6, 13250.7, 6500.2, 6243.1, 7064.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [4406.1, 3670.3, 3698.0, 5718.8, 4040.8, 3748.7, 4621.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [5559.5, 4755.3, 5611.7, 4907.9, 3010.7, 6546.2, 4983.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4587.1, 4209.3, 5133.0, 3831.0, 2404.4, 5960.1, 4320.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [23151.0, 21534.7, 25536.3, 17586.5, 11426.5, 25108.7, 21051.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.3, 1.1, 0.7, 0.9, 0.4, 1.3, 0.6]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [3863.7, 3730.1, 4877.6, 3268.7, 2299.6, 5158.8, 3475.6]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1452.2, 1423.7, 1499.5, 1334.9, 850.0, 1737.6, 1295.8]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 7
    line [7603.8, 8214.2, 8541.0, 9421.9, 10267.0, 8306.0, 10516.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [4239.5, 5652.2, 5401.4, 5568.3, 7243.3, 5880.9, 5426.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [12201.6, 12637.6, 12208.4, 13622.7, 20001.4, 11831.8, 16659.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [22665.0, 23928.6, 24130.6, 26528.1, 34816.8, 24168.5, 30079.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.8, 1.2, 1.2, 1.1, 1.3, 1.2, 1.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [134.9, 156.6, 147.4, 150.4, 219.9, 171.8, 234.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1523.0, 1981.0, 1839.2, 1954.4, 2499.2, 2269.8, 2703.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [4013.2, 3010.9, 3625.5, 3683.1, 2682.7, 2132.6, 2377.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [9183.5, 6611.0, 7545.9, 7161.2, 6873.3, 4754.1, 5729.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [17436.2, 14392.6, 16070.8, 19555.0, 18091.8, 13449.1, 15692.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.1, 0.8, 0.7, 0.6, 1.0, 0.9, 1.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [256.6, 182.3, 191.4, 193.5, 174.2, 137.1, 153.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1398.8, 959.0, 1053.2, 1079.4, 1094.3, 842.4, 900.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [1351.8, 1028.8, 718.3, 745.1, 1315.9, 1361.2, 737.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [2494.4, 1653.1, 1265.2, 1253.0, 2296.1, 2455.3, 1238.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [4643.4, 4488.3, 3579.6, 3657.6, 5822.8, 5856.9, 3270.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.6, 0.5, 0.6, 0.5, 0.5, 0.5, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [186.2, 158.3, 120.6, 121.0, 187.4, 190.3, 122.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [402.3, 341.1, 268.6, 274.4, 397.9, 399.0, 258.8]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 7
    line [793.1, 714.6, 725.1, 1140.9, 748.7, 703.3, 650.7]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 7
    line [2001.0, 2575.8, 1591.6, 1440.0, 1358.2, 2680.3, 2105.6]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 7
    line [2226.6, 2332.0, 2272.6, 2440.0, 3506.1, 2495.5, 2415.1]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 7
    line [2624.0, 1826.4, 2409.4, 2651.5, 1919.8, 1432.4, 1560.1]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 7
    line [45807.2, 32439.3, 33564.2, 55337.4, 39298.4, 33041.6, 44682.1]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 7
    line [2283.3, 2903.9, 1539.8, 1503.0, 1369.2, 3055.3, 2164.9]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 7
    line [2207.1, 1527.5, 1515.4, 2968.5, 1531.8, 1511.3, 1481.0]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 7
    line [2890.9, 2192.6, 1559.1, 1616.3, 2894.0, 2892.1, 1589.7]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 7
    line [17493.8, 14826.1, 15277.9, 22953.1, 15349.2, 13860.2, 18243.3]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 7
    line [10202.5, 6970.8, 8762.4, 9335.8, 7353.2, 4720.3, 5901.9]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 7
    line [251.6, 208.9, 250.4, 248.1, 203.2, 160.4, 153.2]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 7
    line [11157.0, 6752.9, 6498.6, 5861.3, 11114.8, 11271.2, 5879.6]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 7
    line [1309.1, 1036.5, 1241.6, 1302.5, 1084.6, 854.4, 866.2]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 7
    line [1184.8, 1151.2, 1364.1, 941.9, 688.5, 1402.4, 1128.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [23462.1, 27107.7, 27832.2, 26197.0, 13505.2, 27248.4, 19243.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [8646.0, 11268.1, 11998.9, 8193.3, 5755.6, 10516.1, 9878.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [173314.8, 189758.3, 217468.5, 161706.7, 109322.6, 224142.3, 172399.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.4, 2.4, 1.6, 2.4, 0.9, 1.7, 1.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [70400.8, 72616.1, 88573.3, 64140.9, 46636.2, 93005.2, 69257.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1019.3, 1061.0, 1076.3, 1101.3, 628.0, 1238.8, 987.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [27885.9, 24935.9, 27500.9, 29629.5, 22195.4, 16005.6, 19539.6]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [5491.5, 4515.3, 5313.5, 5883.8, 6219.0, 4848.9, 4122.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [203204.0, 165009.0, 196486.3, 196944.2, 174158.1, 129659.5, 139062.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.8, 1.3, 1.1, 1.4, 1.7, 1.0, 1.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [94418.2, 69019.5, 90228.2, 90289.1, 74934.2, 55376.2, 58155.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1245.3, 1021.0, 1158.7, 1284.0, 993.9, 749.1, 886.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [17594.9, 19195.3, 21149.9, 15727.8, 9574.2, 22044.2, 17367.6]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [3358.0, 3454.0, 3719.1, 4971.1, 1715.6, 4167.7, 3442.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [121139.4, 123927.9, 148763.9, 111114.4, 68227.8, 149688.4, 120195.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 1.9, 1.2, 1.5, 0.5, 1.4, 1.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [51610.0, 54093.7, 67222.8, 45391.0, 33310.8, 68082.5, 51882.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [817.1, 816.7, 889.4, 892.7, 396.1, 995.0, 792.9]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 7
    line [7420.4, 6352.0, 8443.6, 5227.1, 3605.3, 9556.3, 6652.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [120648.0, 106676.5, 93746.0, 152704.6, 107319.1, 125286.1, 98698.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4.5, 4.7, 3.9, 4.8, 4.0, 3.9, 4.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [471065.8, 325182.0, 335080.1, 317619.4, 238640.1, 293954.0, 296401.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.4, 2.2, 2.1, 2.4, 1.7, 1.9, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [173883.9, 198837.5, 197169.9, 176141.0, 120369.7, 184667.7, 190653.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2.4, 2.3, 2.2, 2.3, 2.2, 2.3, 2.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [47742.0, 44568.5, 56047.4, 51371.6, 31062.0, 51939.0, 44359.8]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4.4, 4.2, 3.4, 5.0, 4.0, 3.4, 3.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [133047.6, 117560.2, 118695.0, 114562.9, 89430.4, 135459.6, 108601.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.9, 1.5, 2.4, 1.5, 1.6, 1.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [60508.7, 59375.2, 59684.9, 65271.0, 43670.5, 62612.6, 63079.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2.3, 2.1, 1.8, 2.7, 1.9, 1.8, 2.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [13079.7, 12967.9, 15622.1, 10816.3, 9844.3, 7297.2, 10276.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [3.9, 3.3, 3.0, 3.3, 2.7, 2.0, 2.6]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [41601.7, 34221.7, 41619.1, 37420.8, 36896.2, 26188.3, 38151.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.9, 1.4, 1.1, 1.1, 1.2, 0.8, 1.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [25697.9, 14219.8, 18890.0, 23217.4, 20083.0, 12182.2, 14931.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.4, 1.1, 1.3, 1.2, 0.9, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [102628.5, 85180.6, 81629.4, 140739.4, 106886.3, 94110.1, 116426.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [9488.7, 6726.8, 10757.8, 12077.7, 10604.2, 11133.1, 7768.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [200550.8, 180814.3, 164834.8, 286106.9, 179156.6, 161218.7, 204597.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.5, 1.3, 1.5, 1.5, 1.8, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [44072.2, 36388.5, 40088.4, 57554.4, 38612.3, 41867.6, 36226.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2878.1, 2756.5, 2964.0, 5051.2, 4118.4, 4008.9, 4161.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [39252.1, 26988.1, 35414.2, 39659.3, 31510.1, 22175.4, 26815.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [3473.1, 2596.8, 3258.6, 3516.4, 4370.5, 2032.2, 2263.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [80467.3, 57165.5, 73986.9, 74720.3, 66495.2, 45233.6, 50163.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.6, 1.1, 0.9, 1.3, 1.4, 0.9, 0.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [20767.6, 13962.4, 19474.5, 19492.3, 17441.8, 13251.5, 13531.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [928.2, 680.1, 891.5, 1067.4, 830.0, 582.8, 620.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [10647.5, 13235.2, 8908.7, 8081.1, 8692.2, 14471.5, 11021.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [1130.3, 1348.3, 898.2, 804.7, 899.4, 1415.7, 1122.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [27366.3, 36150.4, 25133.2, 23823.8, 21533.8, 35944.7, 25335.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.5, 1.1, 1.2, 0.8, 1.0, 1.2, 1.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [7448.8, 10234.8, 6487.2, 6417.6, 5541.0, 10403.0, 7321.9]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [291.6, 322.2, 231.8, 212.3, 222.5, 406.5, 291.2]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 7
    line [415.1, 350.4, 352.5, 597.7, 371.7, 349.9, 317.1]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 7
    line [3620.9, 4338.4, 4640.8, 2656.9, 1976.9, 4848.1, 3683.3]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 7
    line [1686.4, 1638.8, 2317.7, 1299.2, 1015.4, 2348.3, 1653.1]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 7
    line [1803.6, 1229.0, 934.3, 972.0, 1856.8, 1820.7, 980.0]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 7
    line [22.6, 30.2, 30.7, 29.4, 37.2, 30.3, 26.9]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 7
    line [221.9, 228.0, 259.8, 179.1, 141.0, 259.5, 218.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [724842.7, 632002.3, 584169.5, 555454.3, 771090.6, 770625.3, 548262.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [446844.8, 381898.4, 341546.6, 324406.5, 461319.6, 474785.2, 327075.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [1192075.0, 1035528.5, 933528.3, 876601.4, 1274072.0, 1284084.0, 876023.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.0, 2.4, 3.4, 2.1, 1.7, 1.9, 2.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [12791.7, 9114.9, 8878.9, 9617.6, 14439.6, 12513.5, 8021.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [645.1, 534.3, 573.6, 479.2, 615.5, 644.0, 514.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [74141.3, 87476.1, 84161.5, 89554.3, 119433.3, 86457.6, 92287.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [45256.4, 50046.8, 49322.3, 50108.7, 71688.0, 50499.9, 52367.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [131246.7, 150494.7, 148912.6, 153193.6, 216462.7, 151653.4, 155476.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.1, 1.7, 1.6, 1.7, 1.7, 1.7, 2.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [6298.8, 8037.8, 8243.5, 7799.5, 13207.4, 8005.1, 7400.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [212.0, 247.3, 265.7, 281.3, 333.0, 271.9, 288.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [28196.6, 22145.1, 24177.6, 24074.5, 21318.8, 16577.7, 17188.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [13119.1, 10001.6, 12045.1, 12819.1, 10194.5, 8062.6, 8268.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [62105.4, 44490.1, 53915.7, 58410.4, 49720.1, 38295.3, 41351.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.0, 1.1, 0.7, 1.0, 1.3, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [12840.1, 8042.8, 11595.4, 11447.1, 8752.3, 6323.6, 7390.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [286.6, 190.4, 223.4, 234.4, 190.6, 160.6, 151.0]
```
