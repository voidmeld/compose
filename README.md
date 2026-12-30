# Compose performance

Latest: `e4e8855cde2b8915b84d36f4ce8bcede9a08bbee` on 2026-12-30T120839Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 3.36 ms | 3.38 ms | +48.9% |
| animate-many/memory/mounted | 1590 KiB | 1590 KiB | -0.5% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 1.18 ms | 1.25 ms | +43.7% |
| animated-navigation.extreme/compose/burst | 4.38 ms | 4.68 ms | +4.5% |
| animated-navigation.extreme/compose/cold | 8.52 ms | 11.81 ms | +35.4% |
| animated-navigation.extreme/compose/counts | 58.15 ms | 58.15 ms | +19.3% |
| animated-navigation.extreme/compose/settle | 0.8 µs | 1.5 µs | +19.0% |
| animated-navigation.extreme/compose/steady | 16.62 ms | 17.18 ms | +13.0% |
| animated-navigation.extreme/compose/teardown | 2.17 ms | 3.03 ms | +22.1% |
| animated-navigation.extreme/memory/mounted | 5010 KiB | 5010 KiB | -0.2% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.extreme/plain/burst | 867.9 µs | 963.2 µs | +8.2% |
| animated-navigation.extreme/plain/cold | 3.48 ms | 6.91 ms | +53.6% |
| animated-navigation.extreme/plain/settle | 0.7 µs | 1.1 µs | +37.6% |
| animated-navigation.extreme/plain/steady | 11.66 ms | 12.16 ms | +6.4% |
| animated-navigation.extreme/plain/teardown | 1.50 ms | 2.14 ms | +59.8% |
| animated-navigation.large/compose/burst | 1.80 ms | 1.85 ms | -21.5% |
| animated-navigation.large/compose/cold | 3.80 ms | 5.59 ms | -0.4% |
| animated-navigation.large/compose/counts | 34.54 ms | 34.54 ms | -13.2% |
| animated-navigation.large/compose/settle | 0.8 µs | 1.1 µs | +22.2% |
| animated-navigation.large/compose/steady | 12.01 ms | 13.04 ms | -10.5% |
| animated-navigation.large/compose/teardown | 1.10 ms | 1.50 ms | +2.6% |
| animated-navigation.large/memory/mounted | 2505 KiB | 2505 KiB | +0.0% |
| animated-navigation.large/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.large/plain/burst | 415.1 µs | 444.4 µs | -3.0% |
| animated-navigation.large/plain/cold | 1.00 ms | 2.79 ms | -42.3% |
| animated-navigation.large/plain/settle | 0.5 µs | 0.6 µs | +5.1% |
| animated-navigation.large/plain/steady | 5.55 ms | 5.68 ms | -2.2% |
| animated-navigation.large/plain/teardown | 445.5 µs | 810.5 µs | -11.7% |
| animated-navigation.medium/compose/burst | 677.7 µs | 729.6 µs | +42.2% |
| animated-navigation.medium/compose/cold | 965.4 µs | 1.81 ms | +3.0% |
| animated-navigation.medium/compose/counts | 15.82 ms | 15.82 ms | +43.0% |
| animated-navigation.medium/compose/settle | 0.4 µs | 0.5 µs | -4.3% |
| animated-navigation.medium/compose/steady | 5.01 ms | 5.19 ms | +42.3% |
| animated-navigation.medium/compose/teardown | 265.5 µs | 363.5 µs | -13.8% |
| animated-navigation.medium/memory/mounted | 821 KiB | 821 KiB | -0.8% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.medium/plain/burst | 147.9 µs | 198.6 µs | +34.0% |
| animated-navigation.medium/plain/cold | 293.4 µs | 1.10 ms | +7.2% |
| animated-navigation.medium/plain/settle | 0.3 µs | 0.4 µs | -17.4% |
| animated-navigation.medium/plain/steady | 1.82 ms | 1.85 ms | +35.5% |
| animated-navigation.medium/plain/teardown | 113.9 µs | 326.3 µs | +0.0% |
| branch-swap/compose | 2.27 ms | 5.84 ms | -17.9% |
| branch-swap/memory/mounted | 16 KiB | 16 KiB | -5.9% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| branch-swap/plain | 1.70 ms | 3.85 ms | -12.4% |
| cold-mount-100/compose | 295.3 µs | 562.0 µs | -10.6% |
| cold-mount-100/memory/mounted | 1887 KiB | 1887 KiB | +0.0% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 414.7 µs | 798.6 µs | -2.9% |
| cold-mount-1000/compose | 4.90 ms | 7.30 ms | +55.3% |
| cold-mount-1000/memory/mounted | 18525 KiB | 18525 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-1000/plain | 3.57 ms | 4.51 ms | +49.5% |
| cold-mount-10000/compose | 43.93 ms | 60.80 ms | -50.7% |
| cold-mount-10000/memory/mounted | 189992 KiB | 189992 KiB | -0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-10000/plain | 43.17 ms | 47.56 ms | -49.9% |
| data-grid.extreme/compose/burst | 717.22 ms | 733.93 ms | +50.2% |
| data-grid.extreme/compose/cold | 406.42 ms | 431.49 ms | +43.8% |
| data-grid.extreme/compose/counts | 1192.41 ms | 1192.41 ms | +29.6% |
| data-grid.extreme/compose/settle | 1.8 µs | 2.1 µs | -2.8% |
| data-grid.extreme/compose/steady | 11.03 ms | 12.62 ms | +48.2% |
| data-grid.extreme/compose/teardown | 911.1 µs | 1.53 ms | +12.6% |
| data-grid.extreme/memory/mounted | 29594 KiB | 29594 KiB | -0.5% |
| data-grid.extreme/memory/teardown | 9 KiB | 9 KiB | -47.1% |
| data-grid.extreme/plain/burst | 623.42 ms | 635.34 ms | +11.8% |
| data-grid.extreme/plain/cold | 385.13 ms | 406.74 ms | +8.4% |
| data-grid.extreme/plain/settle | 2.1 µs | 2.4 µs | -18.7% |
| data-grid.extreme/plain/steady | 13.61 ms | 16.31 ms | +26.5% |
| data-grid.extreme/plain/teardown | 291.6 µs | 661.5 µs | -46.9% |
| data-grid.large/compose/burst | 119.67 ms | 126.09 ms | -4.5% |
| data-grid.large/compose/cold | 65.13 ms | 68.71 ms | -9.8% |
| data-grid.large/compose/counts | 203.71 ms | 203.71 ms | -8.0% |
| data-grid.large/compose/settle | 1.6 µs | 2.1 µs | +25.9% |
| data-grid.large/compose/steady | 9.27 ms | 14.21 ms | -13.2% |
| data-grid.large/compose/teardown | 452.5 µs | 616.2 µs | -10.8% |
| data-grid.large/memory/mounted | 6679 KiB | 6679 KiB | -0.0% |
| data-grid.large/memory/teardown | 0 KiB | 0 KiB | — |
| data-grid.large/plain/burst | 99.24 ms | 103.22 ms | -9.5% |
| data-grid.large/plain/cold | 60.76 ms | 63.60 ms | -11.2% |
| data-grid.large/plain/settle | 1.8 µs | 2.3 µs | -2.1% |
| data-grid.large/plain/steady | 9.32 ms | 10.51 ms | +8.5% |
| data-grid.large/plain/teardown | 164.3 µs | 324.4 µs | -11.2% |
| data-grid.medium/compose/burst | 49.60 ms | 55.04 ms | -4.7% |
| data-grid.medium/compose/cold | 26.89 ms | 28.85 ms | -6.1% |
| data-grid.medium/compose/counts | 96.85 ms | 96.85 ms | -2.2% |
| data-grid.medium/compose/settle | 1.6 µs | 18.5 µs | +67.2% |
| data-grid.medium/compose/steady | 8.90 ms | 12.18 ms | +4.1% |
| data-grid.medium/compose/teardown | 244.7 µs | 346.8 µs | -2.1% |
| data-grid.medium/memory/mounted | 3460 KiB | 3460 KiB | +0.5% |
| data-grid.medium/memory/teardown | 8 KiB | 8 KiB | — |
| data-grid.medium/plain/burst | 41.02 ms | 43.84 ms | -4.3% |
| data-grid.medium/plain/cold | 25.16 ms | 28.20 ms | -4.7% |
| data-grid.medium/plain/settle | 1.7 µs | 2.5 µs | +83.1% |
| data-grid.medium/plain/steady | 5.06 ms | 7.29 ms | -12.2% |
| data-grid.medium/plain/teardown | 78.7 µs | 143.3 µs | +1.1% |
| dense-dashboard.extreme/compose/burst | 9.81 ms | 17.20 ms | +36.2% |
| dense-dashboard.extreme/compose/cold | 400.4 µs | 1.74 ms | +38.4% |
| dense-dashboard.extreme/compose/counts | 17.50 ms | 17.50 ms | +70.0% |
| dense-dashboard.extreme/compose/settle | 1.1 µs | 1.5 µs | +140.6% |
| dense-dashboard.extreme/compose/steady | 718.8 µs | 847.4 µs | +46.4% |
| dense-dashboard.extreme/compose/teardown | 454.0 µs | 784.3 µs | +72.6% |
| dense-dashboard.extreme/memory/mounted | 1044 KiB | 1044 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| dense-dashboard.extreme/plain/burst | 3.97 ms | 7.85 ms | +38.6% |
| dense-dashboard.extreme/plain/cold | 134.6 µs | 643.1 µs | +55.7% |
| dense-dashboard.extreme/plain/settle | 0.5 µs | 0.7 µs | +38.4% |
| dense-dashboard.extreme/plain/steady | 102.2 µs | 119.5 µs | +46.0% |
| dense-dashboard.extreme/plain/teardown | 155.1 µs | 344.5 µs | +51.6% |
| dense-dashboard.large/compose/burst | 6.05 ms | 9.25 ms | +1.3% |
| dense-dashboard.large/compose/cold | 267.2 µs | 669.8 µs | +3.1% |
| dense-dashboard.large/compose/counts | 11.92 ms | 11.92 ms | -7.8% |
| dense-dashboard.large/compose/settle | 0.7 µs | 1.1 µs | +7.7% |
| dense-dashboard.large/compose/steady | 674.5 µs | 788.1 µs | -7.9% |
| dense-dashboard.large/compose/teardown | 213.4 µs | 362.9 µs | -0.9% |
| dense-dashboard.large/memory/mounted | 559 KiB | 559 KiB | +1.3% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.large/plain/burst | 2.03 ms | 3.42 ms | +25.6% |
| dense-dashboard.large/plain/cold | 78.7 µs | 247.2 µs | -14.4% |
| dense-dashboard.large/plain/settle | 0.8 µs | 1.0 µs | +23.0% |
| dense-dashboard.large/plain/steady | 101.0 µs | 107.9 µs | -10.3% |
| dense-dashboard.large/plain/teardown | 83.2 µs | 114.0 µs | -8.6% |
| dense-dashboard.medium/compose/burst | 2.00 ms | 3.12 ms | +4.3% |
| dense-dashboard.medium/compose/cold | 139.7 µs | 318.2 µs | +14.8% |
| dense-dashboard.medium/compose/counts | 4.86 ms | 4.86 ms | +13.1% |
| dense-dashboard.medium/compose/settle | 0.5 µs | 0.5 µs | +6.6% |
| dense-dashboard.medium/compose/steady | 700.3 µs | 737.8 µs | +41.9% |
| dense-dashboard.medium/compose/teardown | 98.3 µs | 130.4 µs | +20.6% |
| dense-dashboard.medium/memory/mounted | 268 KiB | 268 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 579.9 µs | 1.83 ms | -35.0% |
| dense-dashboard.medium/plain/cold | 50.9 µs | 155.7 µs | +5.8% |
| dense-dashboard.medium/plain/settle | 0.3 µs | 0.5 µs | -2.6% |
| dense-dashboard.medium/plain/steady | 101.7 µs | 116.4 µs | +49.7% |
| dense-dashboard.medium/plain/teardown | 34.9 µs | 69.9 µs | +9.9% |
| entities-identity-churn-10.extreme/compose/burst | 31.60 ms | 42.79 ms | -7.3% |
| entities-identity-churn-10.extreme/compose/cold | 16.23 ms | 26.22 ms | -21.7% |
| entities-identity-churn-10.extreme/compose/counts | 119.51 ms | 119.51 ms | -14.1% |
| entities-identity-churn-10.extreme/compose/settle | 1.1 µs | 1.2 µs | -10.8% |
| entities-identity-churn-10.extreme/compose/steady | 36.08 ms | 39.17 ms | +10.2% |
| entities-identity-churn-10.extreme/compose/teardown | 916.8 µs | 1.71 ms | +4.6% |
| entities-identity-churn-10.extreme/memory/mounted | 2288 KiB | 2288 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 8.01 ms | 12.64 ms | -24.0% |
| entities-identity-churn-10.extreme/plain/cold | 6.31 ms | 11.57 ms | +47.5% |
| entities-identity-churn-10.extreme/plain/settle | 1.1 µs | 1.3 µs | +9.1% |
| entities-identity-churn-10.extreme/plain/steady | 20.67 ms | 25.44 ms | -0.9% |
| entities-identity-churn-10.extreme/plain/teardown | 218.7 µs | 441.4 µs | -12.9% |
| entities-identity-churn-10.large/compose/burst | 11.05 ms | 16.78 ms | +0.1% |
| entities-identity-churn-10.large/compose/cold | 9.74 ms | 14.60 ms | +17.8% |
| entities-identity-churn-10.large/compose/counts | 51.27 ms | 51.27 ms | +8.2% |
| entities-identity-churn-10.large/compose/settle | 1.2 µs | 2.1 µs | +46.1% |
| entities-identity-churn-10.large/compose/steady | 13.17 ms | 17.89 ms | +4.5% |
| entities-identity-churn-10.large/compose/teardown | 350.7 µs | 427.0 µs | +9.5% |
| entities-identity-churn-10.large/memory/mounted | 947 KiB | 947 KiB | +0.7% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.large/plain/burst | 3.18 ms | 5.63 ms | +6.1% |
| entities-identity-churn-10.large/plain/cold | 2.37 ms | 5.55 ms | +60.6% |
| entities-identity-churn-10.large/plain/settle | 1.0 µs | 1.3 µs | +10.8% |
| entities-identity-churn-10.large/plain/steady | 7.66 ms | 9.62 ms | -1.7% |
| entities-identity-churn-10.large/plain/teardown | 88.8 µs | 272.8 µs | -3.1% |
| entities-identity-churn-10.medium/compose/burst | 4.90 ms | 8.44 ms | -1.2% |
| entities-identity-churn-10.medium/compose/cold | 3.58 ms | 8.05 ms | +15.5% |
| entities-identity-churn-10.medium/compose/counts | 24.87 ms | 24.87 ms | +7.9% |
| entities-identity-churn-10.medium/compose/settle | 0.7 µs | 1.1 µs | -41.4% |
| entities-identity-churn-10.medium/compose/steady | 5.59 ms | 7.72 ms | +16.8% |
| entities-identity-churn-10.medium/compose/teardown | 171.6 µs | 306.4 µs | -9.4% |
| entities-identity-churn-10.medium/memory/mounted | 538 KiB | 538 KiB | +1.3% |
| entities-identity-churn-10.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.medium/plain/burst | 1.45 ms | 2.12 ms | +11.9% |
| entities-identity-churn-10.medium/plain/cold | 792.0 µs | 2.76 ms | -25.8% |
| entities-identity-churn-10.medium/plain/settle | 0.5 µs | 0.8 µs | -23.9% |
| entities-identity-churn-10.medium/plain/steady | 3.60 ms | 6.25 ms | +31.8% |
| entities-identity-churn-10.medium/plain/teardown | 44.4 µs | 66.7 µs | -2.8% |
| entities-identity-churn-50.extreme/compose/burst | 34.35 ms | 59.44 ms | +3.0% |
| entities-identity-churn-50.extreme/compose/cold | 24.60 ms | 44.19 ms | +29.1% |
| entities-identity-churn-50.extreme/compose/counts | 283.52 ms | 283.52 ms | +19.4% |
| entities-identity-churn-50.extreme/compose/settle | 1.7 µs | 2.1 µs | +87.7% |
| entities-identity-churn-50.extreme/compose/steady | 120.84 ms | 143.77 ms | +14.2% |
| entities-identity-churn-50.extreme/compose/teardown | 948.8 µs | 1.56 ms | +12.4% |
| entities-identity-churn-50.extreme/memory/mounted | 2287 KiB | 2287 KiB | -0.0% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 11.35 ms | 24.40 ms | +2.7% |
| entities-identity-churn-50.extreme/plain/cold | 5.11 ms | 20.96 ms | -7.1% |
| entities-identity-churn-50.extreme/plain/settle | 2.1 µs | 2.5 µs | +80.6% |
| entities-identity-churn-50.extreme/plain/steady | 44.36 ms | 58.70 ms | -3.4% |
| entities-identity-churn-50.extreme/plain/teardown | 316.6 µs | 515.3 µs | +3.2% |
| entities-identity-churn-50.large/compose/burst | 11.02 ms | 16.34 ms | -17.5% |
| entities-identity-churn-50.large/compose/cold | 6.05 ms | 10.79 ms | -34.5% |
| entities-identity-churn-50.large/compose/counts | 68.79 ms | 68.79 ms | -27.2% |
| entities-identity-churn-50.large/compose/settle | 0.9 µs | 1.3 µs | -48.8% |
| entities-identity-churn-50.large/compose/steady | 34.76 ms | 38.96 ms | -21.8% |
| entities-identity-churn-50.large/compose/teardown | 286.7 µs | 657.0 µs | -30.2% |
| entities-identity-churn-50.large/memory/mounted | 1043 KiB | 1043 KiB | -0.8% |
| entities-identity-churn-50.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-50.large/plain/burst | 2.86 ms | 6.93 ms | -25.7% |
| entities-identity-churn-50.large/plain/cold | 1.50 ms | 2.63 ms | -12.0% |
| entities-identity-churn-50.large/plain/settle | 1.0 µs | 1.1 µs | +15.6% |
| entities-identity-churn-50.large/plain/steady | 12.60 ms | 17.29 ms | -12.0% |
| entities-identity-churn-50.large/plain/teardown | 106.2 µs | 172.6 µs | -11.8% |
| entities-identity-churn-50.medium/compose/burst | 7.30 ms | 9.84 ms | -6.6% |
| entities-identity-churn-50.medium/compose/cold | 4.82 ms | 6.72 ms | -9.8% |
| entities-identity-churn-50.medium/compose/counts | 57.65 ms | 57.65 ms | -2.2% |
| entities-identity-churn-50.medium/compose/settle | 1.3 µs | 1.5 µs | +15.6% |
| entities-identity-churn-50.medium/compose/steady | 21.47 ms | 25.45 ms | +6.6% |
| entities-identity-churn-50.medium/compose/teardown | 257.7 µs | 282.0 µs | +3.5% |
| entities-identity-churn-50.medium/memory/mounted | 628 KiB | 628 KiB | -0.2% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.medium/plain/burst | 2.69 ms | 3.88 ms | +26.6% |
| entities-identity-churn-50.medium/plain/cold | 922.1 µs | 2.85 ms | +2.5% |
| entities-identity-churn-50.medium/plain/settle | 1.1 µs | 1.4 µs | +28.6% |
| entities-identity-churn-50.medium/plain/steady | 7.86 ms | 11.03 ms | -16.1% |
| entities-identity-churn-50.medium/plain/teardown | 67.3 µs | 104.3 µs | +1.0% |
| entities-identity-churn.extreme/compose/burst | 42.58 ms | 58.69 ms | -11.0% |
| entities-identity-churn.extreme/compose/cold | 26.72 ms | 37.90 ms | +28.3% |
| entities-identity-churn.extreme/compose/counts | 227.86 ms | 227.86 ms | +10.4% |
| entities-identity-churn.extreme/compose/settle | 2.0 µs | 2.1 µs | +43.2% |
| entities-identity-churn.extreme/compose/steady | 86.86 ms | 99.62 ms | +5.7% |
| entities-identity-churn.extreme/compose/teardown | 1.38 ms | 2.57 ms | +16.4% |
| entities-identity-churn.extreme/memory/mounted | 2595 KiB | 2595 KiB | +1.2% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.extreme/plain/burst | 14.59 ms | 24.92 ms | +8.0% |
| entities-identity-churn.extreme/plain/cold | 5.49 ms | 12.78 ms | -11.2% |
| entities-identity-churn.extreme/plain/settle | 2.4 µs | 2.8 µs | +53.5% |
| entities-identity-churn.extreme/plain/steady | 41.76 ms | 47.52 ms | -3.6% |
| entities-identity-churn.extreme/plain/teardown | 448.8 µs | 1.19 ms | +23.3% |
| entities-identity-churn.large/compose/burst | 9.71 ms | 12.80 ms | -12.1% |
| entities-identity-churn.large/compose/cold | 10.08 ms | 14.82 ms | +53.2% |
| entities-identity-churn.large/compose/counts | 68.14 ms | 68.14 ms | +3.3% |
| entities-identity-churn.large/compose/settle | 0.9 µs | 1.6 µs | -40.9% |
| entities-identity-churn.large/compose/steady | 21.35 ms | 27.81 ms | +17.5% |
| entities-identity-churn.large/compose/teardown | 341.6 µs | 441.7 µs | +6.0% |
| entities-identity-churn.large/memory/mounted | 926 KiB | 926 KiB | -0.9% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.large/plain/burst | 3.09 ms | 6.07 ms | +5.7% |
| entities-identity-churn.large/plain/cold | 1.73 ms | 5.73 ms | -27.4% |
| entities-identity-churn.large/plain/settle | 0.8 µs | 1.1 µs | -29.4% |
| entities-identity-churn.large/plain/steady | 11.05 ms | 14.43 ms | +15.7% |
| entities-identity-churn.large/plain/teardown | 87.1 µs | 121.8 µs | +16.5% |
| entities-identity-churn.medium/compose/burst | 5.89 ms | 10.41 ms | -0.2% |
| entities-identity-churn.medium/compose/cold | 4.24 ms | 8.72 ms | +21.2% |
| entities-identity-churn.medium/compose/counts | 33.22 ms | 33.22 ms | +1.1% |
| entities-identity-churn.medium/compose/settle | 0.8 µs | 1.3 µs | +7.6% |
| entities-identity-churn.medium/compose/steady | 10.24 ms | 11.82 ms | +2.6% |
| entities-identity-churn.medium/compose/teardown | 191.9 µs | 440.4 µs | +3.3% |
| entities-identity-churn.medium/memory/mounted | 574 KiB | 574 KiB | +0.2% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.medium/plain/burst | 1.80 ms | 3.17 ms | +3.4% |
| entities-identity-churn.medium/plain/cold | 879.2 µs | 3.28 ms | +9.3% |
| entities-identity-churn.medium/plain/settle | 0.6 µs | 1.0 µs | -37.5% |
| entities-identity-churn.medium/plain/steady | 4.94 ms | 7.95 ms | -5.8% |
| entities-identity-churn.medium/plain/teardown | 58.1 µs | 118.2 µs | +8.2% |
| entities-integrated.extreme/compose/burst | 16.55 ms | 20.53 ms | +85.0% |
| entities-integrated.extreme/compose/cold | 85.24 ms | 106.99 ms | +22.2% |
| entities-integrated.extreme/compose/counts | 273.84 ms | 273.84 ms | +45.9% |
| entities-integrated.extreme/compose/settle | 1.9 µs | 2.3 µs | +49.6% |
| entities-integrated.extreme/compose/steady | 75.08 ms | 93.53 ms | +37.2% |
| entities-integrated.extreme/compose/teardown | 41.05 ms | 46.61 ms | +16.2% |
| entities-integrated.extreme/memory/mounted | 36358 KiB | 36358 KiB | -3.5% |
| entities-integrated.extreme/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| entities-integrated.extreme/plain/burst | 5.70 ms | 7.64 ms | +71.9% |
| entities-integrated.extreme/plain/cold | 25.06 ms | 40.76 ms | +25.7% |
| entities-integrated.extreme/plain/settle | 1.6 µs | 14.6 µs | +65.7% |
| entities-integrated.extreme/plain/steady | 21.94 ms | 34.17 ms | +58.7% |
| entities-integrated.extreme/plain/teardown | 10.69 ms | 15.11 ms | +8.9% |
| entities-integrated.large/compose/burst | 8.56 ms | 10.67 ms | -5.6% |
| entities-integrated.large/compose/cold | 38.81 ms | 49.30 ms | +9.9% |
| entities-integrated.large/compose/counts | 127.21 ms | 127.21 ms | +2.6% |
| entities-integrated.large/compose/settle | 1.7 µs | 2.2 µs | +12.3% |
| entities-integrated.large/compose/steady | 43.73 ms | 52.00 ms | -0.1% |
| entities-integrated.large/compose/teardown | 14.61 ms | 16.43 ms | -0.4% |
| entities-integrated.large/memory/mounted | 15503 KiB | 15503 KiB | -0.1% |
| entities-integrated.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.large/plain/burst | 2.41 ms | 4.68 ms | -10.5% |
| entities-integrated.large/plain/cold | 9.34 ms | 11.31 ms | +16.7% |
| entities-integrated.large/plain/settle | 1.3 µs | 1.5 µs | -8.1% |
| entities-integrated.large/plain/steady | 11.38 ms | 15.55 ms | -3.0% |
| entities-integrated.large/plain/teardown | 3.87 ms | 5.09 ms | -2.4% |
| entities-integrated.medium/compose/burst | 5.07 ms | 6.44 ms | +19.8% |
| entities-integrated.medium/compose/cold | 16.99 ms | 26.36 ms | +34.3% |
| entities-integrated.medium/compose/counts | 72.06 ms | 72.06 ms | +32.1% |
| entities-integrated.medium/compose/settle | 1.3 µs | 1.7 µs | -16.0% |
| entities-integrated.medium/compose/steady | 25.89 ms | 32.54 ms | +13.4% |
| entities-integrated.medium/compose/teardown | 6.14 ms | 7.60 ms | -10.1% |
| entities-integrated.medium/memory/mounted | 8378 KiB | 8378 KiB | +0.0% |
| entities-integrated.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.medium/plain/burst | 1.59 ms | 3.79 ms | +20.7% |
| entities-integrated.medium/plain/cold | 5.67 ms | 15.20 ms | +20.0% |
| entities-integrated.medium/plain/settle | 0.7 µs | 1.2 µs | -7.5% |
| entities-integrated.medium/plain/steady | 8.95 ms | 13.13 ms | +35.9% |
| entities-integrated.medium/plain/teardown | 1.97 ms | 3.41 ms | +4.7% |
| entities-relevance-saturated.extreme/compose/burst | 71.29 ms | 96.49 ms | +22.8% |
| entities-relevance-saturated.extreme/compose/cold | 21.66 ms | 52.73 ms | -15.9% |
| entities-relevance-saturated.extreme/compose/counts | 224.71 ms | 224.71 ms | +29.5% |
| entities-relevance-saturated.extreme/compose/settle | 2.0 µs | 2.3 µs | +72.3% |
| entities-relevance-saturated.extreme/compose/steady | 40.89 ms | 67.42 ms | +11.2% |
| entities-relevance-saturated.extreme/compose/teardown | 7.50 ms | 9.85 ms | +46.5% |
| entities-relevance-saturated.extreme/memory/mounted | 11125 KiB | 11125 KiB | -0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 15.34 ms | 21.42 ms | +12.6% |
| entities-relevance-saturated.extreme/plain/cold | 8.28 ms | 22.22 ms | +7.0% |
| entities-relevance-saturated.extreme/plain/settle | 2.2 µs | 2.9 µs | +64.4% |
| entities-relevance-saturated.extreme/plain/steady | 76.89 ms | 100.32 ms | -21.5% |
| entities-relevance-saturated.extreme/plain/teardown | 3.71 ms | 4.80 ms | +44.7% |
| entities-relevance-saturated.large/compose/burst | 21.96 ms | 29.37 ms | +8.9% |
| entities-relevance-saturated.large/compose/cold | 9.79 ms | 18.25 ms | +3.1% |
| entities-relevance-saturated.large/compose/counts | 71.21 ms | 71.21 ms | +5.3% |
| entities-relevance-saturated.large/compose/settle | 1.7 µs | 2.4 µs | +68.7% |
| entities-relevance-saturated.large/compose/steady | 14.88 ms | 22.18 ms | +17.3% |
| entities-relevance-saturated.large/compose/teardown | 2.31 ms | 3.17 ms | +48.5% |
| entities-relevance-saturated.large/memory/mounted | 4469 KiB | 4469 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.large/plain/burst | 5.86 ms | 12.33 ms | +43.7% |
| entities-relevance-saturated.large/plain/cold | 2.27 ms | 6.46 ms | +25.2% |
| entities-relevance-saturated.large/plain/settle | 1.4 µs | 1.7 µs | +28.3% |
| entities-relevance-saturated.large/plain/steady | 29.87 ms | 34.77 ms | +7.2% |
| entities-relevance-saturated.large/plain/teardown | 1.25 ms | 1.55 ms | +83.1% |
| entities-relevance-saturated.medium/compose/burst | 7.83 ms | 12.32 ms | -19.1% |
| entities-relevance-saturated.medium/compose/cold | 2.89 ms | 4.98 ms | -25.4% |
| entities-relevance-saturated.medium/compose/counts | 28.58 ms | 28.58 ms | -8.3% |
| entities-relevance-saturated.medium/compose/settle | 1.0 µs | 1.0 µs | -9.9% |
| entities-relevance-saturated.medium/compose/steady | 5.83 ms | 7.69 ms | -15.3% |
| entities-relevance-saturated.medium/compose/teardown | 634.2 µs | 705.1 µs | -35.8% |
| entities-relevance-saturated.medium/memory/mounted | 2231 KiB | 2231 KiB | +0.7% |
| entities-relevance-saturated.medium/memory/teardown | 8 KiB | 8 KiB | — |
| entities-relevance-saturated.medium/plain/burst | 1.67 ms | 3.02 ms | -19.7% |
| entities-relevance-saturated.medium/plain/cold | 728.3 µs | 3.13 ms | -52.9% |
| entities-relevance-saturated.medium/plain/settle | 0.9 µs | 1.0 µs | +0.1% |
| entities-relevance-saturated.medium/plain/steady | 10.84 ms | 12.45 ms | -16.8% |
| entities-relevance-saturated.medium/plain/teardown | 344.3 µs | 518.7 µs | -21.6% |
| entities-relevance-sweep.extreme/compose/burst | 105.21 ms | 128.86 ms | +0.6% |
| entities-relevance-sweep.extreme/compose/cold | 19.04 ms | 34.57 ms | -25.6% |
| entities-relevance-sweep.extreme/compose/counts | 299.66 ms | 299.66 ms | -5.4% |
| entities-relevance-sweep.extreme/compose/settle | 2.0 µs | 2.3 µs | +6.8% |
| entities-relevance-sweep.extreme/compose/steady | 97.38 ms | 117.70 ms | +11.3% |
| entities-relevance-sweep.extreme/compose/teardown | 6.30 ms | 8.33 ms | -9.6% |
| entities-relevance-sweep.extreme/memory/mounted | 11405 KiB | 11405 KiB | +0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.extreme/plain/burst | 25.70 ms | 31.14 ms | -9.2% |
| entities-relevance-sweep.extreme/plain/cold | 4.89 ms | 16.53 ms | -22.1% |
| entities-relevance-sweep.extreme/plain/settle | 1.4 µs | 1.9 µs | -24.7% |
| entities-relevance-sweep.extreme/plain/steady | 21.36 ms | 33.30 ms | -10.4% |
| entities-relevance-sweep.extreme/plain/teardown | 2.71 ms | 4.66 ms | -32.7% |
| entities-relevance-sweep.large/compose/burst | 37.98 ms | 53.32 ms | +5.1% |
| entities-relevance-sweep.large/compose/cold | 8.60 ms | 23.20 ms | +15.3% |
| entities-relevance-sweep.large/compose/counts | 111.59 ms | 111.59 ms | +5.6% |
| entities-relevance-sweep.large/compose/settle | 1.6 µs | 2.5 µs | +52.1% |
| entities-relevance-sweep.large/compose/steady | 32.50 ms | 41.81 ms | -11.3% |
| entities-relevance-sweep.large/compose/teardown | 2.60 ms | 3.78 ms | +58.4% |
| entities-relevance-sweep.large/memory/mounted | 4565 KiB | 4565 KiB | -0.3% |
| entities-relevance-sweep.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-sweep.large/plain/burst | 9.12 ms | 18.07 ms | +28.3% |
| entities-relevance-sweep.large/plain/cold | 2.41 ms | 6.54 ms | +13.3% |
| entities-relevance-sweep.large/plain/settle | 1.2 µs | 1.6 µs | +25.7% |
| entities-relevance-sweep.large/plain/steady | 8.14 ms | 17.13 ms | +9.2% |
| entities-relevance-sweep.large/plain/teardown | 1.31 ms | 1.55 ms | +106.9% |
| entities-relevance-sweep.medium/compose/burst | 19.06 ms | 24.41 ms | +94.0% |
| entities-relevance-sweep.medium/compose/cold | 4.07 ms | 7.18 ms | +37.9% |
| entities-relevance-sweep.medium/compose/counts | 59.30 ms | 59.30 ms | +62.5% |
| entities-relevance-sweep.medium/compose/settle | 1.4 µs | 1.8 µs | +136.4% |
| entities-relevance-sweep.medium/compose/steady | 15.84 ms | 20.25 ms | +76.6% |
| entities-relevance-sweep.medium/compose/teardown | 1.01 ms | 1.26 ms | +133.8% |
| entities-relevance-sweep.medium/memory/mounted | 2288 KiB | 2288 KiB | +0.4% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 3.40 ms | 7.95 ms | +70.9% |
| entities-relevance-sweep.medium/plain/cold | 1.27 ms | 2.17 ms | +80.3% |
| entities-relevance-sweep.medium/plain/settle | 1.1 µs | 1.3 µs | +123.8% |
| entities-relevance-sweep.medium/plain/steady | 3.51 ms | 5.87 ms | +36.8% |
| entities-relevance-sweep.medium/plain/teardown | 391.6 µs | 587.9 µs | +92.3% |
| entity-labels-sparse.extreme/compose/burst | 26.37 ms | 29.66 ms | -1.7% |
| entity-labels-sparse.extreme/compose/cold | 19.38 ms | 24.07 ms | +2.8% |
| entity-labels-sparse.extreme/compose/counts | 81.54 ms | 81.54 ms | -1.1% |
| entity-labels-sparse.extreme/compose/settle | 1.7 µs | 1.9 µs | +24.5% |
| entity-labels-sparse.extreme/compose/steady | 2.58 ms | 3.04 ms | -2.9% |
| entity-labels-sparse.extreme/compose/teardown | 6.19 ms | 7.88 ms | +11.7% |
| entity-labels-sparse.extreme/memory/mounted | 10518 KiB | 10518 KiB | +0.2% |
| entity-labels-sparse.extreme/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| entity-labels-sparse.extreme/plain/burst | 7.78 ms | 10.87 ms | -1.0% |
| entity-labels-sparse.extreme/plain/cold | 6.98 ms | 12.00 ms | -10.0% |
| entity-labels-sparse.extreme/plain/settle | 1.1 µs | 1.3 µs | -9.2% |
| entity-labels-sparse.extreme/plain/steady | 899.8 µs | 1.02 ms | -2.3% |
| entity-labels-sparse.extreme/plain/teardown | 2.88 ms | 3.79 ms | -4.6% |
| entity-labels-sparse.large/compose/burst | 11.02 ms | 15.39 ms | -6.3% |
| entity-labels-sparse.large/compose/cold | 10.08 ms | 14.55 ms | +15.6% |
| entity-labels-sparse.large/compose/counts | 38.02 ms | 38.02 ms | -3.1% |
| entity-labels-sparse.large/compose/settle | 1.3 µs | 1.9 µs | +15.0% |
| entity-labels-sparse.large/compose/steady | 1.39 ms | 1.52 ms | -2.4% |
| entity-labels-sparse.large/compose/teardown | 2.72 ms | 2.91 ms | +7.2% |
| entity-labels-sparse.large/memory/mounted | 5446 KiB | 5446 KiB | -0.2% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.large/plain/burst | 3.09 ms | 4.51 ms | -27.7% |
| entity-labels-sparse.large/plain/cold | 3.88 ms | 6.83 ms | +60.1% |
| entity-labels-sparse.large/plain/settle | 1.0 µs | 1.3 µs | +13.2% |
| entity-labels-sparse.large/plain/steady | 423.8 µs | 478.4 µs | +14.5% |
| entity-labels-sparse.large/plain/teardown | 1.09 ms | 1.56 ms | -5.6% |
| entity-labels-sparse.medium/compose/burst | 4.37 ms | 7.02 ms | +65.9% |
| entity-labels-sparse.medium/compose/cold | 3.52 ms | 6.31 ms | +83.8% |
| entity-labels-sparse.medium/compose/counts | 16.73 ms | 16.73 ms | +62.2% |
| entity-labels-sparse.medium/compose/settle | 0.8 µs | 1.2 µs | +77.5% |
| entity-labels-sparse.medium/compose/steady | 550.2 µs | 671.8 µs | +46.9% |
| entity-labels-sparse.medium/compose/teardown | 951.8 µs | 1.58 ms | +66.8% |
| entity-labels-sparse.medium/memory/mounted | 2405 KiB | 2405 KiB | -0.0% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.medium/plain/burst | 994.8 µs | 1.73 ms | +50.5% |
| entity-labels-sparse.medium/plain/cold | 931.2 µs | 4.11 ms | +77.0% |
| entity-labels-sparse.medium/plain/settle | 0.5 µs | 0.6 µs | +21.9% |
| entity-labels-sparse.medium/plain/steady | 148.4 µs | 174.1 µs | +33.3% |
| entity-labels-sparse.medium/plain/teardown | 342.4 µs | 435.5 µs | +53.4% |
| entity-labels.extreme/compose/burst | 24.98 ms | 33.49 ms | +59.9% |
| entity-labels.extreme/compose/cold | 23.48 ms | 27.30 ms | +66.8% |
| entity-labels.extreme/compose/counts | 85.70 ms | 85.70 ms | +52.8% |
| entity-labels.extreme/compose/settle | 1.4 µs | 1.7 µs | +108.6% |
| entity-labels.extreme/compose/steady | 13.65 ms | 17.54 ms | +44.4% |
| entity-labels.extreme/compose/teardown | 6.03 ms | 7.51 ms | +58.4% |
| entity-labels.extreme/memory/mounted | 10969 KiB | 10969 KiB | +0.0% |
| entity-labels.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels.extreme/plain/burst | 8.14 ms | 11.24 ms | +101.1% |
| entity-labels.extreme/plain/cold | 4.42 ms | 10.47 ms | +12.7% |
| entity-labels.extreme/plain/settle | 1.1 µs | 1.4 µs | +141.8% |
| entity-labels.extreme/plain/steady | 808.7 µs | 893.7 µs | +73.5% |
| entity-labels.extreme/plain/teardown | 2.53 ms | 3.63 ms | +106.2% |
| entity-labels.large/compose/burst | 12.02 ms | 14.77 ms | -3.9% |
| entity-labels.large/compose/cold | 11.49 ms | 14.06 ms | +2.1% |
| entity-labels.large/compose/counts | 53.94 ms | 53.94 ms | +2.6% |
| entity-labels.large/compose/settle | 1.4 µs | 1.6 µs | +29.3% |
| entity-labels.large/compose/steady | 7.76 ms | 10.33 ms | -2.0% |
| entity-labels.large/compose/teardown | 2.85 ms | 3.58 ms | -2.7% |
| entity-labels.large/memory/mounted | 5683 KiB | 5683 KiB | +0.0% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.large/plain/burst | 3.01 ms | 5.11 ms | -5.7% |
| entity-labels.large/plain/cold | 3.73 ms | 4.68 ms | +8.5% |
| entity-labels.large/plain/settle | 1.0 µs | 1.2 µs | +29.4% |
| entity-labels.large/plain/steady | 404.3 µs | 458.2 µs | +6.4% |
| entity-labels.large/plain/teardown | 1.12 ms | 1.40 ms | -3.1% |
| entity-labels.medium/compose/burst | 3.52 ms | 5.10 ms | +40.9% |
| entity-labels.medium/compose/cold | 3.38 ms | 5.13 ms | +60.6% |
| entity-labels.medium/compose/counts | 16.71 ms | 16.71 ms | +58.3% |
| entity-labels.medium/compose/settle | 0.8 µs | 0.8 µs | +72.9% |
| entity-labels.medium/compose/steady | 2.75 ms | 3.44 ms | +27.6% |
| entity-labels.medium/compose/teardown | 887.3 µs | 1.32 ms | +53.2% |
| entity-labels.medium/memory/mounted | 2526 KiB | 2526 KiB | +0.3% |
| entity-labels.medium/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| entity-labels.medium/plain/burst | 955.0 µs | 1.48 ms | +50.5% |
| entity-labels.medium/plain/cold | 1.42 ms | 1.84 ms | +71.7% |
| entity-labels.medium/plain/settle | 0.8 µs | 1.0 µs | +126.6% |
| entity-labels.medium/plain/steady | 148.1 µs | 178.5 µs | +32.8% |
| entity-labels.medium/plain/teardown | 334.5 µs | 557.6 µs | +53.4% |
| events/compose | 9.25 ms | 11.15 ms | +9.0% |
| events/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 8.00 ms | 10.30 ms | +19.7% |
| inspector.extreme/compose/burst | 6.49 ms | 7.51 ms | +9.5% |
| inspector.extreme/compose/cold | 18.50 ms | 23.27 ms | +35.2% |
| inspector.extreme/compose/counts | 34.62 ms | 34.62 ms | +22.4% |
| inspector.extreme/compose/settle | 1.1 µs | 2.6 µs | +0.6% |
| inspector.extreme/compose/steady | 193.5 µs | 255.9 µs | +12.3% |
| inspector.extreme/compose/teardown | 2.86 ms | 5.86 ms | +36.9% |
| inspector.extreme/memory/mounted | 16979 KiB | 16979 KiB | +0.0% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| inspector.extreme/plain/burst | 1.22 ms | 1.38 ms | +6.3% |
| inspector.extreme/plain/cold | 6.72 ms | 8.65 ms | +28.2% |
| inspector.extreme/plain/settle | 0.5 µs | 0.7 µs | -30.9% |
| inspector.extreme/plain/steady | 52.0 µs | 73.6 µs | -14.3% |
| inspector.extreme/plain/teardown | 1.37 ms | 1.69 ms | +8.2% |
| inspector.large/compose/burst | 2.02 ms | 2.31 ms | -31.0% |
| inspector.large/compose/cold | 4.82 ms | 7.18 ms | -22.4% |
| inspector.large/compose/counts | 12.20 ms | 12.20 ms | -20.1% |
| inspector.large/compose/settle | 0.8 µs | 1.0 µs | +46.7% |
| inspector.large/compose/steady | 138.1 µs | 157.5 µs | -8.1% |
| inspector.large/compose/teardown | 729.7 µs | 1.01 ms | -25.2% |
| inspector.large/memory/mounted | 5829 KiB | 5829 KiB | +0.1% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 440.8 µs | 532.6 µs | -14.6% |
| inspector.large/plain/cold | 2.01 ms | 2.46 ms | +15.7% |
| inspector.large/plain/settle | 0.4 µs | 0.5 µs | -9.3% |
| inspector.large/plain/steady | 48.0 µs | 51.3 µs | +8.9% |
| inspector.large/plain/teardown | 498.4 µs | 610.3 µs | -6.5% |
| inspector.medium/compose/burst | 986.5 µs | 1.11 ms | +46.6% |
| inspector.medium/compose/cold | 1.60 ms | 2.26 ms | +55.2% |
| inspector.medium/compose/counts | 4.71 ms | 4.71 ms | +38.0% |
| inspector.medium/compose/settle | 0.5 µs | 0.7 µs | +18.2% |
| inspector.medium/compose/steady | 143.2 µs | 152.1 µs | +45.3% |
| inspector.medium/compose/teardown | 317.1 µs | 385.2 µs | +24.0% |
| inspector.medium/memory/mounted | 1608 KiB | 1608 KiB | +1.0% |
| inspector.medium/memory/teardown | 8 KiB | 8 KiB | — |
| inspector.medium/plain/burst | 182.3 µs | 214.3 µs | +35.3% |
| inspector.medium/plain/cold | 594.3 µs | 1.74 ms | +45.0% |
| inspector.medium/plain/settle | 0.3 µs | 0.4 µs | +7.0% |
| inspector.medium/plain/steady | 40.5 µs | 46.3 µs | +23.3% |
| inspector.medium/plain/teardown | 174.6 µs | 289.7 µs | +39.5% |
| keyed-append/compose | 640.7 µs | 1.19 ms | +9.6% |
| keyed-append/memory/mounted | 1898 KiB | 1898 KiB | -0.1% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-append/plain | 803.7 µs | 1.08 ms | +4.7% |
| keyed-insert/compose | 1.56 ms | 1.85 ms | +37.9% |
| keyed-insert/memory/mounted | 1890 KiB | 1890 KiB | +0.0% |
| keyed-insert/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-insert/plain | 934.7 µs | 1.16 ms | +32.1% |
| keyed-prepend/compose | 2.80 ms | 3.11 ms | +9.6% |
| keyed-prepend/memory/mounted | 1890 KiB | 1890 KiB | -0.1% |
| keyed-prepend/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-prepend/plain | 1.01 ms | 1.62 ms | -6.7% |
| keyed-remove/compose | 1.18 ms | 1.73 ms | -20.8% |
| keyed-remove/memory/mounted | 1886 KiB | 1886 KiB | +0.0% |
| keyed-remove/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-remove/plain | 701.5 µs | 958.8 µs | -12.3% |
| keyed-replace/compose | 45.17 ms | 53.07 ms | +1.8% |
| keyed-replace/memory/mounted | 1942 KiB | 1942 KiB | +0.0% |
| keyed-replace/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-replace/plain | 18.05 ms | 20.29 ms | -6.1% |
| keyed-reverse/compose | 1.91 ms | 2.21 ms | +39.9% |
| keyed-reverse/memory/mounted | 1910 KiB | 1910 KiB | +0.4% |
| keyed-reverse/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| keyed-reverse/plain | 852.0 µs | 917.8 µs | +25.0% |
| keyed-rotate/compose | 1.73 ms | 1.81 ms | -16.5% |
| keyed-rotate/memory/mounted | 1902 KiB | 1902 KiB | +0.0% |
| keyed-rotate/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-rotate/plain | 914.8 µs | 990.7 µs | +2.2% |
| keyed-shuffle/compose | 2.00 ms | 2.13 ms | +55.9% |
| keyed-shuffle/memory/mounted | 1902 KiB | 1902 KiB | -0.1% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-shuffle/plain | 919.8 µs | 939.1 µs | +44.1% |
| mount-cycles/compose | 19.15 ms | 19.55 ms | +8.0% |
| mount-cycles/memory/mounted | 9 KiB | 9 KiB | +800.0% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | — |
| mount-cycles/plain | 12.32 ms | 12.44 ms | -3.7% |
| mount-dispose/compose | 4.52 ms | 6.93 ms | -26.0% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | — |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 3.72 ms | 5.33 ms | -19.8% |
| ordered-window-scroll/compose | 142.5 µs | 159.4 µs | -22.0% |
| ordered-window-scroll/memory/mounted | 1150 KiB | 1150 KiB | -0.6% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/compose | 4.89 ms | 7.07 ms | +55.9% |
| projection-keyed-append-500/memory/mounted | 2655 KiB | 2655 KiB | -0.0% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/plain | 746.4 µs | 2.24 ms | +87.8% |
| projection-observe-100/compose | 804.8 µs | 1.40 ms | -21.5% |
| projection-observe-100/memory/mounted | 55 KiB | 55 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 878.1 µs | 928.4 µs | +13.9% |
| projection-selection-500/memory/mounted | 3261 KiB | 3261 KiB | +0.0% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/plain | 103.1 µs | 110.1 µs | +32.2% |
| scene-2d.extreme/compose/burst | 19.06 ms | 29.31 ms | +29.4% |
| scene-2d.extreme/compose/cold | 7.49 ms | 15.87 ms | +44.8% |
| scene-2d.extreme/compose/counts | 168.42 ms | 168.42 ms | +53.8% |
| scene-2d.extreme/compose/settle | 1.8 µs | 2.7 µs | +74.7% |
| scene-2d.extreme/compose/steady | 58.98 ms | 69.92 ms | +31.1% |
| scene-2d.extreme/compose/teardown | 977.4 µs | 1.15 ms | +62.1% |
| scene-2d.extreme/memory/mounted | 9787 KiB | 9787 KiB | +0.1% |
| scene-2d.extreme/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| scene-2d.extreme/plain/burst | 7.46 ms | 9.42 ms | +70.7% |
| scene-2d.extreme/plain/cold | 997.9 µs | 2.96 ms | +31.1% |
| scene-2d.extreme/plain/settle | 1.7 µs | 2.1 µs | +175.3% |
| scene-2d.extreme/plain/steady | 35.73 ms | 43.65 ms | +21.0% |
| scene-2d.extreme/plain/teardown | 503.9 µs | 660.8 µs | +108.6% |
| scene-2d.large/compose/burst | 18.85 ms | 23.97 ms | -1.4% |
| scene-2d.large/compose/cold | 3.26 ms | 6.68 ms | -24.6% |
| scene-2d.large/compose/counts | 131.43 ms | 131.43 ms | -18.5% |
| scene-2d.large/compose/settle | 1.2 µs | 1.7 µs | +2.4% |
| scene-2d.large/compose/steady | 55.32 ms | 57.68 ms | -16.4% |
| scene-2d.large/compose/teardown | 710.4 µs | 1.23 ms | -23.9% |
| scene-2d.large/memory/mounted | 3801 KiB | 3801 KiB | -0.2% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.large/plain/burst | 5.58 ms | 7.56 ms | -12.2% |
| scene-2d.large/plain/cold | 866.0 µs | 1.72 ms | -18.7% |
| scene-2d.large/plain/settle | 1.1 µs | 1.5 µs | +29.0% |
| scene-2d.large/plain/steady | 34.03 ms | 37.29 ms | -17.2% |
| scene-2d.large/plain/teardown | 297.3 µs | 687.9 µs | -8.4% |
| scene-2d.medium/compose/burst | 18.40 ms | 21.56 ms | +122.4% |
| scene-2d.medium/compose/cold | 2.72 ms | 5.16 ms | +32.4% |
| scene-2d.medium/compose/counts | 110.39 ms | 110.39 ms | +45.3% |
| scene-2d.medium/compose/settle | 1.3 µs | 1.7 µs | +188.0% |
| scene-2d.medium/compose/steady | 41.22 ms | 43.91 ms | +22.9% |
| scene-2d.medium/compose/teardown | 744.3 µs | 1.35 ms | +98.8% |
| scene-2d.medium/memory/mounted | 1934 KiB | 1934 KiB | +0.4% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 4.81 ms | 8.27 ms | +52.5% |
| scene-2d.medium/plain/cold | 876.2 µs | 1.99 ms | +59.5% |
| scene-2d.medium/plain/settle | 1.2 µs | 1.9 µs | +155.6% |
| scene-2d.medium/plain/steady | 27.66 ms | 30.17 ms | +25.0% |
| scene-2d.medium/plain/teardown | 470.7 µs | 753.0 µs | +153.9% |
| scene-3d/compose | 2.73 ms | 3.58 ms | +27.4% |
| scene-3d/memory/mounted | 984 KiB | 984 KiB | +0.8% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | — |
| scene-3d/plain | 941.8 µs | 1.71 ms | +10.6% |
| session-cycle.extreme/compose/burst | 122.47 ms | 166.23 ms | +42.7% |
| session-cycle.extreme/compose/cold | 3.2 µs | 3.9 µs | +26.5% |
| session-cycle.extreme/compose/counts | 333.86 ms | 333.86 ms | +56.4% |
| session-cycle.extreme/compose/settle | 2.1 µs | 2.5 µs | +20.0% |
| session-cycle.extreme/compose/steady | 167.89 ms | 253.53 ms | +35.2% |
| session-cycle.extreme/compose/teardown | 1.5 µs | 1.8 µs | +25.6% |
| session-cycle.extreme/memory/mounted | 9 KiB | 9 KiB | +800.0% |
| session-cycle.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.extreme/plain/burst | 75.68 ms | 124.61 ms | -24.5% |
| session-cycle.extreme/plain/cold | 2.5 µs | 8.3 µs | +9.2% |
| session-cycle.extreme/plain/settle | 2.2 µs | 3.1 µs | +14.0% |
| session-cycle.extreme/plain/steady | 152.10 ms | 185.32 ms | +37.8% |
| session-cycle.extreme/plain/teardown | 1.5 µs | 1.8 µs | -4.6% |
| session-cycle.large/compose/burst | 36.90 ms | 55.26 ms | +62.7% |
| session-cycle.large/compose/cold | 2.6 µs | 3.1 µs | -9.3% |
| session-cycle.large/compose/counts | 108.35 ms | 108.35 ms | +54.3% |
| session-cycle.large/compose/settle | 1.6 µs | 2.4 µs | +5.4% |
| session-cycle.large/compose/steady | 61.87 ms | 94.56 ms | +28.2% |
| session-cycle.large/compose/teardown | 1.3 µs | 2.0 µs | +8.0% |
| session-cycle.large/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| session-cycle.large/memory/teardown | 1 KiB | 1 KiB | — |
| session-cycle.large/plain/burst | 29.78 ms | 52.35 ms | +18.2% |
| session-cycle.large/plain/cold | 2.5 µs | 3.8 µs | +4.5% |
| session-cycle.large/plain/settle | 1.5 µs | 2.0 µs | +11.7% |
| session-cycle.large/plain/steady | 48.46 ms | 85.27 ms | +23.9% |
| session-cycle.large/plain/teardown | 1.6 µs | 1.9 µs | +37.5% |
| session-cycle.medium/compose/burst | 9.11 ms | 14.41 ms | -18.3% |
| session-cycle.medium/compose/cold | 1.8 µs | 2.7 µs | +3.2% |
| session-cycle.medium/compose/counts | 27.69 ms | 27.69 ms | -8.8% |
| session-cycle.medium/compose/settle | 0.8 µs | 0.9 µs | +1.6% |
| session-cycle.medium/compose/steady | 11.57 ms | 17.19 ms | -15.5% |
| session-cycle.medium/compose/teardown | 0.6 µs | 0.8 µs | -9.1% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | — |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 6.90 ms | 12.04 ms | +19.6% |
| session-cycle.medium/plain/cold | 1.4 µs | 2.0 µs | -12.7% |
| session-cycle.medium/plain/settle | 1.0 µs | 1.4 µs | -12.7% |
| session-cycle.medium/plain/steady | 10.63 ms | 14.83 ms | -26.5% |
| session-cycle.medium/plain/teardown | 0.7 µs | 0.9 µs | -3.0% |
| spatial-scene.extreme/compose/burst | 110.19 ms | 120.18 ms | +7.2% |
| spatial-scene.extreme/compose/cold | 9.60 ms | 15.07 ms | -8.7% |
| spatial-scene.extreme/compose/counts | 205.72 ms | 205.72 ms | -5.7% |
| spatial-scene.extreme/compose/settle | 1.5 µs | 1.9 µs | +3.5% |
| spatial-scene.extreme/compose/steady | 45.24 ms | 53.28 ms | -14.4% |
| spatial-scene.extreme/compose/teardown | 3.01 ms | 4.16 ms | +20.7% |
| spatial-scene.extreme/memory/mounted | 5156 KiB | 5156 KiB | +9.0% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.extreme/plain/burst | 45.05 ms | 52.70 ms | +5.7% |
| spatial-scene.extreme/plain/cold | 3.19 ms | 7.30 ms | -5.6% |
| spatial-scene.extreme/plain/settle | 1.9 µs | 2.6 µs | +23.0% |
| spatial-scene.extreme/plain/steady | 72.98 ms | 78.46 ms | -5.9% |
| spatial-scene.extreme/plain/teardown | 1.60 ms | 2.32 ms | +6.7% |
| spatial-scene.large/compose/burst | 23.50 ms | 29.69 ms | -10.4% |
| spatial-scene.large/compose/cold | 1.95 ms | 4.34 ms | -16.3% |
| spatial-scene.large/compose/counts | 44.53 ms | 44.53 ms | -24.3% |
| spatial-scene.large/compose/settle | 1.0 µs | 1.1 µs | +11.0% |
| spatial-scene.large/compose/steady | 11.63 ms | 13.83 ms | -17.3% |
| spatial-scene.large/compose/teardown | 551.7 µs | 896.1 µs | -8.6% |
| spatial-scene.large/memory/mounted | 1558 KiB | 1558 KiB | +0.6% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | — |
| spatial-scene.large/plain/burst | 7.58 ms | 9.67 ms | -6.8% |
| spatial-scene.large/plain/cold | 621.4 µs | 1.41 ms | -42.4% |
| spatial-scene.large/plain/settle | 1.0 µs | 1.2 µs | +46.9% |
| spatial-scene.large/plain/steady | 17.18 ms | 17.75 ms | -5.8% |
| spatial-scene.large/plain/teardown | 181.2 µs | 363.1 µs | -28.7% |
| spatial-scene.medium/compose/burst | 9.04 ms | 10.22 ms | +39.0% |
| spatial-scene.medium/compose/cold | 877.3 µs | 2.11 ms | +16.7% |
| spatial-scene.medium/compose/counts | 26.52 ms | 26.52 ms | +13.9% |
| spatial-scene.medium/compose/settle | 0.7 µs | 0.9 µs | -31.6% |
| spatial-scene.medium/compose/steady | 7.12 ms | 9.67 ms | +37.8% |
| spatial-scene.medium/compose/teardown | 287.1 µs | 318.2 µs | +32.2% |
| spatial-scene.medium/memory/mounted | 619 KiB | 619 KiB | +0.0% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 3.61 ms | 5.45 ms | +31.6% |
| spatial-scene.medium/plain/cold | 349.8 µs | 1.21 ms | +40.2% |
| spatial-scene.medium/plain/settle | 0.9 µs | 1.7 µs | +18.3% |
| spatial-scene.medium/plain/steady | 8.12 ms | 9.43 ms | +32.0% |
| spatial-scene.medium/plain/teardown | 109.6 µs | 157.6 µs | +13.6% |
| status-panel/compose | 444.0 µs | 505.8 µs | +2.3% |
| status-panel/memory/mounted | 34 KiB | 34 KiB | -19.0% |
| status-panel/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| status-panel/plain | 61.3 µs | 96.2 µs | -9.1% |
| unwind/compose | 2.89 ms | 5.38 ms | +74.2% |
| unwind/memory/mounted | 9 KiB | 9 KiB | — |
| unwind/memory/teardown | 1 KiB | 1 KiB | — |
| unwind/plain | 2.14 ms | 3.08 ms | +59.1% |
| update-batched/compose | 1.36 ms | 1.44 ms | +21.1% |
| update-batched/memory/mounted | 1590 KiB | 1590 KiB | +0.5% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 573.7 µs | 675.1 µs | +34.5% |
| update-fanout/compose | 1.16 ms | 1.19 ms | +46.6% |
| update-fanout/memory/mounted | 1545 KiB | 1545 KiB | +0.1% |
| update-fanout/memory/teardown | 8 KiB | 8 KiB | — |
| update-fanout/plain | 614.8 µs | 642.7 µs | +45.1% |
| update-leaf/compose | 26.3 µs | 28.0 µs | -7.9% |
| update-leaf/memory/mounted | 2320 KiB | 2320 KiB | +0.3% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | — |
| update-leaf/plain | 11.1 µs | 13.1 µs | -14.6% |
| update-repeated/compose | 143.0 µs | 150.7 µs | +25.4% |
| update-repeated/memory/mounted | 13 KiB | 13 KiB | -35.0% |
| update-repeated/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| update-repeated/plain | 24.7 µs | 25.8 µs | +40.1% |
| virtual-filtered-list.extreme/compose/burst | 729.34 ms | 775.62 ms | +50.2% |
| virtual-filtered-list.extreme/compose/cold | 422.10 ms | 494.12 ms | +46.8% |
| virtual-filtered-list.extreme/compose/counts | 1179.97 ms | 1179.97 ms | +50.1% |
| virtual-filtered-list.extreme/compose/settle | 1.5 µs | 2.0 µs | -14.6% |
| virtual-filtered-list.extreme/compose/steady | 9.12 ms | 15.76 ms | +44.5% |
| virtual-filtered-list.extreme/compose/teardown | 413.6 µs | 496.4 µs | +14.9% |
| virtual-filtered-list.extreme/memory/mounted | 28574 KiB | 28574 KiB | -0.3% |
| virtual-filtered-list.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.extreme/plain/burst | 665.91 ms | 726.16 ms | +47.1% |
| virtual-filtered-list.extreme/plain/cold | 419.72 ms | 451.43 ms | +45.8% |
| virtual-filtered-list.extreme/plain/settle | 2.3 µs | 2.6 µs | +5.0% |
| virtual-filtered-list.extreme/plain/steady | 8.38 ms | 10.80 ms | +50.4% |
| virtual-filtered-list.extreme/plain/teardown | 324.3 µs | 606.5 µs | +183.9% |
| virtual-filtered-list.large/compose/burst | 102.49 ms | 106.51 ms | -1.5% |
| virtual-filtered-list.large/compose/cold | 58.53 ms | 63.71 ms | -4.8% |
| virtual-filtered-list.large/compose/counts | 181.01 ms | 181.01 ms | -5.0% |
| virtual-filtered-list.large/compose/settle | 1.5 µs | 2.2 µs | +53.4% |
| virtual-filtered-list.large/compose/steady | 7.87 ms | 11.84 ms | -12.2% |
| virtual-filtered-list.large/compose/teardown | 256.3 µs | 420.9 µs | +8.1% |
| virtual-filtered-list.large/memory/mounted | 6250 KiB | 6250 KiB | +0.1% |
| virtual-filtered-list.large/memory/teardown | 1 KiB | 1 KiB | — |
| virtual-filtered-list.large/plain/burst | 89.86 ms | 90.66 ms | -4.1% |
| virtual-filtered-list.large/plain/cold | 56.61 ms | 59.25 ms | -2.5% |
| virtual-filtered-list.large/plain/settle | 2.3 µs | 11.0 µs | +91.4% |
| virtual-filtered-list.large/plain/steady | 5.18 ms | 7.79 ms | -23.9% |
| virtual-filtered-list.large/plain/teardown | 77.4 µs | 134.6 µs | -4.2% |
| virtual-filtered-list.medium/compose/burst | 16.71 ms | 18.77 ms | -15.3% |
| virtual-filtered-list.medium/compose/cold | 7.63 ms | 9.92 ms | -22.3% |
| virtual-filtered-list.medium/compose/counts | 36.51 ms | 36.51 ms | -17.4% |
| virtual-filtered-list.medium/compose/settle | 0.8 µs | 1.0 µs | +10.1% |
| virtual-filtered-list.medium/compose/steady | 6.54 ms | 8.12 ms | -9.3% |
| virtual-filtered-list.medium/compose/teardown | 124.3 µs | 480.2 µs | -22.8% |
| virtual-filtered-list.medium/memory/mounted | 1542 KiB | 1542 KiB | +0.1% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| virtual-filtered-list.medium/plain/burst | 11.93 ms | 13.13 ms | -18.9% |
| virtual-filtered-list.medium/plain/cold | 6.96 ms | 8.72 ms | -18.8% |
| virtual-filtered-list.medium/plain/settle | 0.9 µs | 1.3 µs | +0.5% |
| virtual-filtered-list.medium/plain/steady | 3.07 ms | 4.66 ms | -15.0% |
| virtual-filtered-list.medium/plain/teardown | 49.5 µs | 103.6 µs | -9.4% |

## Trends over the last 20 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 20
    line [5309.1, 3930.7, 2825.2, 2889.8, 5398.3, 5340.9, 2889.3, 3949.1, 4010.2, 2887.2, 2422.0, 5372.7, 2812.7, 2881.2, 2692.1, 4960.6, 4904.5, 3378.1, 2258.3, 3362.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [3258.4, 4532.7, 4595.4, 4462.2, 6154.1, 4583.6, 3610.5, 5235.6, 4574.0, 7469.1, 5290.9, 4559.3, 6545.7, 5601.6, 4507.8, 3333.3, 6155.5, 3642.7, 4197.4, 4384.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [6300.8, 6879.1, 5534.5, 7403.3, 9660.9, 8303.3, 8269.2, 8332.9, 6732.3, 14313.2, 9015.3, 7776.9, 11053.4, 9771.8, 7733.2, 6300.0, 10147.5, 4730.3, 6290.5, 8516.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [39322.4, 39055.0, 40096.3, 42568.6, 58481.7, 42099.3, 45164.2, 56752.8, 41038.2, 120134.3, 62949.3, 43570.9, 71232.5, 58674.1, 43051.3, 38925.7, 66180.1, 39609.0, 48750.0, 58148.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.5, 0.9, 0.9, 0.7, 0.8, 0.8, 0.9, 0.8, 0.8, 1.3, 0.8, 0.7, 0.7, 1.2, 0.7, 0.8, 0.8, 0.6, 0.7, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [12225.0, 13538.2, 13764.1, 13756.1, 20383.8, 14067.6, 13407.7, 19373.5, 13918.6, 27609.3, 19240.1, 13774.8, 25700.2, 18213.7, 13813.7, 11722.1, 23565.5, 11476.7, 14712.3, 16624.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1139.8, 1618.4, 1664.9, 1790.5, 2328.2, 1806.3, 2459.8, 2247.2, 1837.1, 3396.0, 2487.6, 1911.6, 2607.9, 2677.0, 1876.4, 2086.0, 2592.8, 1538.1, 1777.7, 2170.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [2531.8, 1775.5, 1773.1, 3204.3, 1765.5, 1761.2, 1748.9, 1545.3, 1760.8, 1733.5, 3345.1, 2469.9, 1780.6, 2506.4, 1999.7, 2400.7, 1830.2, 2691.5, 2291.6, 1800.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [3507.7, 3820.0, 4369.6, 5967.2, 3478.5, 3610.3, 3596.0, 3139.5, 3130.2, 2785.1, 5632.8, 4706.5, 3669.8, 3626.9, 3607.4, 3478.5, 2810.4, 4041.7, 3812.4, 3797.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [42614.6, 29082.1, 30741.2, 53890.6, 27973.1, 29279.3, 29768.0, 25558.2, 29536.8, 27450.8, 49704.0, 43213.9, 31063.3, 41883.8, 34408.1, 38880.7, 28987.6, 47342.0, 39810.0, 34536.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.6, 0.7, 0.8, 0.8, 0.5, 0.5, 1.2, 0.9, 0.7, 0.5, 1.2, 0.7, 0.5, 0.6, 1.3, 0.8, 0.5, 0.5, 0.7, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [15652.8, 10726.8, 10772.6, 20843.1, 10657.6, 10766.2, 10171.0, 9199.3, 10895.6, 10541.2, 20945.7, 14978.1, 10828.6, 15046.2, 11985.3, 14318.4, 11381.4, 18226.7, 13425.6, 12009.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [907.6, 734.1, 840.2, 1241.4, 892.9, 759.3, 1221.8, 967.4, 910.4, 722.7, 1485.9, 1029.4, 895.5, 980.9, 1238.1, 1237.0, 821.3, 1032.2, 1069.1, 1096.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [855.0, 1082.2, 597.2, 599.4, 503.3, 1125.6, 870.7, 576.5, 1086.1, 593.4, 730.2, 665.4, 1124.1, 604.4, 595.9, 810.4, 471.8, 499.6, 476.5, 677.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [2012.2, 1484.5, 980.0, 1275.9, 1128.4, 1745.1, 1403.7, 1071.5, 1951.6, 917.9, 1108.5, 1294.3, 1718.6, 905.1, 1207.3, 1262.0, 626.9, 896.3, 937.6, 965.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [17411.7, 20674.8, 11676.3, 11807.6, 10119.4, 20374.7, 16265.5, 11655.7, 18896.5, 10782.8, 13108.4, 13462.1, 21278.4, 10818.4, 11302.4, 17619.8, 9597.0, 10948.6, 11062.0, 15816.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.0, 0.6, 0.5, 0.4, 0.3, 0.7, 0.8, 0.4, 0.5, 0.4, 0.5, 0.7, 0.6, 0.4, 0.4, 0.5, 0.3, 0.4, 0.4, 0.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [5968.8, 7851.1, 4546.6, 4426.5, 3752.4, 7943.2, 5837.6, 4187.2, 7803.8, 4399.6, 5197.7, 4722.4, 7997.8, 4410.6, 4403.6, 5711.5, 3557.0, 3914.1, 3518.0, 5006.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [486.5, 349.8, 220.2, 217.4, 312.8, 420.7, 407.1, 310.3, 323.4, 199.5, 248.0, 395.2, 433.5, 203.9, 207.5, 364.5, 173.2, 206.5, 308.1, 265.5]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 20
    line [2500.0, 2445.7, 2552.2, 2584.1, 4410.4, 2442.2, 3214.0, 3086.5, 2341.2, 6094.6, 3957.7, 2303.1, 3740.2, 4035.3, 2099.8, 2925.2, 2876.9, 1700.5, 2764.0, 2268.5]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 20
    line [625.7, 593.2, 553.0, 541.3, 741.3, 552.9, 662.3, 655.8, 610.9, 539.4, 735.7, 511.7, 823.2, 807.5, 500.8, 252.0, 356.8, 231.0, 330.2, 295.3]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 20
    line [6577.0, 7311.7, 7794.2, 5376.9, 5041.7, 7658.2, 5213.0, 6442.6, 4782.9, 5436.7, 8283.1, 6862.1, 4519.9, 3929.6, 4181.4, 3699.8, 5295.1, 4404.4, 3155.5, 4899.6]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 20
    line [110736.8, 92567.8, 107819.9, 84935.0, 73265.0, 57387.2, 93681.0, 72747.4, 64789.3, 90224.7, 75789.6, 59104.5, 70578.0, 70379.7, 54550.8, 80675.8, 63458.3, 82064.3, 89175.2, 43929.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [741803.2, 833069.7, 646100.1, 544074.5, 609450.8, 913182.2, 891603.3, 679370.2, 779932.8, 611640.2, 657485.6, 850679.6, 940324.2, 581107.8, 589343.1, 798922.0, 529539.9, 568571.2, 477586.6, 717218.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [448922.9, 495198.1, 366116.4, 319854.6, 380590.7, 540140.9, 523962.3, 400482.2, 459785.1, 356205.7, 399061.9, 499963.0, 556467.8, 336342.9, 342749.2, 467938.1, 314465.0, 321458.8, 282685.9, 406424.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [1261835.8, 1380213.8, 1048610.2, 880494.6, 1098730.0, 1432804.5, 1428603.3, 1225374.9, 1240594.6, 1033471.6, 1116829.6, 1389484.9, 1508526.9, 907470.4, 956548.0, 1319775.6, 976687.8, 927175.7, 919910.9, 1192414.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.4, 2.2, 3.1, 1.3, 2.4, 2.0, 2.6, 2.3, 1.8, 2.2, 2.1, 2.5, 2.0, 2.4, 2.5, 1.8, 1.8, 1.7, 1.8, 1.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [12042.9, 16924.0, 9783.0, 8745.2, 8969.9, 16735.5, 12085.9, 9307.1, 16560.8, 9957.6, 12176.6, 10981.3, 18304.7, 9562.5, 11313.1, 12545.7, 7231.0, 8718.1, 7441.4, 11027.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1297.7, 1490.0, 1240.3, 1151.5, 1389.2, 1690.5, 1559.3, 1280.5, 1368.5, 1375.4, 1271.7, 1851.5, 1739.8, 1301.4, 1257.6, 1075.5, 808.8, 1027.7, 809.4, 911.1]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [107366.7, 90474.6, 91154.9, 141199.7, 94850.2, 91957.5, 115254.5, 98316.5, 95769.2, 90974.1, 145418.4, 114126.4, 94578.7, 120934.2, 106200.5, 119829.9, 102854.7, 126577.8, 125363.2, 119671.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [60597.7, 50873.8, 50626.4, 78694.9, 52600.9, 50924.4, 61320.0, 52395.9, 52297.7, 50151.7, 76918.6, 60331.9, 50420.4, 68296.7, 58091.3, 65542.0, 56025.3, 72499.1, 72193.3, 65131.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [187195.8, 155968.0, 159034.9, 245684.3, 163555.2, 155939.9, 188197.1, 166840.0, 166779.4, 156978.3, 258606.3, 201145.9, 160677.2, 203810.2, 181025.6, 204622.5, 170134.3, 225868.7, 221369.1, 203714.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.7, 1.2, 1.7, 1.9, 1.9, 1.3, 2.3, 2.2, 2.1, 1.0, 1.7, 1.9, 1.9, 2.1, 2.3, 1.9, 1.0, 0.9, 1.3, 1.6]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [9406.9, 7679.9, 9842.1, 16109.3, 8295.5, 7951.0, 9390.3, 7845.4, 8462.9, 8059.4, 13819.2, 10434.9, 8932.3, 10726.6, 8877.0, 11605.0, 8291.4, 11573.5, 10677.4, 9272.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [494.4, 467.0, 483.7, 648.6, 526.3, 489.5, 688.0, 511.8, 499.4, 461.9, 801.3, 514.4, 499.4, 522.7, 474.6, 518.0, 490.6, 504.2, 507.2, 452.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [37079.7, 42528.1, 41736.2, 43197.1, 59212.9, 44728.1, 43786.3, 50766.2, 42018.2, 62325.5, 51459.2, 42216.5, 61331.7, 59489.8, 43774.2, 42908.3, 60586.9, 40488.0, 52066.7, 49604.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [20437.5, 22692.4, 22261.8, 23207.3, 32563.6, 23058.3, 23307.0, 27791.2, 23270.8, 34722.0, 28605.6, 22570.1, 33955.2, 30807.1, 22913.9, 23331.4, 33899.7, 22069.6, 28633.9, 26888.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [67948.5, 86389.4, 83366.7, 86380.5, 117779.3, 87554.3, 85865.7, 99412.0, 86191.5, 152867.5, 99994.0, 85752.4, 124630.2, 112687.4, 88911.4, 84928.5, 118030.4, 75319.6, 98991.8, 96848.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.7, 1.2, 1.3, 1.7, 1.5, 1.7, 2.4, 1.5, 1.2, 1.1, 1.5, 1.0, 1.1, 2.0, 1.6, 1.5, 1.0, 0.8, 1.0, 1.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [6830.0, 9426.0, 8612.6, 9083.6, 10443.2, 8751.1, 8701.6, 8653.7, 9200.4, 13209.5, 9620.4, 8061.7, 13874.3, 11757.2, 7777.9, 7251.9, 11724.5, 6854.9, 8544.7, 8897.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [189.7, 227.9, 241.1, 261.6, 322.1, 251.5, 272.4, 278.2, 244.8, 353.7, 287.9, 235.9, 351.8, 323.1, 267.6, 214.2, 336.6, 171.5, 249.9, 244.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [15859.4, 11369.8, 11380.2, 10023.3, 13591.9, 15861.7, 10279.1, 10999.9, 15345.4, 10452.7, 8071.1, 15091.7, 10159.8, 11197.2, 10543.8, 14117.3, 14117.7, 10065.9, 7201.6, 9808.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [617.0, 395.0, 402.7, 337.7, 481.3, 529.5, 348.7, 395.0, 497.6, 364.6, 323.4, 529.7, 425.1, 381.4, 386.8, 443.7, 536.9, 343.2, 289.3, 400.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [19888.8, 17984.6, 15943.5, 16606.2, 21599.4, 22249.6, 15134.0, 18286.4, 22964.3, 14616.1, 14013.9, 26521.6, 18392.8, 16823.2, 18633.7, 22679.5, 25210.7, 16213.7, 10294.6, 17500.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.8, 0.7, 1.1, 0.8, 0.6, 0.7, 0.7, 0.7, 1.5, 0.8, 0.6, 0.8, 1.2, 0.8, 1.3, 0.6, 1.3, 0.6, 0.4, 1.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [1031.3, 809.0, 611.3, 626.9, 1000.3, 1037.7, 615.4, 818.5, 820.4, 632.2, 521.2, 1014.1, 610.9, 626.2, 568.9, 966.3, 971.2, 715.5, 491.1, 718.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [534.2, 427.7, 383.1, 382.9, 503.3, 532.2, 350.0, 437.7, 570.7, 387.6, 311.9, 581.5, 451.2, 407.4, 450.1, 457.0, 626.3, 372.4, 263.0, 454.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [5969.8, 4400.4, 4461.2, 8933.1, 5521.3, 5107.6, 5579.6, 4951.9, 5819.1, 5942.8, 7685.4, 5941.9, 5087.7, 5718.9, 7393.5, 6084.3, 5180.4, 6037.0, 5969.7, 6049.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [267.1, 244.0, 228.0, 361.3, 302.1, 226.9, 297.5, 236.0, 255.9, 258.2, 341.1, 257.7, 233.9, 278.4, 287.9, 246.5, 251.4, 279.6, 259.0, 267.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [11158.1, 7452.1, 8912.4, 14389.0, 9160.6, 8319.2, 8571.0, 7723.4, 9202.5, 8972.0, 12873.6, 11701.4, 8945.5, 11443.9, 11020.7, 10953.6, 9965.1, 13712.1, 12935.6, 11920.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.6, 0.9, 0.9, 0.9, 0.8, 0.8, 1.0, 0.8, 0.9, 0.7, 0.7, 0.5, 0.8, 0.6, 0.9, 0.7, 0.7, 0.5, 0.7, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [832.7, 605.9, 629.7, 1003.8, 632.3, 619.4, 561.3, 547.5, 629.9, 619.8, 1011.2, 813.7, 625.3, 806.0, 664.5, 780.8, 666.9, 873.8, 732.7, 674.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [214.7, 181.6, 184.6, 323.0, 213.7, 196.3, 201.4, 171.2, 216.5, 190.2, 268.4, 208.5, 202.1, 214.7, 222.6, 241.6, 195.1, 215.9, 215.3, 213.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [2465.9, 3169.8, 1842.2, 2099.2, 1900.7, 2866.6, 2383.3, 1879.0, 2999.9, 1785.5, 2299.6, 2368.6, 3996.7, 1814.3, 2285.4, 2142.5, 1398.3, 1554.7, 1920.9, 2003.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [205.7, 227.7, 167.8, 169.0, 155.6, 230.9, 250.7, 137.0, 214.1, 177.1, 194.8, 177.2, 246.5, 182.4, 175.5, 163.9, 133.3, 142.1, 121.7, 139.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [4367.6, 5450.8, 3653.4, 4617.8, 4004.6, 7072.1, 5991.4, 4587.4, 6257.0, 4495.3, 4954.5, 5818.5, 7519.0, 4486.9, 4731.2, 7407.3, 3323.3, 4034.2, 4296.3, 4859.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.6, 0.6, 1.0, 0.7, 0.4, 0.6, 0.7, 0.5, 0.5, 0.7, 0.7, 0.6, 0.7, 0.7, 0.7, 0.5, 0.4, 0.6, 0.4, 0.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [836.2, 1000.5, 638.5, 626.6, 527.0, 1020.5, 814.2, 604.7, 995.9, 616.8, 753.7, 679.3, 1010.2, 617.8, 625.8, 778.9, 493.1, 524.9, 493.4, 700.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [102.9, 118.0, 89.7, 94.8, 76.9, 120.6, 108.2, 82.0, 123.0, 90.0, 101.1, 102.1, 138.3, 93.7, 89.7, 110.8, 73.2, 80.0, 81.5, 98.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [54152.9, 38892.5, 45185.3, 47142.3, 44867.9, 31397.6, 39200.5, 50196.7, 36431.0, 42546.9, 36291.6, 34259.3, 49367.0, 29678.7, 31856.8, 50338.7, 39384.7, 26538.1, 34084.0, 31597.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [36900.6, 31896.7, 31671.4, 40341.1, 25078.3, 18439.5, 21339.1, 31680.3, 28290.8, 22320.3, 24874.4, 22165.2, 31760.1, 19473.1, 20687.5, 37893.8, 22559.4, 16488.1, 20719.6, 16228.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [231825.1, 148883.4, 168242.3, 204527.4, 174981.4, 122423.0, 160334.4, 211279.0, 152234.9, 152910.8, 154673.8, 139183.8, 211262.9, 115478.9, 136908.2, 229277.0, 135927.4, 111501.9, 139167.7, 119512.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.1, 1.6, 1.8, 1.6, 1.8, 1.0, 1.6, 1.5, 1.6, 1.8, 1.4, 1.2, 2.4, 1.6, 1.0, 1.9, 1.7, 1.2, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [65539.5, 39402.9, 49010.2, 49698.6, 47417.8, 36267.6, 42756.6, 50476.2, 41426.7, 36772.7, 37608.7, 39507.6, 50609.7, 28324.7, 39941.5, 59116.5, 43325.5, 23259.0, 32743.3, 36078.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1840.1, 1039.8, 1397.4, 1330.3, 1197.5, 925.1, 1010.6, 1288.9, 1052.9, 1161.2, 1059.3, 915.9, 1561.5, 862.2, 951.3, 1640.8, 1012.5, 648.4, 876.3, 916.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [8829.0, 11203.0, 9607.5, 10546.9, 14139.4, 10773.1, 14727.3, 12834.0, 9835.7, 18742.5, 15048.5, 9443.8, 15542.6, 15823.3, 11725.1, 10584.1, 13708.1, 8118.2, 11043.3, 11050.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [7156.8, 6599.3, 7889.1, 7969.4, 10691.0, 8874.9, 9243.8, 10777.9, 7219.0, 17143.6, 10478.4, 7540.8, 13116.9, 11103.1, 6973.4, 9174.0, 10128.5, 5736.5, 8268.9, 9737.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [32372.8, 41535.4, 40845.1, 44895.3, 62387.0, 46987.1, 62155.2, 50839.7, 42945.5, 85083.4, 58528.3, 45418.7, 64446.7, 64562.0, 46728.7, 42586.0, 62042.4, 37345.2, 47403.8, 51267.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.8, 1.2, 1.1, 1.2, 1.1, 1.2, 2.2, 1.0, 0.9, 1.9, 1.6, 1.0, 1.5, 1.7, 1.2, 1.6, 0.9, 0.9, 0.8, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [8861.5, 12010.3, 11616.5, 12986.4, 17159.6, 13330.2, 15768.3, 13153.6, 11997.0, 25199.7, 14455.0, 12753.3, 17381.3, 16913.6, 13187.4, 10386.1, 16314.7, 10481.5, 12602.6, 13170.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [249.7, 298.8, 297.1, 322.5, 398.0, 312.6, 516.8, 355.1, 271.2, 696.8, 409.3, 299.1, 490.5, 413.8, 315.1, 309.0, 411.2, 266.2, 320.3, 350.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [6648.1, 8948.4, 5421.7, 4786.0, 6755.3, 8499.6, 6643.7, 5869.4, 8348.5, 5599.3, 6273.7, 6629.6, 10202.5, 5296.2, 4758.5, 7412.3, 3363.2, 4722.9, 4955.5, 4898.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [4388.3, 7160.6, 5002.4, 3189.6, 3711.4, 5687.6, 5488.3, 3834.7, 4892.1, 3118.1, 3658.0, 4324.8, 5753.3, 3089.1, 3420.7, 4250.2, 2493.7, 2991.7, 3099.7, 3580.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [27526.7, 39401.4, 30670.0, 27233.4, 26786.3, 45576.4, 34871.8, 28292.1, 39239.1, 28813.5, 32579.5, 32963.3, 40697.7, 25976.3, 29227.9, 27984.6, 17789.1, 24790.4, 23052.2, 24871.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.1, 1.1, 1.0, 0.8, 1.6, 1.5, 1.8, 0.9, 0.6, 0.8, 0.8, 1.7, 1.5, 0.8, 0.8, 1.1, 0.6, 0.8, 1.1, 0.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [6512.3, 8710.6, 5612.2, 4949.7, 5137.2, 9536.1, 7468.3, 4866.8, 7951.6, 5078.7, 5636.1, 6060.4, 9719.8, 5189.9, 5427.6, 6329.8, 3799.2, 4750.5, 4781.0, 5585.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [186.7, 261.4, 188.8, 150.9, 191.4, 293.9, 244.0, 153.7, 219.2, 162.4, 171.1, 218.1, 313.9, 149.8, 163.1, 211.9, 111.9, 162.4, 189.5, 171.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [32152.0, 32352.8, 30723.8, 34186.0, 43302.2, 34715.8, 37871.9, 35328.9, 36157.1, 56625.8, 39923.0, 34483.1, 39495.0, 45779.7, 34080.6, 42492.3, 41562.9, 23283.8, 33337.8, 34348.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [18926.3, 18025.8, 18617.9, 20286.8, 31043.0, 23756.6, 27619.5, 25221.4, 18321.9, 30751.4, 25238.1, 18531.9, 27518.3, 26962.4, 21991.4, 19845.8, 26643.0, 15402.4, 19049.2, 24596.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [235510.7, 220474.6, 233726.3, 263457.0, 302463.8, 260502.7, 297022.3, 259628.2, 221588.7, 352011.3, 284070.4, 236569.2, 300555.6, 327219.9, 272814.2, 283168.7, 328718.7, 201560.8, 237495.8, 283519.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.7, 1.9, 1.4, 2.0, 1.6, 1.9, 2.2, 1.7, 1.7, 1.9, 2.0, 2.1, 1.7, 2.1, 2.0, 2.0, 1.6, 1.0, 0.9, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [110593.1, 123523.4, 120306.0, 135736.9, 141865.3, 133452.1, 126370.4, 131789.5, 115591.0, 159528.2, 132736.3, 122790.1, 145724.8, 168632.4, 130559.8, 109878.2, 155473.7, 94677.9, 105790.5, 120844.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [840.0, 950.1, 941.4, 1010.6, 1164.9, 1037.5, 1322.3, 1073.9, 975.0, 1315.7, 1088.0, 944.8, 1205.6, 1401.0, 1065.0, 1063.3, 1394.4, 723.5, 843.9, 948.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [19771.0, 13105.3, 15625.6, 18647.1, 14850.5, 10093.8, 11044.8, 20093.1, 12484.4, 11099.8, 12403.0, 13007.2, 18826.0, 12290.5, 13167.5, 18031.7, 15006.5, 9981.4, 13358.4, 11024.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [11531.2, 11559.5, 10430.0, 11043.5, 11084.3, 7482.6, 7032.2, 11654.3, 9712.5, 7590.3, 8648.4, 7248.0, 10164.4, 6751.7, 7150.2, 10986.5, 12010.8, 7108.6, 9229.9, 6045.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [138481.5, 95590.1, 110374.4, 118134.7, 106454.0, 77108.3, 85361.1, 123803.6, 88244.0, 77244.5, 89245.5, 79666.8, 109341.5, 71397.3, 77870.7, 130205.0, 90419.6, 64057.4, 94431.2, 68790.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.8, 2.0, 1.3, 1.3, 1.6, 0.9, 1.0, 1.6, 1.1, 1.9, 1.1, 1.3, 2.7, 1.5, 1.2, 1.5, 1.5, 1.3, 1.7, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [63489.7, 42617.3, 48311.1, 53591.3, 50617.4, 35360.4, 37367.6, 59986.4, 43149.7, 35119.5, 41615.0, 42421.7, 50483.0, 31369.7, 37508.3, 56852.2, 43698.1, 28498.7, 44441.8, 34763.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [598.3, 385.9, 475.5, 479.2, 436.2, 305.4, 320.7, 595.3, 355.8, 312.6, 372.4, 353.0, 542.2, 293.4, 322.4, 539.3, 408.4, 300.9, 410.9, 286.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [7274.4, 5968.9, 5774.0, 9975.6, 6488.2, 5928.9, 8448.6, 6735.7, 8550.0, 6048.4, 8705.5, 7766.2, 6346.6, 8389.0, 7688.4, 9097.6, 7439.2, 7281.3, 7815.2, 7301.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [4498.9, 3389.8, 3180.7, 7014.3, 3477.8, 3294.9, 4997.8, 3847.1, 4271.4, 3199.5, 6710.2, 4354.4, 4990.4, 5148.4, 4265.7, 4427.6, 3641.1, 4357.0, 5344.6, 4819.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [47630.5, 43461.1, 42686.5, 71245.1, 50559.2, 48359.3, 52657.6, 43824.3, 52746.7, 47719.0, 69642.8, 46708.1, 50225.1, 56823.2, 52013.3, 58483.4, 47577.4, 64894.3, 58921.5, 57645.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.2, 1.1, 1.0, 1.4, 1.1, 0.9, 1.9, 1.6, 1.4, 0.8, 1.1, 1.2, 1.1, 1.8, 2.0, 1.6, 0.8, 0.7, 1.2, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [19165.7, 17078.7, 16195.7, 24764.9, 16821.1, 16917.1, 18024.3, 16758.4, 17967.8, 15256.1, 25482.7, 17738.3, 17767.5, 22865.2, 19807.4, 21386.0, 16900.0, 21907.0, 20143.5, 21467.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [227.6, 185.0, 192.4, 323.1, 207.1, 192.1, 232.0, 224.2, 235.0, 180.1, 276.4, 226.2, 213.8, 292.7, 244.2, 295.2, 230.2, 248.6, 248.8, 257.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [47282.1, 39873.7, 41379.4, 55880.8, 44932.0, 41077.9, 54022.0, 45350.0, 48427.9, 41625.4, 59143.8, 46980.9, 45743.5, 56325.5, 50972.9, 52359.8, 39058.2, 48680.2, 47869.3, 42584.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [30851.5, 17725.6, 23982.8, 38074.2, 28499.3, 25924.0, 21550.6, 19444.7, 19897.2, 18202.2, 30009.8, 29692.2, 19391.9, 29416.6, 32613.5, 24181.0, 18669.8, 27133.0, 20823.1, 26719.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [217514.2, 163017.7, 181183.2, 254528.0, 190586.6, 167744.9, 198406.4, 186747.7, 200696.0, 171470.7, 268874.5, 224180.2, 191393.0, 270963.0, 205899.4, 235494.3, 175288.7, 232195.2, 206344.5, 227859.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.2, 1.5, 1.9, 1.7, 2.2, 1.3, 2.2, 1.9, 2.1, 1.4, 1.7, 1.7, 2.0, 2.3, 2.6, 1.8, 1.0, 1.5, 1.4, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [72057.9, 67266.9, 73735.7, 90642.7, 79375.2, 72383.9, 83532.0, 67182.9, 87977.7, 69572.0, 95695.7, 74627.0, 82430.4, 96383.7, 78747.9, 83711.1, 69616.9, 84872.5, 82177.3, 86857.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1221.8, 1013.4, 1116.9, 1484.1, 1312.3, 1086.1, 1512.6, 1337.8, 1304.5, 1078.2, 1491.6, 1206.0, 1276.2, 1568.7, 1737.9, 1180.8, 926.4, 1241.5, 1184.5, 1378.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [14497.1, 15063.9, 12724.1, 10633.5, 10739.4, 17596.1, 14340.2, 11467.7, 15262.8, 12053.3, 13224.1, 14796.2, 16392.3, 11515.1, 11826.5, 13735.4, 9016.0, 9147.3, 11045.7, 9709.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [10648.3, 12250.2, 7900.3, 7148.0, 8213.0, 13118.5, 9569.5, 7945.8, 10696.4, 8536.8, 9564.9, 9065.7, 11329.5, 6736.4, 7611.7, 11423.4, 7288.1, 7150.5, 6577.5, 10078.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [82788.8, 102189.2, 68158.2, 69677.4, 64984.2, 104550.3, 82843.3, 62043.7, 90708.8, 72062.7, 75650.8, 85542.7, 106908.5, 68642.8, 71800.4, 77516.5, 46672.3, 60001.7, 65983.2, 68142.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.0, 1.8, 1.6, 1.1, 1.4, 1.6, 1.7, 1.4, 1.0, 1.4, 1.0, 2.1, 1.7, 1.1, 1.2, 1.6, 0.7, 0.9, 1.6, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [26448.7, 31174.5, 24215.6, 21323.6, 17910.0, 34109.7, 27687.6, 18401.6, 28075.5, 25360.9, 24789.5, 26479.5, 32620.6, 20690.1, 21982.3, 24513.2, 14824.0, 21224.4, 18171.0, 21353.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [413.7, 438.2, 354.6, 313.6, 266.8, 482.9, 445.3, 314.2, 439.1, 333.6, 335.2, 415.0, 482.6, 301.6, 320.6, 381.1, 223.7, 268.8, 322.1, 341.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [4432.0, 6096.5, 5293.2, 6583.9, 8528.7, 6546.9, 7073.0, 7884.6, 5667.9, 8973.8, 8383.7, 6256.1, 8892.2, 8338.8, 6005.1, 5210.7, 8810.5, 5089.2, 5896.7, 5886.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [3171.3, 3527.2, 3206.4, 3590.1, 5190.5, 3758.8, 3852.2, 4681.1, 3531.7, 6953.7, 6157.1, 3154.1, 5605.2, 5436.6, 3619.4, 3018.1, 5107.5, 2801.3, 3496.9, 4237.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [20153.5, 29228.1, 29605.3, 32019.2, 38802.6, 28663.0, 34928.2, 35016.5, 28270.5, 50630.2, 37891.5, 28490.5, 44088.1, 39328.9, 27372.7, 26299.4, 38602.4, 24030.9, 32863.1, 33217.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.8, 1.0, 1.0, 1.0, 1.0, 0.9, 2.1, 0.8, 0.8, 1.6, 1.2, 0.8, 0.8, 1.5, 0.9, 0.9, 0.8, 0.7, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [7376.7, 8990.8, 9108.4, 9358.4, 12963.4, 9426.3, 11610.5, 11861.7, 10091.8, 15215.0, 12808.0, 8943.3, 15066.2, 13862.1, 10813.1, 8311.1, 14814.7, 8126.5, 9977.6, 10235.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [130.3, 162.1, 174.1, 173.5, 222.6, 175.0, 246.7, 204.0, 182.6, 276.9, 230.3, 161.7, 257.2, 243.1, 178.9, 151.6, 268.4, 154.4, 185.8, 191.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [15580.6, 20270.6, 15467.3, 19165.8, 8471.7, 16199.7, 13568.5, 14938.7, 16810.8, 13367.5, 17940.0, 20069.3, 17592.6, 8907.3, 16995.8, 15914.2, 15353.0, 8894.3, 8943.1, 16545.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [92065.5, 96593.1, 115131.3, 105560.3, 74542.3, 113119.3, 86302.0, 109133.0, 74891.2, 88996.5, 111571.8, 113672.1, 83632.3, 63578.9, 82056.6, 73287.3, 108743.3, 64635.8, 69763.7, 85240.8]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [314246.7, 304359.4, 353318.6, 319106.2, 194686.2, 354101.7, 280553.3, 301678.8, 216758.7, 276600.1, 362772.3, 329341.6, 304127.7, 221267.2, 256192.5, 184318.8, 335139.0, 239925.5, 187647.2, 273842.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.0, 2.3, 1.7, 2.1, 1.3, 1.5, 1.5, 1.7, 1.2, 1.5, 1.7, 2.0, 1.9, 1.4, 1.2, 1.1, 1.2, 1.3, 1.3, 1.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [85114.5, 86145.4, 83442.4, 94815.6, 49461.7, 91811.7, 78353.5, 83838.3, 63078.4, 74390.6, 101326.8, 100860.3, 76701.9, 55601.2, 69760.1, 56651.1, 78940.7, 51658.9, 54730.3, 75076.8]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [57234.6, 57364.2, 50976.0, 62707.2, 35919.0, 51968.9, 50848.6, 57763.4, 38092.1, 50846.2, 60341.0, 63469.6, 53407.8, 39100.5, 41142.7, 25755.5, 39302.2, 36258.8, 35327.0, 41053.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [7439.6, 7781.5, 7894.2, 9254.7, 8970.8, 7855.9, 6167.6, 5785.6, 8421.4, 8033.1, 9801.1, 7301.7, 8712.4, 8103.7, 6768.0, 7374.6, 8230.5, 8299.7, 9065.2, 8560.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [33029.2, 29556.5, 30212.6, 42716.2, 31301.9, 28162.7, 34370.3, 33054.1, 34162.4, 29185.6, 41064.1, 33624.0, 32386.1, 39093.7, 33909.1, 31400.1, 30774.0, 39565.0, 35318.1, 38814.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [135531.8, 117804.6, 122729.5, 163778.0, 123227.4, 108135.4, 124291.4, 110701.2, 126449.5, 109220.8, 174879.7, 133129.1, 126822.3, 129284.1, 116772.7, 125314.1, 107161.4, 140770.7, 123939.2, 127214.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.5, 1.2, 1.3, 1.5, 1.7, 1.0, 1.8, 1.8, 2.0, 1.1, 1.5, 1.4, 1.6, 1.9, 1.7, 1.0, 0.9, 1.3, 1.5, 1.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [37117.6, 34009.4, 34700.5, 55052.8, 41657.6, 33780.0, 40048.3, 35461.9, 40259.8, 34714.3, 55954.4, 38493.3, 39969.2, 49317.3, 39034.3, 37910.9, 38371.5, 42360.5, 43781.1, 43730.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [13188.6, 11168.8, 11285.8, 16826.3, 15888.8, 11180.9, 18027.9, 16210.8, 16298.4, 12428.8, 18310.4, 15187.1, 15734.7, 18424.3, 17393.1, 12375.0, 10650.1, 11811.7, 14671.7, 14607.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [5859.2, 7296.3, 6313.2, 4939.8, 4089.3, 7812.0, 6225.2, 4379.6, 6739.4, 5498.5, 5803.1, 5382.2, 7328.0, 5177.8, 5294.6, 5406.6, 3422.8, 4533.2, 4234.6, 5073.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [17188.8, 17946.9, 13707.8, 14936.3, 11112.2, 20291.1, 16595.8, 16338.8, 21324.4, 16532.1, 16701.5, 16541.5, 25927.5, 12383.2, 13510.5, 16956.3, 11440.4, 11814.3, 12651.0, 16992.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [79142.3, 97523.6, 66630.0, 57667.6, 58025.5, 106518.8, 93159.0, 61533.9, 89002.7, 66594.9, 72966.8, 77029.9, 106249.4, 58750.1, 61698.7, 79446.7, 41203.4, 58534.7, 54546.0, 72061.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.6, 1.3, 1.8, 0.8, 1.4, 1.5, 1.6, 1.3, 0.9, 1.1, 1.0, 1.8, 1.4, 0.8, 1.2, 1.4, 0.7, 0.9, 1.5, 1.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [29631.9, 38628.0, 27959.1, 23687.4, 20137.8, 39301.9, 31713.0, 20805.9, 34769.2, 28895.6, 29036.5, 28450.7, 40609.5, 24909.8, 25755.8, 27321.0, 17202.7, 21264.2, 22823.0, 25889.1]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [7159.0, 7520.6, 6676.9, 5181.7, 5629.0, 8436.2, 9188.0, 5591.1, 6394.8, 5745.8, 5912.6, 8403.7, 8715.2, 5112.2, 6025.6, 7205.1, 3688.2, 4459.4, 6828.5, 6141.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [50373.1, 56168.2, 57526.7, 66727.8, 69085.1, 66585.1, 85309.7, 67908.8, 59055.4, 85383.5, 77431.7, 63453.8, 79929.1, 83002.8, 74100.4, 69845.4, 76363.7, 44952.4, 58034.7, 71290.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [20514.4, 18001.8, 19193.5, 23563.8, 25579.5, 19670.6, 22670.7, 23612.1, 18902.2, 30697.6, 24481.4, 20011.3, 27710.2, 31408.2, 20533.2, 19644.7, 27995.0, 18330.7, 25754.0, 21655.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [150804.7, 166373.4, 166312.3, 187719.1, 228405.5, 176733.0, 200030.9, 189891.9, 161254.4, 280600.5, 205876.1, 158194.2, 210876.5, 228220.3, 179682.7, 188903.8, 229825.4, 131568.1, 173496.0, 224709.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.7, 1.7, 2.1, 2.3, 1.7, 2.0, 2.6, 1.9, 1.8, 2.2, 2.2, 1.6, 1.6, 2.3, 2.4, 2.4, 1.4, 1.0, 1.1, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [27089.9, 42399.3, 38830.1, 46886.1, 50463.2, 37422.2, 41140.1, 37993.3, 43736.2, 52580.0, 39125.5, 37697.4, 41179.1, 56006.1, 39737.6, 45298.0, 46700.2, 34833.6, 36771.2, 40891.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [9680.6, 10738.5, 10642.6, 12567.8, 11561.9, 11354.7, 13822.3, 11727.6, 10903.9, 14044.5, 12783.1, 10586.7, 12280.4, 14980.2, 11790.2, 8163.9, 6202.9, 3923.3, 5124.1, 7504.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [17769.5, 20721.5, 20183.6, 22353.4, 27897.1, 22804.4, 24677.3, 24800.9, 22541.8, 50809.1, 27393.1, 21716.5, 27051.0, 28425.9, 24193.3, 22588.6, 27893.7, 17735.3, 20163.3, 21957.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [6322.1, 7554.1, 7115.6, 8742.3, 9900.9, 8157.4, 8183.6, 8900.0, 7095.9, 17334.2, 11383.5, 6983.2, 12001.9, 10002.3, 7393.1, 8267.3, 12158.6, 5677.2, 9494.5, 9791.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [46158.2, 72940.6, 74148.4, 57040.0, 79910.6, 59110.5, 60345.1, 67011.3, 55929.3, 105087.4, 70524.6, 59890.0, 79371.8, 81085.6, 60865.4, 65978.5, 90671.0, 53115.2, 67598.2, 71213.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.1, 1.4, 1.5, 1.3, 1.4, 1.5, 2.3, 1.2, 1.1, 2.8, 1.7, 1.1, 1.4, 2.1, 1.4, 1.6, 1.4, 1.0, 1.0, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [8837.0, 11942.8, 12587.5, 12290.6, 15139.3, 12525.1, 12101.2, 13021.5, 12051.0, 25058.1, 16351.6, 11739.6, 18270.0, 17320.7, 12700.5, 12047.2, 16254.1, 10174.4, 12687.2, 14880.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [2067.3, 2443.3, 2359.5, 2481.6, 2791.3, 2579.3, 3213.2, 2914.9, 2358.9, 5519.2, 3206.4, 2275.9, 2967.0, 3415.6, 2596.6, 2016.8, 2270.8, 1295.1, 1558.3, 2314.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [14073.0, 11126.3, 13590.7, 13781.9, 11842.3, 8799.5, 9047.9, 13771.1, 9247.2, 9116.8, 10953.5, 9664.6, 11949.5, 8253.7, 9527.6, 14560.5, 9130.8, 8416.3, 9679.5, 7827.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [6365.9, 4274.1, 5561.2, 6735.2, 4634.0, 3117.8, 4558.3, 5789.8, 4721.4, 3397.4, 5130.4, 3302.2, 5294.1, 3394.9, 3203.9, 5364.4, 3125.1, 3994.9, 3880.4, 2893.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [43165.9, 27743.2, 37889.8, 36914.5, 35217.7, 24067.7, 24211.5, 37335.8, 25626.4, 26528.4, 30041.6, 24408.4, 30238.8, 22571.0, 23791.7, 37844.3, 28019.5, 26825.1, 31162.3, 28581.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.1, 1.1, 1.0, 0.8, 1.4, 1.0, 1.0, 1.2, 1.0, 1.3, 0.8, 1.0, 2.1, 1.0, 0.9, 1.4, 1.1, 1.3, 1.1, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [8343.0, 6289.1, 7630.6, 8039.6, 7880.4, 5464.4, 6776.4, 7756.3, 6854.6, 4929.1, 6812.1, 5828.3, 6123.9, 4955.6, 5484.2, 8144.5, 6625.7, 5566.0, 6881.1, 5827.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1354.1, 1018.9, 1101.2, 1135.0, 1067.4, 802.6, 864.8, 1170.3, 946.3, 986.6, 977.6, 817.8, 1397.0, 926.5, 811.8, 1231.9, 735.4, 904.1, 987.5, 634.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [172645.3, 110678.3, 133676.5, 133898.9, 133005.6, 87490.4, 106606.8, 134674.7, 106515.2, 120178.2, 101708.3, 102588.2, 165094.7, 93663.2, 95843.5, 178363.5, 107418.6, 76919.0, 104605.3, 105209.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [29472.4, 31457.8, 32170.1, 29102.3, 24601.6, 21981.7, 24803.7, 31520.0, 24659.9, 28146.3, 24356.3, 20362.7, 24441.7, 18346.5, 18477.0, 27816.6, 26391.7, 21855.3, 25612.0, 19044.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [436124.2, 329656.0, 369693.5, 372379.9, 360205.2, 262792.3, 344746.0, 410641.2, 309778.0, 325116.7, 320833.8, 295990.9, 382407.8, 266540.2, 294138.0, 466061.4, 329474.7, 284390.2, 316854.3, 299661.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.6, 2.1, 1.8, 1.8, 1.9, 1.5, 2.3, 1.8, 2.3, 2.7, 2.0, 2.0, 2.7, 1.9, 1.4, 2.0, 2.2, 1.8, 1.9, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [153499.9, 94572.1, 122687.3, 122361.2, 121512.8, 96804.8, 114095.2, 131525.0, 109380.6, 93585.4, 91462.9, 103962.1, 134909.5, 74503.6, 93427.3, 153070.9, 130311.6, 84614.7, 87503.9, 97384.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [15300.6, 11756.0, 13180.0, 12944.1, 13842.6, 10301.6, 11774.7, 13871.2, 12209.9, 13835.1, 11905.9, 11762.1, 16798.7, 10602.0, 11079.7, 9717.2, 6650.8, 6361.0, 6973.1, 6300.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [27012.3, 37780.6, 34417.8, 38416.6, 44700.9, 39482.8, 43806.4, 36880.3, 34942.7, 44920.7, 40315.5, 34366.5, 47178.3, 48626.0, 37360.1, 35503.1, 43786.1, 30584.7, 36144.3, 37983.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [6346.2, 7629.0, 7444.6, 7763.2, 10019.4, 7591.3, 10321.7, 9458.6, 7386.4, 16670.7, 13556.9, 7472.8, 11881.6, 10288.1, 8797.9, 7412.4, 11944.8, 9753.1, 7457.6, 8599.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [76461.3, 95000.5, 96401.6, 101752.9, 136800.4, 107366.8, 124304.9, 103923.2, 96088.9, 139820.5, 119888.7, 99647.8, 136759.8, 141708.4, 108951.3, 90142.8, 121378.2, 87621.6, 105689.6, 111594.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.4, 1.5, 1.5, 1.8, 1.7, 1.9, 2.0, 1.5, 1.1, 1.4, 1.5, 1.2, 1.7, 2.1, 1.9, 2.0, 1.2, 1.1, 1.0, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [24619.0, 33180.5, 35598.7, 35746.8, 46683.0, 34323.9, 40092.9, 36820.6, 33056.9, 43445.6, 35141.2, 33902.2, 47575.3, 49221.4, 35375.2, 32711.4, 41321.6, 28594.9, 36637.9, 32501.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [2513.6, 2848.3, 2749.4, 2850.3, 2967.5, 3142.5, 3702.0, 3064.1, 2514.9, 3270.4, 3340.2, 2537.8, 3477.6, 3843.1, 3266.9, 2674.6, 2036.7, 1613.6, 1641.9, 2601.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [19371.1, 21235.8, 19321.5, 20690.8, 11139.6, 21476.9, 15735.6, 17868.4, 14495.5, 16520.4, 21494.4, 19518.4, 17857.7, 11640.4, 14737.4, 14540.4, 19740.1, 12332.2, 9822.8, 19058.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [4788.9, 4801.1, 5434.9, 4501.5, 3229.9, 5794.3, 5132.4, 4500.1, 3144.4, 4532.2, 5781.2, 5411.6, 3978.5, 3018.5, 3557.6, 3041.5, 6104.8, 3108.8, 2951.1, 4068.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [60064.8, 68514.5, 75731.2, 62459.5, 33088.4, 81553.8, 57821.1, 55545.4, 46011.4, 54005.7, 71752.9, 77587.0, 53875.6, 38527.7, 55534.4, 53301.8, 71018.4, 42335.4, 36494.0, 59300.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.8, 1.6, 1.2, 2.1, 0.6, 1.4, 1.4, 1.3, 1.0, 1.0, 1.1, 2.0, 1.3, 0.9, 1.0, 1.0, 0.9, 1.2, 0.6, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [16543.8, 19316.0, 21200.4, 17984.8, 10385.3, 20880.1, 17588.7, 16004.3, 13642.1, 17432.1, 22226.8, 19254.0, 16035.9, 10446.7, 16161.8, 15127.6, 19690.4, 10762.9, 8970.9, 15844.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1354.8, 1114.5, 1199.5, 1235.1, 663.8, 1323.0, 1221.6, 1146.9, 832.6, 1077.6, 1299.9, 1475.3, 1071.4, 741.7, 877.4, 757.6, 990.7, 809.5, 433.8, 1014.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [24998.5, 21857.9, 22023.1, 34306.4, 26622.3, 22974.2, 30166.8, 20130.7, 26617.7, 22582.9, 31825.3, 26442.1, 24772.7, 32809.5, 29371.6, 27985.0, 22002.9, 32252.1, 26816.4, 26366.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [21655.9, 15455.1, 17076.8, 26338.4, 17532.4, 16650.0, 18539.5, 20326.7, 21035.6, 16055.7, 29645.3, 22515.6, 17070.0, 24374.9, 21555.0, 21127.6, 14592.2, 23894.4, 18852.0, 19377.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [91880.3, 75132.1, 77791.4, 113796.1, 83319.1, 81912.8, 102474.7, 82782.6, 86221.4, 79989.8, 112661.6, 97277.3, 83440.1, 122321.7, 113519.5, 88466.7, 66340.0, 104680.1, 82425.0, 81543.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.8, 1.5, 1.5, 1.8, 1.6, 1.2, 2.1, 1.7, 1.6, 1.2, 1.6, 1.5, 1.6, 2.4, 2.3, 1.8, 1.1, 1.6, 1.4, 1.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [2635.3, 2111.4, 2184.9, 3429.3, 2606.9, 2371.0, 2986.2, 2453.2, 2747.4, 2242.2, 3290.9, 2560.9, 2446.2, 3375.5, 3122.8, 2842.5, 2112.9, 3114.2, 2656.9, 2580.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [11502.9, 9802.1, 10003.8, 14180.1, 11279.0, 10227.4, 12433.6, 10411.2, 11759.6, 9898.8, 13001.6, 11859.3, 10932.6, 14365.9, 13284.9, 7286.4, 4656.7, 6339.6, 5539.3, 6186.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [11400.3, 9328.7, 10035.4, 14058.0, 10630.0, 9791.3, 9716.0, 10758.6, 11400.0, 11110.3, 13868.8, 11991.8, 10434.2, 12886.4, 10774.6, 10829.7, 9782.4, 11700.0, 11758.9, 11018.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [8946.3, 7253.0, 7720.8, 13055.3, 7233.9, 7512.1, 9222.4, 10350.4, 8734.2, 8552.1, 11593.6, 11010.6, 6610.8, 10103.2, 10189.8, 9788.7, 6906.0, 8239.3, 8721.0, 10079.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [36052.9, 29772.9, 29928.4, 45693.8, 31462.3, 30594.5, 33096.8, 32256.1, 33645.5, 34017.0, 51544.6, 36719.1, 31463.5, 41711.8, 37945.8, 39136.2, 29496.6, 41953.7, 39251.6, 38020.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.9, 1.1, 1.3, 1.2, 1.2, 1.0, 1.7, 1.7, 1.3, 1.1, 1.4, 1.1, 1.2, 1.3, 1.8, 1.3, 0.9, 0.7, 1.1, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [1350.8, 1077.0, 1158.7, 1589.3, 1250.8, 1142.1, 1314.3, 1461.5, 1419.2, 1291.3, 1796.4, 1344.8, 1261.1, 1442.6, 1412.5, 1368.6, 1126.8, 1369.9, 1427.7, 1392.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [3694.4, 3254.3, 3584.7, 4808.5, 3623.3, 3480.1, 3966.2, 4077.2, 3855.9, 3756.1, 4647.9, 3935.3, 3672.9, 4215.1, 4159.4, 2937.0, 2128.1, 2249.2, 2535.6, 2716.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [4961.9, 4190.0, 3395.0, 3904.5, 5168.4, 5283.3, 3776.8, 4592.2, 4980.3, 3895.2, 3229.1, 5587.9, 3512.8, 3764.1, 3815.1, 4883.8, 5640.3, 3810.6, 2634.8, 4369.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [4691.8, 3205.8, 2808.0, 2838.9, 5171.8, 5078.1, 3833.5, 4325.2, 5698.6, 3077.5, 3276.9, 5611.5, 3678.7, 3804.5, 4424.7, 4372.3, 4618.8, 3037.1, 1914.3, 3519.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [15850.9, 14071.7, 12183.2, 14437.0, 21245.3, 21733.7, 13100.8, 15790.9, 25760.4, 12988.5, 12286.7, 24179.4, 14890.8, 14507.7, 15570.6, 19444.8, 20839.0, 15228.2, 10319.8, 16734.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.7, 0.7, 1.0, 0.8, 0.6, 0.6, 0.8, 0.6, 1.2, 0.8, 0.6, 0.9, 0.7, 0.9, 0.9, 0.6, 1.0, 0.6, 0.4, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [766.9, 579.7, 486.5, 517.4, 753.2, 767.4, 511.4, 597.2, 685.4, 527.4, 442.3, 788.2, 512.9, 530.7, 493.7, 714.8, 759.7, 540.3, 374.5, 550.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1294.3, 1111.9, 1027.4, 1111.8, 1294.4, 1326.7, 1085.1, 1187.3, 1485.0, 1062.8, 967.3, 1468.7, 1085.0, 1049.9, 1137.1, 1110.5, 1320.4, 825.7, 570.7, 951.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [30156.0, 29602.0, 34049.5, 32478.5, 16138.3, 36963.7, 27462.0, 28833.2, 24830.5, 28509.6, 36749.2, 37154.3, 25616.2, 17567.9, 25817.5, 23554.5, 31648.3, 21315.3, 15626.0, 24978.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [26498.2, 25075.2, 29166.9, 23356.7, 16051.6, 30015.5, 26422.5, 24581.3, 15092.5, 22028.2, 29021.5, 24678.3, 16086.7, 16823.4, 18138.9, 14417.4, 21527.6, 12828.1, 14074.7, 23479.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [113983.9, 107944.6, 141142.8, 97621.7, 69509.1, 137994.0, 123401.9, 126136.1, 83053.3, 105315.7, 139504.5, 125132.4, 86544.2, 70082.3, 85353.8, 73859.1, 119380.1, 61817.3, 56080.0, 85702.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.0, 1.8, 1.6, 2.1, 0.8, 1.6, 1.5, 1.9, 1.2, 1.5, 1.6, 2.3, 1.3, 1.0, 1.2, 1.1, 1.2, 1.1, 0.7, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [19961.2, 17398.3, 25421.0, 15878.0, 10624.5, 27318.1, 18313.5, 19180.4, 13268.6, 18879.4, 27009.6, 21439.1, 13619.0, 11066.5, 13955.3, 12414.8, 23680.4, 11195.8, 9451.5, 13648.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [12564.4, 13720.0, 13550.5, 13094.5, 7941.2, 14420.5, 12837.2, 13877.5, 10101.3, 12066.2, 14632.8, 13831.8, 11618.9, 8816.9, 11633.8, 4963.2, 7775.5, 4598.5, 3807.2, 6031.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [12993.8, 10954.3, 10755.2, 17126.1, 11310.6, 10747.3, 11483.9, 11069.9, 13175.6, 10867.9, 15886.2, 12007.3, 12272.8, 13605.6, 12672.8, 12629.5, 10917.3, 14931.0, 12514.4, 12023.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [11531.8, 8227.8, 8802.4, 14288.9, 9279.8, 7810.5, 9940.7, 8172.7, 9423.7, 7689.0, 15458.6, 11702.8, 9621.3, 11955.1, 10908.1, 12139.7, 9182.3, 12235.2, 11257.5, 11488.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [55953.0, 42679.6, 42929.6, 79484.1, 47563.5, 45922.7, 53764.0, 46363.0, 49886.4, 46062.2, 74511.5, 55708.5, 49285.5, 58706.5, 50869.8, 53760.1, 44167.0, 61660.2, 52582.0, 53937.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.2, 1.2, 1.3, 1.8, 1.1, 1.1, 2.0, 1.4, 1.4, 1.0, 1.5, 1.0, 1.2, 1.5, 1.6, 1.4, 1.0, 1.1, 1.0, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [8515.9, 6320.8, 6266.6, 13250.7, 6500.2, 6243.1, 7064.1, 6596.4, 7713.7, 6294.9, 13376.3, 8894.4, 7249.8, 9294.1, 8116.6, 8577.9, 6553.9, 10579.5, 7918.0, 7756.9]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [4406.1, 3670.3, 3698.0, 5718.8, 4040.8, 3748.7, 4621.3, 3945.5, 4544.0, 3654.6, 5297.6, 4183.7, 4202.7, 5006.8, 4648.9, 3593.1, 2453.3, 3028.4, 2924.0, 2845.2]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [5559.5, 4755.3, 5611.7, 4907.9, 3010.7, 6546.2, 4983.8, 5147.5, 3651.3, 4495.0, 5869.1, 4892.4, 4528.4, 2841.0, 4355.1, 3771.7, 5679.1, 3206.5, 2501.3, 3525.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [4587.1, 4209.3, 5133.0, 3831.0, 2404.4, 5960.1, 4320.8, 4332.0, 3617.3, 3907.4, 5199.1, 3741.7, 3346.1, 2771.9, 3559.1, 2798.6, 4796.4, 2789.0, 2106.8, 3382.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [23151.0, 21534.7, 25536.3, 17586.5, 11426.5, 25108.7, 21051.3, 20021.8, 16697.7, 18741.8, 25049.0, 20788.5, 17063.8, 11806.7, 17382.6, 16123.3, 23609.2, 12021.5, 10553.9, 16710.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.3, 1.1, 0.7, 0.9, 0.4, 1.3, 0.6, 0.9, 0.8, 0.6, 0.8, 0.5, 0.8, 0.5, 0.8, 0.8, 0.7, 0.7, 0.5, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [3863.7, 3730.1, 4877.6, 3268.7, 2299.6, 5158.8, 3475.6, 3779.0, 3050.1, 3453.8, 5066.7, 3402.0, 3011.4, 2322.9, 3120.4, 2673.9, 4946.3, 2272.8, 2157.9, 2752.6]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1452.2, 1423.7, 1499.5, 1334.9, 850.0, 1737.6, 1295.8, 1440.3, 1126.4, 1280.6, 1611.8, 1290.6, 1235.2, 859.3, 1406.7, 982.4, 1327.2, 744.3, 579.2, 887.3]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 20
    line [7603.8, 8214.2, 8541.0, 9421.9, 10267.0, 8306.0, 10516.6, 8853.0, 6945.0, 16623.3, 14053.5, 8215.2, 10609.1, 10568.9, 8107.1, 6501.7, 9931.2, 7428.3, 8487.9, 9248.9]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [4239.5, 5652.2, 5401.4, 5568.3, 7243.3, 5880.9, 5426.4, 6397.5, 5642.4, 7676.5, 6739.4, 5493.7, 7796.6, 7370.3, 5571.7, 4447.7, 7405.0, 5004.2, 5925.3, 6489.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [12201.6, 12637.6, 12208.4, 13622.7, 20001.4, 11831.8, 16659.0, 18242.0, 12724.4, 21574.5, 20291.0, 13272.6, 20217.1, 19378.4, 13915.0, 13413.3, 18360.9, 11132.2, 13688.5, 18504.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [22665.0, 23928.6, 24130.6, 26528.1, 34816.8, 24168.5, 30079.5, 32102.5, 25986.4, 41894.6, 36327.5, 23787.5, 36360.2, 36103.6, 24552.8, 23125.5, 33421.9, 23099.2, 28276.4, 34621.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.8, 1.2, 1.2, 1.1, 1.3, 1.2, 1.7, 1.0, 1.1, 1.2, 1.6, 1.0, 1.0, 1.6, 1.1, 1.2, 0.8, 1.0, 1.1, 1.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [134.9, 156.6, 147.4, 150.4, 219.9, 171.8, 234.5, 199.3, 161.5, 251.6, 228.9, 154.6, 228.3, 246.4, 162.1, 158.3, 204.0, 142.2, 172.3, 193.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1523.0, 1981.0, 1839.2, 1954.4, 2499.2, 2269.8, 2703.6, 2316.3, 1979.7, 2599.4, 2790.5, 1842.5, 2753.7, 2908.2, 2113.8, 1924.8, 2464.7, 1884.4, 2085.8, 2856.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [4013.2, 3010.9, 3625.5, 3683.1, 2682.7, 2132.6, 2377.9, 3790.6, 2191.0, 2337.5, 3010.6, 2096.6, 2271.7, 2091.4, 2142.2, 3812.6, 2092.3, 2139.0, 2934.4, 2024.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [9183.5, 6611.0, 7545.9, 7161.2, 6873.3, 4754.1, 5729.9, 9050.0, 5564.9, 5989.6, 6142.0, 5197.3, 6428.6, 5303.3, 5242.0, 8678.7, 5223.4, 5272.5, 6207.4, 4818.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [17436.2, 14392.6, 16070.8, 19555.0, 18091.8, 13449.1, 15692.1, 19968.7, 16148.3, 15425.3, 16638.4, 14119.0, 16504.9, 13411.0, 14158.7, 18839.5, 13592.1, 10464.6, 15265.4, 12199.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.1, 0.8, 0.7, 0.6, 1.0, 0.9, 1.0, 0.8, 0.9, 0.8, 0.6, 0.9, 0.7, 0.7, 0.9, 1.0, 0.9, 0.9, 0.6, 0.8]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [256.6, 182.3, 191.4, 193.5, 174.2, 137.1, 153.7, 229.9, 144.6, 155.7, 166.6, 141.9, 144.5, 128.0, 151.2, 227.6, 139.0, 134.1, 150.3, 138.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1398.8, 959.0, 1053.2, 1079.4, 1094.3, 842.4, 900.9, 1327.9, 904.0, 1011.3, 949.3, 818.2, 971.9, 816.9, 816.9, 1440.6, 1099.2, 944.5, 975.4, 729.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [1351.8, 1028.8, 718.3, 745.1, 1315.9, 1361.2, 737.1, 1054.9, 1095.3, 784.0, 646.4, 1379.8, 785.1, 762.7, 754.7, 1362.1, 1404.0, 985.2, 672.9, 986.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [2494.4, 1653.1, 1265.2, 1253.0, 2296.1, 2455.3, 1238.3, 1892.6, 2193.6, 1479.1, 1380.9, 2791.7, 1540.3, 1595.8, 2047.8, 2239.4, 2266.5, 1318.4, 1030.6, 1599.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [4643.4, 4488.3, 3579.6, 3657.6, 5822.8, 5856.9, 3270.4, 4940.3, 5724.2, 3372.2, 3213.9, 6138.2, 4334.9, 3760.1, 4473.9, 5372.9, 6224.7, 3641.9, 3414.9, 4713.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [0.6, 0.5, 0.6, 0.5, 0.5, 0.5, 0.5, 0.4, 0.6, 0.5, 0.3, 0.5, 0.4, 0.5, 0.4, 0.5, 0.7, 0.4, 0.4, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [186.2, 158.3, 120.6, 121.0, 187.4, 190.3, 122.7, 153.2, 167.9, 123.1, 101.2, 197.2, 128.1, 126.9, 116.5, 177.5, 193.4, 141.6, 98.6, 143.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [402.3, 341.1, 268.6, 274.4, 397.9, 399.0, 258.8, 338.8, 399.2, 288.5, 207.0, 406.0, 293.6, 276.6, 288.1, 413.1, 488.6, 346.6, 255.8, 317.1]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 20
    line [793.1, 714.6, 725.1, 1140.9, 748.7, 703.3, 650.7, 805.7, 729.3, 708.1, 1156.5, 785.9, 733.5, 1130.5, 819.5, 662.6, 606.7, 730.8, 584.7, 640.7]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 20
    line [2001.0, 2575.8, 1591.6, 1440.0, 1358.2, 2680.3, 2105.6, 1697.1, 2543.4, 1484.2, 1797.3, 1622.8, 2689.6, 1488.0, 1540.9, 1713.2, 1071.0, 1210.9, 1130.1, 1558.7]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 20
    line [2226.6, 2332.0, 2272.6, 2440.0, 3506.1, 2495.5, 2415.1, 3209.8, 2355.8, 4144.5, 3210.7, 2497.9, 4181.4, 3018.0, 2496.4, 1975.3, 3614.9, 1967.8, 2558.7, 2804.3]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 20
    line [2624.0, 1826.4, 2409.4, 2651.5, 1919.8, 1432.4, 1560.1, 2502.7, 1458.8, 1452.3, 1997.8, 1443.3, 1577.8, 1287.2, 1421.0, 2293.2, 1230.2, 967.5, 1494.0, 1183.1]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 20
    line [45807.2, 32439.3, 33564.2, 55337.4, 39298.4, 33041.6, 44682.1, 39765.7, 42090.0, 33028.0, 59526.0, 46031.4, 39334.2, 48106.4, 44531.0, 39589.5, 33890.8, 42955.0, 44370.1, 45171.2]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 20
    line [2283.3, 2903.9, 1539.8, 1503.0, 1369.2, 3055.3, 2164.9, 1714.0, 2842.6, 1565.9, 1799.9, 1869.6, 2944.3, 1513.4, 1538.0, 2075.4, 1317.5, 1390.7, 1366.8, 1912.5]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 20
    line [2207.1, 1527.5, 1515.4, 2968.5, 1531.8, 1511.3, 1481.0, 1470.1, 1569.3, 1545.7, 2848.3, 2181.9, 1601.7, 2146.7, 1891.2, 2203.1, 1672.2, 2581.6, 2067.8, 1727.5]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 20
    line [2890.9, 2192.6, 1559.1, 1616.3, 2894.0, 2892.1, 1589.7, 2179.0, 2236.5, 1585.4, 1397.4, 2925.4, 1626.3, 1611.5, 1690.6, 2783.5, 2901.2, 1910.5, 1283.5, 2001.6]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 20
    line [17493.8, 14826.1, 15277.9, 22953.1, 15349.2, 13860.2, 18243.3, 16918.9, 15364.4, 15935.0, 20000.8, 19201.5, 17033.6, 21305.9, 22684.7, 18446.6, 13771.1, 25012.1, 17728.5, 19148.7]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 20
    line [10202.5, 6970.8, 8762.4, 9335.8, 7353.2, 4720.3, 5901.9, 9310.0, 7378.3, 6566.1, 7369.1, 6217.7, 7846.7, 4929.8, 7008.8, 8076.7, 5332.4, 5613.8, 6113.8, 4523.2]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 20
    line [251.6, 208.9, 250.4, 248.1, 203.2, 160.4, 153.2, 251.5, 162.9, 144.5, 209.2, 162.5, 149.7, 140.4, 158.9, 252.3, 141.7, 127.3, 182.5, 142.5]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 20
    line [11157.0, 6752.9, 6498.6, 5861.3, 11114.8, 11271.2, 5879.6, 6945.4, 7203.2, 5938.4, 4595.9, 11964.6, 5266.3, 6320.0, 5369.1, 8947.6, 9100.7, 4581.5, 3139.2, 4892.6]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 20
    line [1309.1, 1036.5, 1241.6, 1302.5, 1084.6, 854.4, 866.2, 1282.4, 852.1, 761.9, 1039.5, 864.1, 1112.6, 859.3, 876.2, 1241.2, 818.8, 820.5, 1025.7, 804.8]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 20
    line [1184.8, 1151.2, 1364.1, 941.9, 688.5, 1402.4, 1128.3, 1126.3, 896.8, 1118.7, 1366.6, 1180.5, 868.5, 669.5, 939.4, 829.8, 1288.3, 803.6, 770.9, 878.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [23462.1, 27107.7, 27832.2, 26197.0, 13505.2, 27248.4, 19243.9, 24279.6, 16912.9, 19280.3, 27237.1, 24260.9, 19607.6, 15879.8, 22521.8, 18942.5, 25820.4, 16174.0, 14733.1, 19062.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [8646.0, 11268.1, 11998.9, 8193.3, 5755.6, 10516.1, 9878.5, 11556.1, 6591.1, 9718.9, 10519.0, 10937.0, 7209.8, 6359.2, 8804.8, 8986.1, 9994.6, 6531.2, 5173.8, 7491.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [173314.8, 189758.3, 217468.5, 161706.7, 109322.6, 224142.3, 172399.5, 173705.7, 141007.8, 170558.0, 227368.9, 231966.6, 145170.2, 114197.8, 154843.1, 138852.2, 207380.3, 121483.4, 109534.9, 168418.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.4, 2.4, 1.6, 2.4, 0.9, 1.7, 1.5, 1.9, 1.0, 1.3, 1.5, 2.1, 1.7, 1.3, 1.1, 1.0, 1.5, 1.3, 1.0, 1.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [70400.8, 72616.1, 88573.3, 64140.9, 46636.2, 93005.2, 69257.9, 70287.9, 55984.1, 68337.2, 91545.0, 71931.7, 56839.2, 47269.3, 60087.8, 57974.0, 87520.0, 46703.0, 44988.4, 58984.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1019.3, 1061.0, 1076.3, 1101.3, 628.0, 1238.8, 987.1, 1206.4, 694.0, 986.6, 1189.9, 1270.1, 981.9, 679.6, 870.3, 685.9, 1004.8, 829.8, 603.0, 977.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [27885.9, 24935.9, 27500.9, 29629.5, 22195.4, 16005.6, 19539.6, 31228.3, 19500.8, 20841.1, 21973.5, 19464.1, 24314.9, 16346.5, 19960.2, 27315.1, 19563.9, 14486.5, 19120.6, 18852.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [5491.5, 4515.3, 5313.5, 5883.8, 6219.0, 4848.9, 4122.0, 5243.9, 4177.0, 4140.4, 4498.5, 3598.2, 4744.2, 3737.0, 3370.8, 5401.1, 3915.9, 3283.9, 4329.4, 3262.8]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [203204.0, 165009.0, 196486.3, 196944.2, 174158.1, 129659.5, 139062.3, 202704.0, 136950.0, 124464.5, 153583.7, 134046.2, 134024.0, 102414.9, 125801.8, 206322.6, 129861.0, 110811.5, 161274.7, 131433.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.8, 1.3, 1.1, 1.4, 1.7, 1.0, 1.5, 1.4, 1.6, 1.9, 1.1, 1.2, 2.3, 1.3, 1.0, 1.5, 1.4, 0.9, 1.2, 1.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [94418.2, 69019.5, 90228.2, 90289.1, 74934.2, 55376.2, 58155.0, 91464.2, 57126.8, 54971.9, 69619.8, 59039.4, 56198.1, 50291.9, 54659.0, 90179.3, 54045.3, 46720.4, 66175.0, 55319.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [1245.3, 1021.0, 1158.7, 1284.0, 993.9, 749.1, 886.9, 1126.8, 964.1, 979.0, 916.3, 701.3, 1170.9, 650.4, 704.7, 1227.3, 931.1, 751.6, 933.6, 710.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [17594.9, 19195.3, 21149.9, 15727.8, 9574.2, 22044.2, 17367.6, 18859.2, 13374.1, 18274.1, 21781.0, 19571.4, 17363.1, 9947.7, 13662.5, 11990.3, 21706.4, 12835.3, 8273.7, 18399.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [3358.0, 3454.0, 3719.1, 4971.1, 1715.6, 4167.7, 3442.5, 3279.1, 2237.6, 3045.0, 3878.4, 3463.3, 2532.1, 2282.9, 3464.3, 2171.0, 3403.5, 2313.9, 2057.3, 2724.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [121139.4, 123927.9, 148763.9, 111114.4, 68227.8, 149688.4, 120195.7, 124366.7, 90531.7, 115501.9, 144745.8, 128372.0, 93631.4, 75596.2, 105832.2, 88149.7, 145574.9, 81199.7, 75972.9, 110385.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.2, 1.9, 1.2, 1.5, 0.5, 1.4, 1.1, 1.5, 1.0, 1.0, 1.2, 1.7, 1.3, 0.5, 0.9, 0.9, 0.9, 1.0, 0.4, 1.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [51610.0, 54093.7, 67222.8, 45391.0, 33310.8, 68082.5, 51882.2, 50998.0, 39573.8, 50584.8, 67309.2, 50685.2, 40004.9, 34194.4, 44060.9, 39181.4, 64770.6, 32732.4, 33551.7, 41218.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [817.1, 816.7, 889.4, 892.7, 396.1, 995.0, 792.9, 945.3, 594.4, 782.8, 920.5, 1042.1, 732.8, 447.8, 646.2, 554.6, 881.3, 697.3, 374.4, 744.3]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 20
    line [7420.4, 6352.0, 8443.6, 5227.1, 3605.3, 9556.3, 6652.4, 6793.4, 4616.8, 6768.3, 8586.5, 6575.9, 4807.5, 4166.4, 5307.9, 3261.2, 6028.7, 2257.6, 2141.2, 2727.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [120648.0, 106676.5, 93746.0, 152704.6, 107319.1, 125286.1, 98698.4, 107996.6, 81969.4, 127082.2, 139216.3, 124077.6, 119040.3, 109852.7, 115886.5, 81753.6, 110521.7, 86786.3, 85829.9, 122469.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [4.5, 4.7, 3.9, 4.8, 4.0, 3.9, 4.3, 4.0, 3.9, 4.2, 4.1, 5.1, 4.1, 4.0, 4.1, 2.0, 3.0, 3.2, 2.6, 3.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [471065.8, 325182.0, 335080.1, 317619.4, 238640.1, 293954.0, 296401.2, 315801.1, 283081.4, 341945.1, 336756.0, 351175.1, 259013.8, 232303.0, 264581.3, 243918.9, 289372.9, 231339.6, 213488.1, 333861.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.4, 2.2, 2.1, 2.4, 1.7, 1.9, 1.9, 2.0, 1.6, 2.0, 1.8, 2.3, 1.9, 1.8, 2.0, 1.1, 1.5, 1.9, 1.7, 2.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [173883.9, 198837.5, 197169.9, 176141.0, 120369.7, 184667.7, 190653.8, 191781.2, 167228.6, 165986.4, 179285.6, 234293.6, 120614.5, 124166.8, 154279.5, 122105.3, 160486.9, 123832.1, 124226.8, 167894.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [2.4, 2.3, 2.2, 2.3, 2.2, 2.3, 2.1, 2.2, 1.5, 2.1, 2.1, 3.1, 1.6, 2.0, 2.2, 0.9, 1.3, 1.5, 1.2, 1.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [47742.0, 44568.5, 56047.4, 51371.6, 31062.0, 51939.0, 44359.8, 48879.2, 28185.7, 53806.1, 46071.8, 54944.3, 36553.7, 29337.0, 29517.9, 39155.9, 45200.4, 26304.1, 22684.1, 36898.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [4.4, 4.2, 3.4, 5.0, 4.0, 3.4, 3.7, 4.2, 3.2, 3.5, 4.6, 4.6, 3.7, 4.0, 2.5, 2.1, 2.5, 2.9, 2.8, 2.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [133047.6, 117560.2, 118695.0, 114562.9, 89430.4, 135459.6, 108601.9, 97634.3, 84096.2, 118572.0, 121721.7, 127131.0, 100737.8, 92907.7, 97594.8, 67181.7, 117324.5, 94095.1, 70222.3, 108351.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.1, 1.9, 1.5, 2.4, 1.5, 1.6, 1.6, 1.7, 1.3, 1.7, 1.7, 2.2, 1.6, 1.7, 1.1, 1.1, 1.2, 1.4, 1.5, 1.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [60508.7, 59375.2, 59684.9, 65271.0, 43670.5, 62612.6, 63079.9, 56979.7, 56436.3, 51921.3, 67334.6, 64062.0, 54416.3, 44868.5, 53934.4, 42590.7, 61559.0, 48402.7, 48270.9, 61869.7]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [2.3, 2.1, 1.8, 2.7, 1.9, 1.8, 2.0, 1.9, 1.1, 1.8, 1.8, 2.5, 1.8, 1.8, 1.1, 0.8, 0.9, 1.1, 1.2, 1.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [13079.7, 12967.9, 15622.1, 10816.3, 9844.3, 7297.2, 10276.7, 16305.2, 7661.1, 8940.7, 12264.6, 7028.8, 12836.5, 10209.3, 8149.3, 13862.0, 6477.0, 7058.2, 11155.9, 9108.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [3.9, 3.3, 3.0, 3.3, 2.7, 2.0, 2.6, 3.6, 2.2, 4.3, 3.0, 1.9, 4.4, 3.2, 1.9, 2.9, 1.6, 2.2, 1.7, 1.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [41601.7, 34221.7, 41619.1, 37420.8, 36896.2, 26188.3, 38151.4, 42815.3, 30981.7, 28369.1, 29882.6, 26709.4, 34546.2, 29576.0, 26106.5, 39043.8, 29262.8, 25063.7, 30349.1, 27689.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.9, 1.4, 1.1, 1.1, 1.2, 0.8, 1.0, 1.3, 0.9, 1.9, 1.1, 0.9, 1.9, 1.0, 0.9, 1.4, 1.0, 1.1, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [25697.9, 14219.8, 18890.0, 23217.4, 20083.0, 12182.2, 14931.5, 19103.5, 14632.3, 15638.6, 17288.0, 15193.0, 22498.0, 11860.1, 12215.0, 20068.9, 15874.1, 13592.8, 13688.1, 11571.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [2.1, 1.4, 1.1, 1.3, 1.2, 0.9, 1.1, 1.7, 1.0, 2.1, 1.2, 0.9, 2.2, 1.3, 0.9, 1.0, 0.6, 0.8, 0.7, 0.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [102628.5, 85180.6, 81629.4, 140739.4, 106886.3, 94110.1, 116426.7, 99179.1, 107352.2, 91967.4, 149446.5, 110763.5, 104691.2, 129561.1, 108932.8, 102034.6, 83291.8, 118616.9, 102825.4, 110194.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [9488.7, 6726.8, 10757.8, 12077.7, 10604.2, 11133.1, 7768.2, 13254.5, 10204.1, 9773.0, 12185.9, 8569.1, 7696.3, 13806.8, 9021.7, 9012.2, 6483.4, 9318.5, 10511.9, 9600.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [200550.8, 180814.3, 164834.8, 286106.9, 179156.6, 161218.7, 204597.6, 175874.7, 191720.5, 163368.4, 259460.6, 194749.6, 179212.5, 226465.4, 189757.1, 180504.1, 171557.1, 249649.0, 218114.1, 205718.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.5, 1.3, 1.5, 1.5, 1.8, 1.5, 1.8, 2.0, 1.9, 1.2, 1.8, 1.8, 1.5, 2.3, 2.1, 1.4, 1.0, 1.2, 1.5, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [44072.2, 36388.5, 40088.4, 57554.4, 38612.3, 41867.6, 36226.7, 38258.7, 40004.7, 37970.5, 58099.8, 41783.6, 39737.3, 45533.8, 39848.3, 43397.5, 40323.2, 53701.6, 52887.0, 45245.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [2878.1, 2756.5, 2964.0, 5051.2, 4118.4, 4008.9, 4161.1, 3852.6, 3956.5, 3210.1, 4908.3, 2912.9, 3990.1, 4981.7, 4327.2, 2723.1, 2138.6, 2206.0, 2496.8, 3014.8]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [39252.1, 26988.1, 35414.2, 39659.3, 31510.1, 22175.4, 26815.0, 36512.7, 26274.4, 25318.4, 28542.7, 23445.0, 29856.0, 23210.4, 22184.4, 41271.2, 27377.7, 22873.0, 26234.4, 23502.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [3473.1, 2596.8, 3258.6, 3516.4, 4370.5, 2032.2, 2263.1, 3236.9, 2736.7, 3467.7, 2868.8, 2021.3, 2299.5, 2062.5, 2098.5, 3202.3, 2191.9, 2950.4, 2335.1, 1954.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [80467.3, 57165.5, 73986.9, 74720.3, 66495.2, 45233.6, 50163.7, 70733.9, 49577.4, 47975.2, 54138.0, 46726.0, 50095.6, 45925.8, 46588.0, 83608.4, 51740.4, 42528.4, 58812.6, 44526.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.6, 1.1, 0.9, 1.3, 1.4, 0.9, 0.9, 1.2, 1.0, 2.0, 0.9, 0.9, 1.9, 1.2, 0.9, 1.6, 1.1, 1.3, 0.9, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [20767.6, 13962.4, 19474.5, 19492.3, 17441.8, 13251.5, 13531.0, 19209.6, 13683.8, 12513.7, 14781.4, 13026.8, 11927.2, 10951.0, 12331.9, 19908.0, 11746.9, 11491.5, 14061.9, 11633.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [928.2, 680.1, 891.5, 1067.4, 830.0, 582.8, 620.6, 841.3, 659.3, 698.3, 704.0, 593.6, 713.2, 548.1, 598.4, 1054.3, 647.8, 634.4, 603.4, 551.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [10647.5, 13235.2, 8908.7, 8081.1, 8692.2, 14471.5, 11021.7, 7389.6, 12213.1, 8189.3, 9517.0, 10127.7, 11478.3, 7189.1, 8328.6, 9891.9, 5491.8, 7787.8, 6499.8, 9036.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [1130.3, 1348.3, 898.2, 804.7, 899.4, 1415.7, 1122.5, 939.3, 1213.2, 811.3, 980.6, 1059.8, 1322.0, 801.7, 880.5, 926.9, 575.1, 743.1, 751.8, 877.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [27366.3, 36150.4, 25133.2, 23823.8, 21533.8, 35944.7, 25335.1, 24057.2, 35101.0, 23578.8, 27789.6, 28264.4, 35011.2, 22939.8, 24986.3, 27777.5, 17685.5, 24935.0, 23275.5, 26518.9]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.5, 1.1, 1.2, 0.8, 1.0, 1.2, 1.6, 1.5, 0.6, 0.8, 0.8, 1.7, 1.3, 0.9, 0.9, 0.8, 0.4, 0.8, 1.0, 0.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [7448.8, 10234.8, 6487.2, 6417.6, 5541.0, 10403.0, 7321.9, 6158.2, 10043.6, 6318.7, 7822.3, 6951.5, 10128.0, 6276.2, 6470.0, 6955.3, 4843.5, 5638.2, 5169.7, 7122.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [291.6, 322.2, 231.8, 212.3, 222.5, 406.5, 291.2, 254.1, 281.7, 214.5, 234.0, 282.4, 344.7, 218.7, 229.8, 254.2, 149.8, 195.8, 217.2, 287.1]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 20
    line [415.1, 350.4, 352.5, 597.7, 371.7, 349.9, 317.1, 351.3, 375.5, 364.7, 617.3, 405.7, 378.3, 405.4, 370.7, 416.4, 375.5, 556.7, 434.1, 444.0]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 20
    line [3620.9, 4338.4, 4640.8, 2656.9, 1976.9, 4848.1, 3683.3, 4374.2, 3152.7, 3062.9, 4623.3, 3983.4, 3080.0, 1937.3, 3181.8, 2309.6, 3891.6, 2408.0, 1661.1, 2893.9]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 20
    line [1686.4, 1638.8, 2317.7, 1299.2, 1015.4, 2348.3, 1653.1, 1666.7, 1297.4, 1641.1, 2307.9, 1635.7, 1278.5, 1078.0, 1367.7, 1207.4, 2297.0, 1071.7, 1123.6, 1360.7]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 20
    line [1803.6, 1229.0, 934.3, 972.0, 1856.8, 1820.7, 980.0, 1221.1, 1237.0, 977.6, 808.9, 1908.5, 932.6, 984.3, 923.3, 1603.8, 1632.6, 1191.8, 789.3, 1157.1]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 20
    line [22.6, 30.2, 30.7, 29.4, 37.2, 30.3, 26.9, 33.0, 31.8, 41.1, 33.0, 29.4, 41.5, 37.5, 30.0, 22.5, 34.7, 23.8, 28.6, 26.3]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 20
    line [221.9, 228.0, 259.8, 179.1, 141.0, 259.5, 218.4, 221.6, 171.2, 216.9, 259.3, 213.5, 175.8, 149.2, 192.0, 148.6, 220.5, 113.3, 114.1, 143.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 20
    line [724842.7, 632002.3, 584169.5, 555454.3, 771090.6, 770625.3, 548262.7, 690391.6, 809840.5, 530878.7, 440034.9, 806572.9, 790662.2, 593392.1, 703737.8, 719273.6, 888162.0, 685152.4, 485633.9, 729341.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 20
    line [446844.8, 381898.4, 341546.6, 324406.5, 461319.6, 474785.2, 327075.6, 409723.8, 481168.6, 319633.3, 261390.7, 500557.4, 449654.1, 347876.9, 429341.8, 438305.9, 542412.8, 401158.7, 287568.3, 422097.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 20
    line [1192075.0, 1035528.5, 933528.3, 876601.4, 1274072.0, 1284084.0, 876023.6, 1060634.4, 1314601.3, 854724.8, 722631.8, 1328608.6, 1258134.2, 913754.3, 1043418.3, 1182095.1, 1420267.0, 1154866.7, 785883.1, 1179971.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.0, 2.4, 3.4, 2.1, 1.7, 1.9, 2.3, 1.7, 2.3, 1.7, 2.0, 1.8, 2.7, 2.5, 2.4, 1.7, 1.9, 1.5, 1.8, 1.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 20
    line [12791.7, 9114.9, 8878.9, 9617.6, 14439.6, 12513.5, 8021.6, 11076.7, 10758.7, 7853.4, 7068.8, 12861.7, 10194.0, 8185.9, 8221.4, 12477.6, 14032.9, 9224.4, 6314.6, 9123.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [645.1, 534.3, 573.6, 479.2, 615.5, 644.0, 514.3, 526.2, 539.1, 472.7, 365.2, 623.0, 803.7, 533.1, 709.9, 560.2, 643.4, 427.1, 359.9, 413.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 20
    line [74141.3, 87476.1, 84161.5, 89554.3, 119433.3, 86457.6, 92287.5, 102747.9, 84358.1, 131477.1, 105942.1, 86445.2, 122101.8, 116514.8, 88208.9, 81766.3, 122402.7, 81228.6, 104105.7, 102493.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 20
    line [45256.4, 50046.8, 49322.3, 50108.7, 71688.0, 50499.9, 52367.4, 61298.0, 49603.1, 76021.1, 61624.0, 49148.9, 74132.5, 68291.0, 49555.1, 47714.9, 73210.4, 46337.2, 61509.9, 58531.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 20
    line [131246.7, 150494.7, 148912.6, 153193.6, 216462.7, 151653.4, 155476.4, 178621.8, 152353.9, 244061.9, 179982.4, 149161.3, 220416.1, 206435.4, 152311.6, 144886.9, 223869.7, 144230.1, 190612.6, 181008.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 20
    line [1.1, 1.7, 1.6, 1.7, 1.7, 1.7, 2.2, 1.8, 1.1, 2.0, 1.9, 1.6, 1.5, 2.0, 1.9, 1.5, 1.3, 0.7, 1.0, 1.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 20
    line [6298.8, 8037.8, 8243.5, 7799.5, 13207.4, 8005.1, 7400.5, 10232.9, 8804.2, 13238.7, 10202.8, 8393.7, 13538.8, 11554.5, 8788.2, 7262.1, 13522.2, 7001.7, 8965.4, 7867.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [212.0, 247.3, 265.7, 281.3, 333.0, 271.9, 288.1, 305.3, 245.1, 407.4, 292.9, 263.1, 369.6, 356.2, 264.1, 231.3, 344.3, 173.3, 237.1, 256.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 20
    line [28196.6, 22145.1, 24177.6, 24074.5, 21318.8, 16577.7, 17188.5, 24375.9, 16690.2, 16040.9, 20149.7, 16210.4, 21715.7, 14943.5, 16164.2, 24567.7, 16763.7, 15268.2, 19729.0, 16712.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 20
    line [13119.1, 10001.6, 12045.1, 12819.1, 10194.5, 8062.6, 8268.7, 12383.5, 8015.6, 7778.1, 9526.1, 8075.2, 8791.6, 7409.7, 7835.7, 12280.3, 7553.3, 7636.0, 9825.9, 7632.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 20
    line [62105.4, 44490.1, 53915.7, 58410.4, 49720.1, 38295.3, 41351.2, 58957.4, 37506.4, 35526.8, 43078.9, 36185.0, 43601.8, 33301.6, 36549.5, 57499.1, 38465.7, 29195.2, 44194.2, 36511.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 20
    line [2.0, 1.1, 0.7, 1.0, 1.3, 0.8, 0.8, 1.4, 0.8, 1.8, 0.8, 0.8, 2.7, 0.7, 0.8, 1.7, 1.2, 1.0, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 20
    line [12840.1, 8042.8, 11595.4, 11447.1, 8752.3, 6323.6, 7390.0, 12411.7, 8124.4, 7780.6, 6926.3, 7145.5, 9705.6, 5589.4, 6264.5, 11185.2, 6115.2, 5478.3, 7212.5, 6541.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 20
    line [286.6, 190.4, 223.4, 234.4, 190.6, 160.6, 151.0, 236.2, 155.3, 141.4, 175.3, 141.7, 186.8, 129.6, 147.0, 263.4, 151.9, 113.7, 160.9, 124.3]
```
