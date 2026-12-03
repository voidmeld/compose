# Compose performance

Latest: `07d63b3705eb82cbed810c2cd6077029d86cc565` on 2026-12-03T184046Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 7.24 ms | 7.46 ms | +30.6% |
| animate-many/memory/mounted | 2230 KiB | 2230 KiB | -0.7% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animate-many/plain | 1.61 ms | 1.71 ms | +24.6% |
| animated-navigation.extreme/compose/burst | 6.37 ms | 6.54 ms | +42.6% |
| animated-navigation.extreme/compose/cold | 9.67 ms | 13.05 ms | +4.9% |
| animated-navigation.extreme/compose/counts | 69.83 ms | 69.83 ms | +38.1% |
| animated-navigation.extreme/compose/settle | 0.9 µs | 1.2 µs | -32.1% |
| animated-navigation.extreme/compose/steady | 27.08 ms | 27.62 ms | +45.3% |
| animated-navigation.extreme/compose/teardown | 2.05 ms | 2.43 ms | -16.4% |
| animated-navigation.extreme/memory/mounted | 7101 KiB | 7101 KiB | -0.1% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.extreme/plain/burst | 1.09 ms | 1.14 ms | +45.9% |
| animated-navigation.extreme/plain/cold | 4.86 ms | 6.62 ms | +24.1% |
| animated-navigation.extreme/plain/settle | 0.6 µs | 1.0 µs | -32.5% |
| animated-navigation.extreme/plain/steady | 14.08 ms | 14.50 ms | +46.4% |
| animated-navigation.extreme/plain/teardown | 2.96 ms | 3.28 ms | -2.2% |
| animated-navigation.large/compose/burst | 4.14 ms | 4.33 ms | +28.4% |
| animated-navigation.large/compose/cold | 5.66 ms | 9.46 ms | +17.3% |
| animated-navigation.large/compose/counts | 68.49 ms | 68.49 ms | +38.3% |
| animated-navigation.large/compose/settle | 1.3 µs | 1.7 µs | -8.8% |
| animated-navigation.large/compose/steady | 28.78 ms | 30.51 ms | +31.6% |
| animated-navigation.large/compose/teardown | 1.47 ms | 1.67 ms | +7.6% |
| animated-navigation.large/memory/mounted | 3554 KiB | 3554 KiB | +0.0% |
| animated-navigation.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| animated-navigation.large/plain/burst | 651.7 µs | 693.9 µs | +28.6% |
| animated-navigation.large/plain/cold | 3.07 ms | 4.78 ms | +46.0% |
| animated-navigation.large/plain/settle | 0.8 µs | 1.2 µs | +4.1% |
| animated-navigation.large/plain/steady | 8.33 ms | 8.48 ms | +28.7% |
| animated-navigation.large/plain/teardown | 1.31 ms | 1.54 ms | +20.3% |
| animated-navigation.medium/compose/burst | 1.02 ms | 1.04 ms | +1.2% |
| animated-navigation.medium/compose/cold | 1.53 ms | 3.04 ms | +22.5% |
| animated-navigation.medium/compose/counts | 19.01 ms | 19.01 ms | -2.0% |
| animated-navigation.medium/compose/settle | 0.7 µs | 1.6 µs | +44.0% |
| animated-navigation.medium/compose/steady | 7.86 ms | 7.91 ms | -0.3% |
| animated-navigation.medium/compose/teardown | 360.2 µs | 417.5 µs | +35.9% |
| animated-navigation.medium/memory/mounted | 1183 KiB | 1183 KiB | +0.0% |
| animated-navigation.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| animated-navigation.medium/plain/burst | 174.1 µs | 232.8 µs | -6.9% |
| animated-navigation.medium/plain/cold | 499.9 µs | 1.55 ms | -10.8% |
| animated-navigation.medium/plain/settle | 0.4 µs | 0.6 µs | +17.9% |
| animated-navigation.medium/plain/steady | 2.17 ms | 2.21 ms | -1.2% |
| animated-navigation.medium/plain/teardown | 161.0 µs | 306.3 µs | +4.3% |
| branch-swap/compose | 2.97 ms | 5.43 ms | -27.8% |
| branch-swap/memory/mounted | 24 KiB | 24 KiB | +0.0% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | — |
| branch-swap/plain | 2.37 ms | 3.20 ms | -19.9% |
| cold-mount-100/compose | 607.6 µs | 867.8 µs | -24.1% |
| cold-mount-100/memory/mounted | 2404 KiB | 2404 KiB | +0.3% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 693.5 µs | 856.7 µs | +63.1% |
| cold-mount-1000/compose | 6.24 ms | 10.22 ms | -16.5% |
| cold-mount-1000/memory/mounted | 23552 KiB | 23552 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 8 KiB | 8 KiB | — |
| cold-mount-1000/plain | 3.74 ms | 7.86 ms | -34.4% |
| cold-mount-10000/compose | 68.21 ms | 134.81 ms | -26.3% |
| cold-mount-10000/memory/mounted | 237273 KiB | 237273 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-10000/plain | 51.37 ms | 119.98 ms | -39.8% |
| data-grid.extreme/compose/burst | 827.61 ms | 877.71 ms | +27.4% |
| data-grid.extreme/compose/cold | 488.25 ms | 542.27 ms | +29.0% |
| data-grid.extreme/compose/counts | 1175.10 ms | 1175.10 ms | +8.9% |
| data-grid.extreme/compose/settle | 2.1 µs | 3.0 µs | -7.0% |
| data-grid.extreme/compose/steady | 11.14 ms | 12.59 ms | +6.0% |
| data-grid.extreme/compose/teardown | 1.45 ms | 3.43 ms | +41.5% |
| data-grid.extreme/memory/mounted | 30541 KiB | 30541 KiB | -0.0% |
| data-grid.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| data-grid.extreme/plain/burst | 708.19 ms | 814.29 ms | +20.3% |
| data-grid.extreme/plain/cold | 446.57 ms | 463.09 ms | +20.9% |
| data-grid.extreme/plain/settle | 2.8 µs | 3.2 µs | +12.9% |
| data-grid.extreme/plain/steady | 14.10 ms | 16.33 ms | +1.7% |
| data-grid.extreme/plain/teardown | 403.5 µs | 619.3 µs | +11.3% |
| data-grid.large/compose/burst | 160.63 ms | 170.34 ms | +25.1% |
| data-grid.large/compose/cold | 88.32 ms | 101.45 ms | +30.6% |
| data-grid.large/compose/counts | 252.86 ms | 252.86 ms | +17.5% |
| data-grid.large/compose/settle | 2.3 µs | 2.7 µs | -10.4% |
| data-grid.large/compose/steady | 11.58 ms | 16.30 ms | +15.1% |
| data-grid.large/compose/teardown | 667.9 µs | 748.1 µs | +19.3% |
| data-grid.large/memory/mounted | 7136 KiB | 7136 KiB | -0.1% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.large/plain/burst | 127.04 ms | 139.60 ms | +25.6% |
| data-grid.large/plain/cold | 76.21 ms | 87.06 ms | +24.9% |
| data-grid.large/plain/settle | 3.1 µs | 3.3 µs | +0.0% |
| data-grid.large/plain/steady | 12.20 ms | 14.43 ms | +34.7% |
| data-grid.large/plain/teardown | 203.3 µs | 291.0 µs | -1.6% |
| data-grid.medium/compose/burst | 52.38 ms | 57.11 ms | +37.7% |
| data-grid.medium/compose/cold | 27.78 ms | 29.70 ms | +24.7% |
| data-grid.medium/compose/counts | 99.48 ms | 99.48 ms | +25.1% |
| data-grid.medium/compose/settle | 2.0 µs | 2.7 µs | +19.1% |
| data-grid.medium/compose/steady | 10.01 ms | 15.01 ms | +38.0% |
| data-grid.medium/compose/teardown | 272.8 µs | 482.9 µs | +38.1% |
| data-grid.medium/memory/mounted | 3735 KiB | 3735 KiB | +0.0% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.medium/plain/burst | 41.06 ms | 43.82 ms | +26.9% |
| data-grid.medium/plain/cold | 25.97 ms | 27.62 ms | +28.7% |
| data-grid.medium/plain/settle | 1.8 µs | 2.4 µs | +39.7% |
| data-grid.medium/plain/steady | 7.32 ms | 9.11 ms | +44.3% |
| data-grid.medium/plain/teardown | 80.1 µs | 225.2 µs | +17.5% |
| dense-dashboard.extreme/compose/burst | 16.73 ms | 22.39 ms | +14.5% |
| dense-dashboard.extreme/compose/cold | 556.3 µs | 879.4 µs | +20.9% |
| dense-dashboard.extreme/compose/counts | 26.34 ms | 26.34 ms | +31.0% |
| dense-dashboard.extreme/compose/settle | 1.4 µs | 2.5 µs | +0.1% |
| dense-dashboard.extreme/compose/steady | 915.4 µs | 926.2 µs | +24.0% |
| dense-dashboard.extreme/compose/teardown | 570.6 µs | 839.9 µs | +17.9% |
| dense-dashboard.extreme/memory/mounted | 1346 KiB | 1346 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 6.80 ms | 8.62 ms | +13.5% |
| dense-dashboard.extreme/plain/cold | 240.7 µs | 472.6 µs | +29.5% |
| dense-dashboard.extreme/plain/settle | 0.9 µs | 1.6 µs | +27.9% |
| dense-dashboard.extreme/plain/steady | 138.8 µs | 141.8 µs | +23.0% |
| dense-dashboard.extreme/plain/teardown | 229.4 µs | 283.6 µs | +31.3% |
| dense-dashboard.large/compose/burst | 8.82 ms | 11.89 ms | +15.3% |
| dense-dashboard.large/compose/cold | 352.1 µs | 664.0 µs | -3.0% |
| dense-dashboard.large/compose/counts | 17.13 ms | 17.13 ms | +13.2% |
| dense-dashboard.large/compose/settle | 1.0 µs | 2.2 µs | -26.2% |
| dense-dashboard.large/compose/steady | 960.9 µs | 980.0 µs | +29.7% |
| dense-dashboard.large/compose/teardown | 300.4 µs | 608.9 µs | +11.9% |
| dense-dashboard.large/memory/mounted | 707 KiB | 707 KiB | -1.1% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.large/plain/burst | 3.77 ms | 5.80 ms | +63.8% |
| dense-dashboard.large/plain/cold | 146.8 µs | 842.5 µs | -41.8% |
| dense-dashboard.large/plain/settle | 0.9 µs | 1.7 µs | +46.9% |
| dense-dashboard.large/plain/steady | 146.8 µs | 165.0 µs | +27.8% |
| dense-dashboard.large/plain/teardown | 105.8 µs | 241.9 µs | -1.4% |
| dense-dashboard.medium/compose/burst | 2.10 ms | 3.54 ms | -4.8% |
| dense-dashboard.medium/compose/cold | 177.1 µs | 513.8 µs | +16.6% |
| dense-dashboard.medium/compose/counts | 4.06 ms | 4.06 ms | -5.7% |
| dense-dashboard.medium/compose/settle | 0.6 µs | 0.7 µs | +7.7% |
| dense-dashboard.medium/compose/steady | 726.3 µs | 773.6 µs | +0.6% |
| dense-dashboard.medium/compose/teardown | 92.8 µs | 154.6 µs | -1.2% |
| dense-dashboard.medium/memory/mounted | 346 KiB | 346 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| dense-dashboard.medium/plain/burst | 1.21 ms | 2.09 ms | +24.9% |
| dense-dashboard.medium/plain/cold | 71.5 µs | 174.7 µs | +1.6% |
| dense-dashboard.medium/plain/settle | 0.5 µs | 0.6 µs | +9.1% |
| dense-dashboard.medium/plain/steady | 111.8 µs | 116.6 µs | +1.9% |
| dense-dashboard.medium/plain/teardown | 34.6 µs | 55.6 µs | +0.9% |
| entities-identity-churn-10.extreme/compose/burst | 47.99 ms | 64.38 ms | -3.4% |
| entities-identity-churn-10.extreme/compose/cold | 27.67 ms | 44.08 ms | -5.8% |
| entities-identity-churn-10.extreme/compose/counts | 167.31 ms | 167.31 ms | -10.1% |
| entities-identity-churn-10.extreme/compose/settle | 1.9 µs | 3.1 µs | -20.9% |
| entities-identity-churn-10.extreme/compose/steady | 50.13 ms | 56.12 ms | -6.4% |
| entities-identity-churn-10.extreme/compose/teardown | 1.21 ms | 2.48 ms | -3.2% |
| entities-identity-churn-10.extreme/memory/mounted | 4620 KiB | 4620 KiB | -0.2% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.extreme/plain/burst | 15.21 ms | 23.39 ms | -5.6% |
| entities-identity-churn-10.extreme/plain/cold | 7.04 ms | 18.93 ms | -16.0% |
| entities-identity-churn-10.extreme/plain/settle | 1.8 µs | 2.6 µs | -2.7% |
| entities-identity-churn-10.extreme/plain/steady | 30.32 ms | 36.80 ms | -2.1% |
| entities-identity-churn-10.extreme/plain/teardown | 369.7 µs | 490.2 µs | -6.1% |
| entities-identity-churn-10.large/compose/burst | 12.56 ms | 19.20 ms | +24.2% |
| entities-identity-churn-10.large/compose/cold | 10.79 ms | 16.57 ms | +33.3% |
| entities-identity-churn-10.large/compose/counts | 49.32 ms | 49.32 ms | +14.0% |
| entities-identity-churn-10.large/compose/settle | 1.3 µs | 2.5 µs | -44.7% |
| entities-identity-churn-10.large/compose/steady | 13.81 ms | 19.64 ms | +22.7% |
| entities-identity-churn-10.large/compose/teardown | 342.0 µs | 440.2 µs | +2.2% |
| entities-identity-churn-10.large/memory/mounted | 1891 KiB | 1891 KiB | +0.4% |
| entities-identity-churn-10.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn-10.large/plain/burst | 4.32 ms | 6.10 ms | +2.1% |
| entities-identity-churn-10.large/plain/cold | 2.20 ms | 6.03 ms | -3.6% |
| entities-identity-churn-10.large/plain/settle | 0.8 µs | 1.3 µs | -29.8% |
| entities-identity-churn-10.large/plain/steady | 8.60 ms | 11.02 ms | +25.1% |
| entities-identity-churn-10.large/plain/teardown | 104.3 µs | 124.1 µs | +9.1% |
| entities-identity-churn-10.medium/compose/burst | 5.83 ms | 10.24 ms | +1.3% |
| entities-identity-churn-10.medium/compose/cold | 4.38 ms | 9.86 ms | -11.9% |
| entities-identity-churn-10.medium/compose/counts | 29.30 ms | 29.30 ms | +7.8% |
| entities-identity-churn-10.medium/compose/settle | 1.0 µs | 16.7 µs | +24.7% |
| entities-identity-churn-10.medium/compose/steady | 6.59 ms | 9.78 ms | +9.6% |
| entities-identity-churn-10.medium/compose/teardown | 178.2 µs | 287.3 µs | +9.4% |
| entities-identity-churn-10.medium/memory/mounted | 1024 KiB | 1024 KiB | +0.0% |
| entities-identity-churn-10.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 1.87 ms | 3.70 ms | +14.4% |
| entities-identity-churn-10.medium/plain/cold | 1.17 ms | 2.55 ms | +19.3% |
| entities-identity-churn-10.medium/plain/settle | 0.7 µs | 1.1 µs | +9.5% |
| entities-identity-churn-10.medium/plain/steady | 4.16 ms | 6.20 ms | -0.5% |
| entities-identity-churn-10.medium/plain/teardown | 43.5 µs | 57.6 µs | -0.3% |
| entities-identity-churn-50.extreme/compose/burst | 39.62 ms | 66.30 ms | +28.6% |
| entities-identity-churn-50.extreme/compose/cold | 25.96 ms | 54.00 ms | +16.3% |
| entities-identity-churn-50.extreme/compose/counts | 354.87 ms | 354.87 ms | +57.8% |
| entities-identity-churn-50.extreme/compose/settle | 2.2 µs | 2.6 µs | -4.9% |
| entities-identity-churn-50.extreme/compose/steady | 130.39 ms | 173.44 ms | +13.9% |
| entities-identity-churn-50.extreme/compose/teardown | 1.14 ms | 1.70 ms | +12.5% |
| entities-identity-churn-50.extreme/memory/mounted | 4850 KiB | 4850 KiB | +5.0% |
| entities-identity-churn-50.extreme/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| entities-identity-churn-50.extreme/plain/burst | 15.05 ms | 26.05 ms | +27.0% |
| entities-identity-churn-50.extreme/plain/cold | 7.32 ms | 19.17 ms | +4.1% |
| entities-identity-churn-50.extreme/plain/settle | 2.2 µs | 3.0 µs | +1.9% |
| entities-identity-churn-50.extreme/plain/steady | 55.02 ms | 79.40 ms | +18.1% |
| entities-identity-churn-50.extreme/plain/teardown | 340.4 µs | 671.8 µs | +32.3% |
| entities-identity-churn-50.large/compose/burst | 15.07 ms | 19.44 ms | -6.4% |
| entities-identity-churn-50.large/compose/cold | 12.05 ms | 24.41 ms | +9.5% |
| entities-identity-churn-50.large/compose/counts | 109.90 ms | 109.90 ms | -10.2% |
| entities-identity-churn-50.large/compose/settle | 1.7 µs | 2.2 µs | -27.4% |
| entities-identity-churn-50.large/compose/steady | 49.52 ms | 71.26 ms | -7.8% |
| entities-identity-churn-50.large/compose/teardown | 421.4 µs | 520.8 µs | -10.1% |
| entities-identity-churn-50.large/memory/mounted | 1999 KiB | 1999 KiB | +0.8% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.large/plain/burst | 5.49 ms | 8.56 ms | +3.1% |
| entities-identity-churn-50.large/plain/cold | 3.08 ms | 8.75 ms | +0.8% |
| entities-identity-churn-50.large/plain/settle | 1.2 µs | 2.2 µs | -23.2% |
| entities-identity-churn-50.large/plain/steady | 22.19 ms | 32.18 ms | -1.7% |
| entities-identity-churn-50.large/plain/teardown | 126.7 µs | 306.3 µs | -12.5% |
| entities-identity-churn-50.medium/compose/burst | 8.99 ms | 13.30 ms | +11.9% |
| entities-identity-churn-50.medium/compose/cold | 5.48 ms | 12.20 ms | +19.6% |
| entities-identity-churn-50.medium/compose/counts | 58.82 ms | 58.82 ms | +9.7% |
| entities-identity-churn-50.medium/compose/settle | 1.9 µs | 7.1 µs | -20.3% |
| entities-identity-churn-50.medium/compose/steady | 26.35 ms | 32.76 ms | +8.3% |
| entities-identity-churn-50.medium/compose/teardown | 275.3 µs | 309.6 µs | +0.1% |
| entities-identity-churn-50.medium/memory/mounted | 1114 KiB | 1114 KiB | -2.1% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 3.31 ms | 6.41 ms | +8.0% |
| entities-identity-churn-50.medium/plain/cold | 1.45 ms | 5.25 ms | +14.0% |
| entities-identity-churn-50.medium/plain/settle | 1.4 µs | 1.8 µs | -22.5% |
| entities-identity-churn-50.medium/plain/steady | 11.61 ms | 13.37 ms | +36.7% |
| entities-identity-churn-50.medium/plain/teardown | 76.9 µs | 177.0 µs | +5.2% |
| entities-identity-churn.extreme/compose/burst | 64.86 ms | 73.78 ms | +12.2% |
| entities-identity-churn.extreme/compose/cold | 26.64 ms | 53.60 ms | -20.3% |
| entities-identity-churn.extreme/compose/counts | 275.88 ms | 275.88 ms | -5.0% |
| entities-identity-churn.extreme/compose/settle | 2.6 µs | 3.1 µs | +5.7% |
| entities-identity-churn.extreme/compose/steady | 108.84 ms | 135.74 ms | +10.4% |
| entities-identity-churn.extreme/compose/teardown | 1.55 ms | 2.60 ms | +4.1% |
| entities-identity-churn.extreme/memory/mounted | 4986 KiB | 4986 KiB | +0.2% |
| entities-identity-churn.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.extreme/plain/burst | 21.71 ms | 29.21 ms | +9.7% |
| entities-identity-churn.extreme/plain/cold | 8.94 ms | 24.00 ms | -4.4% |
| entities-identity-churn.extreme/plain/settle | 2.3 µs | 3.0 µs | -15.8% |
| entities-identity-churn.extreme/plain/steady | 52.29 ms | 61.24 ms | +6.7% |
| entities-identity-churn.extreme/plain/teardown | 471.0 µs | 653.2 µs | +7.8% |
| entities-identity-churn.large/compose/burst | 14.55 ms | 23.14 ms | +37.1% |
| entities-identity-churn.large/compose/cold | 10.45 ms | 19.74 ms | +16.6% |
| entities-identity-churn.large/compose/counts | 84.03 ms | 84.03 ms | +23.3% |
| entities-identity-churn.large/compose/settle | 2.0 µs | 3.0 µs | +37.7% |
| entities-identity-churn.large/compose/steady | 26.06 ms | 37.59 ms | +5.9% |
| entities-identity-churn.large/compose/teardown | 398.7 µs | 638.2 µs | +27.7% |
| entities-identity-churn.large/memory/mounted | 1878 KiB | 1878 KiB | +0.4% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.large/plain/burst | 4.27 ms | 10.08 ms | +14.1% |
| entities-identity-churn.large/plain/cold | 3.47 ms | 10.27 ms | +10.9% |
| entities-identity-churn.large/plain/settle | 1.5 µs | 2.0 µs | +84.8% |
| entities-identity-churn.large/plain/steady | 12.65 ms | 16.60 ms | +9.3% |
| entities-identity-churn.large/plain/teardown | 116.9 µs | 235.4 µs | +30.6% |
| entities-identity-churn.medium/compose/burst | 5.65 ms | 10.19 ms | -5.0% |
| entities-identity-churn.medium/compose/cold | 4.35 ms | 6.51 ms | +7.8% |
| entities-identity-churn.medium/compose/counts | 30.44 ms | 30.44 ms | +7.5% |
| entities-identity-churn.medium/compose/settle | 0.9 µs | 1.3 µs | -50.3% |
| entities-identity-churn.medium/compose/steady | 10.76 ms | 14.33 ms | +2.0% |
| entities-identity-churn.medium/compose/teardown | 176.3 µs | 240.1 µs | -15.9% |
| entities-identity-churn.medium/memory/mounted | 1086 KiB | 1086 KiB | +0.7% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.medium/plain/burst | 2.03 ms | 3.76 ms | -19.5% |
| entities-identity-churn.medium/plain/cold | 1.09 ms | 2.35 ms | -35.3% |
| entities-identity-churn.medium/plain/settle | 0.8 µs | 2.8 µs | -35.4% |
| entities-identity-churn.medium/plain/steady | 5.43 ms | 7.99 ms | +21.5% |
| entities-identity-churn.medium/plain/teardown | 49.0 µs | 65.1 µs | -8.6% |
| entities-integrated.extreme/compose/burst | 19.73 ms | 24.29 ms | +18.9% |
| entities-integrated.extreme/compose/cold | 94.55 ms | 115.48 ms | -3.1% |
| entities-integrated.extreme/compose/counts | 305.47 ms | 305.47 ms | -4.1% |
| entities-integrated.extreme/compose/settle | 2.6 µs | 2.8 µs | +61.8% |
| entities-integrated.extreme/compose/steady | 85.56 ms | 106.22 ms | -0.8% |
| entities-integrated.extreme/compose/teardown | 53.52 ms | 59.31 ms | +12.5% |
| entities-integrated.extreme/memory/mounted | 43826 KiB | 43826 KiB | +1.3% |
| entities-integrated.extreme/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| entities-integrated.extreme/plain/burst | 7.07 ms | 7.79 ms | +18.3% |
| entities-integrated.extreme/plain/cold | 29.77 ms | 39.82 ms | +27.4% |
| entities-integrated.extreme/plain/settle | 1.8 µs | 3.5 µs | +43.6% |
| entities-integrated.extreme/plain/steady | 24.93 ms | 34.19 ms | +0.5% |
| entities-integrated.extreme/plain/teardown | 24.92 ms | 26.45 ms | +10.8% |
| entities-integrated.large/compose/burst | 9.60 ms | 10.76 ms | +15.2% |
| entities-integrated.large/compose/cold | 42.66 ms | 59.82 ms | +13.7% |
| entities-integrated.large/compose/counts | 178.78 ms | 178.78 ms | +14.0% |
| entities-integrated.large/compose/settle | 2.1 µs | 2.5 µs | -5.4% |
| entities-integrated.large/compose/steady | 52.94 ms | 57.70 ms | +11.3% |
| entities-integrated.large/compose/teardown | 18.14 ms | 25.87 ms | -3.4% |
| entities-integrated.large/memory/mounted | 18085 KiB | 18085 KiB | -0.0% |
| entities-integrated.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-integrated.large/plain/burst | 3.27 ms | 6.60 ms | -2.2% |
| entities-integrated.large/plain/cold | 11.56 ms | 26.62 ms | -14.3% |
| entities-integrated.large/plain/settle | 1.8 µs | 2.2 µs | -12.4% |
| entities-integrated.large/plain/steady | 14.58 ms | 22.83 ms | +5.4% |
| entities-integrated.large/plain/teardown | 7.21 ms | 9.25 ms | -4.0% |
| entities-integrated.medium/compose/burst | 5.61 ms | 6.98 ms | +5.7% |
| entities-integrated.medium/compose/cold | 18.68 ms | 26.81 ms | +21.2% |
| entities-integrated.medium/compose/counts | 79.82 ms | 79.82 ms | +21.7% |
| entities-integrated.medium/compose/settle | 1.8 µs | 2.2 µs | +64.2% |
| entities-integrated.medium/compose/steady | 26.07 ms | 31.04 ms | +10.1% |
| entities-integrated.medium/compose/teardown | 6.44 ms | 7.18 ms | +24.3% |
| entities-integrated.medium/memory/mounted | 9843 KiB | 9843 KiB | +0.0% |
| entities-integrated.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.medium/plain/burst | 1.84 ms | 2.69 ms | +10.6% |
| entities-integrated.medium/plain/cold | 4.72 ms | 13.96 ms | -0.9% |
| entities-integrated.medium/plain/settle | 1.1 µs | 1.5 µs | +33.1% |
| entities-integrated.medium/plain/steady | 9.61 ms | 10.38 ms | +28.3% |
| entities-integrated.medium/plain/teardown | 2.45 ms | 2.87 ms | +48.7% |
| entities-relevance-saturated.extreme/compose/burst | 71.36 ms | 107.49 ms | +10.4% |
| entities-relevance-saturated.extreme/compose/cold | 24.86 ms | 38.49 ms | +37.6% |
| entities-relevance-saturated.extreme/compose/counts | 194.65 ms | 194.65 ms | +6.0% |
| entities-relevance-saturated.extreme/compose/settle | 2.5 µs | 2.8 µs | -10.4% |
| entities-relevance-saturated.extreme/compose/steady | 45.10 ms | 77.72 ms | +7.7% |
| entities-relevance-saturated.extreme/compose/teardown | 12.28 ms | 14.11 ms | +1.4% |
| entities-relevance-saturated.extreme/memory/mounted | 13183 KiB | 13183 KiB | +0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.extreme/plain/burst | 17.50 ms | 31.11 ms | +9.5% |
| entities-relevance-saturated.extreme/plain/cold | 8.17 ms | 24.07 ms | +10.7% |
| entities-relevance-saturated.extreme/plain/settle | 2.3 µs | 2.8 µs | +1.7% |
| entities-relevance-saturated.extreme/plain/steady | 80.90 ms | 100.19 ms | +43.2% |
| entities-relevance-saturated.extreme/plain/teardown | 3.40 ms | 4.05 ms | -4.0% |
| entities-relevance-saturated.large/compose/burst | 26.08 ms | 53.20 ms | -10.4% |
| entities-relevance-saturated.large/compose/cold | 9.36 ms | 13.51 ms | +3.4% |
| entities-relevance-saturated.large/compose/counts | 82.70 ms | 82.70 ms | -4.6% |
| entities-relevance-saturated.large/compose/settle | 2.0 µs | 2.8 µs | -32.9% |
| entities-relevance-saturated.large/compose/steady | 14.47 ms | 27.30 ms | -10.1% |
| entities-relevance-saturated.large/compose/teardown | 3.07 ms | 3.60 ms | -24.8% |
| entities-relevance-saturated.large/memory/mounted | 5289 KiB | 5289 KiB | +0.2% |
| entities-relevance-saturated.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-relevance-saturated.large/plain/burst | 6.03 ms | 11.31 ms | -17.0% |
| entities-relevance-saturated.large/plain/cold | 4.33 ms | 10.54 ms | +41.9% |
| entities-relevance-saturated.large/plain/settle | 1.2 µs | 10.8 µs | -53.4% |
| entities-relevance-saturated.large/plain/steady | 28.22 ms | 38.99 ms | +26.3% |
| entities-relevance-saturated.large/plain/teardown | 1.07 ms | 1.51 ms | -36.7% |
| entities-relevance-saturated.medium/compose/burst | 11.11 ms | 19.14 ms | -14.2% |
| entities-relevance-saturated.medium/compose/cold | 5.87 ms | 8.46 ms | +11.7% |
| entities-relevance-saturated.medium/compose/counts | 35.09 ms | 35.09 ms | -13.4% |
| entities-relevance-saturated.medium/compose/settle | 1.2 µs | 1.8 µs | -28.4% |
| entities-relevance-saturated.medium/compose/steady | 7.62 ms | 14.06 ms | -17.1% |
| entities-relevance-saturated.medium/compose/teardown | 1.10 ms | 1.65 ms | -13.7% |
| entities-relevance-saturated.medium/memory/mounted | 2636 KiB | 2636 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-relevance-saturated.medium/plain/burst | 2.83 ms | 3.84 ms | -20.5% |
| entities-relevance-saturated.medium/plain/cold | 1.77 ms | 3.47 ms | -5.8% |
| entities-relevance-saturated.medium/plain/settle | 0.8 µs | 1.4 µs | -35.1% |
| entities-relevance-saturated.medium/plain/steady | 17.88 ms | 24.96 ms | +6.0% |
| entities-relevance-saturated.medium/plain/teardown | 480.8 µs | 535.2 µs | +3.7% |
| entities-relevance-sweep.extreme/compose/burst | 131.61 ms | 168.65 ms | -11.3% |
| entities-relevance-sweep.extreme/compose/cold | 31.22 ms | 57.78 ms | -8.0% |
| entities-relevance-sweep.extreme/compose/counts | 369.87 ms | 369.87 ms | -4.2% |
| entities-relevance-sweep.extreme/compose/settle | 2.1 µs | 2.3 µs | -23.1% |
| entities-relevance-sweep.extreme/compose/steady | 128.86 ms | 155.83 ms | +1.4% |
| entities-relevance-sweep.extreme/compose/teardown | 13.21 ms | 16.66 ms | -19.9% |
| entities-relevance-sweep.extreme/memory/mounted | 13203 KiB | 13203 KiB | +0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entities-relevance-sweep.extreme/plain/burst | 38.64 ms | 48.18 ms | +3.3% |
| entities-relevance-sweep.extreme/plain/cold | 9.31 ms | 19.76 ms | -29.1% |
| entities-relevance-sweep.extreme/plain/settle | 2.1 µs | 2.5 µs | -26.3% |
| entities-relevance-sweep.extreme/plain/steady | 30.11 ms | 49.61 ms | +0.2% |
| entities-relevance-sweep.extreme/plain/teardown | 3.41 ms | 4.22 ms | -25.9% |
| entities-relevance-sweep.large/compose/burst | 38.52 ms | 52.51 ms | +12.4% |
| entities-relevance-sweep.large/compose/cold | 8.74 ms | 13.01 ms | +15.3% |
| entities-relevance-sweep.large/compose/counts | 108.90 ms | 108.90 ms | +28.7% |
| entities-relevance-sweep.large/compose/settle | 1.8 µs | 2.5 µs | -15.7% |
| entities-relevance-sweep.large/compose/steady | 36.34 ms | 48.54 ms | +36.4% |
| entities-relevance-sweep.large/compose/teardown | 3.09 ms | 3.49 ms | +5.6% |
| entities-relevance-sweep.large/memory/mounted | 5297 KiB | 5297 KiB | +0.0% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.large/plain/burst | 8.65 ms | 13.42 ms | -15.3% |
| entities-relevance-sweep.large/plain/cold | 3.61 ms | 13.87 ms | +41.2% |
| entities-relevance-sweep.large/plain/settle | 1.4 µs | 1.9 µs | -13.2% |
| entities-relevance-sweep.large/plain/steady | 8.78 ms | 15.51 ms | +27.1% |
| entities-relevance-sweep.large/plain/teardown | 1.07 ms | 1.62 ms | -20.7% |
| entities-relevance-sweep.medium/compose/burst | 18.72 ms | 20.88 ms | +3.4% |
| entities-relevance-sweep.medium/compose/cold | 6.14 ms | 7.91 ms | -11.6% |
| entities-relevance-sweep.medium/compose/counts | 61.50 ms | 61.50 ms | -1.3% |
| entities-relevance-sweep.medium/compose/settle | 1.6 µs | 2.0 µs | +55.0% |
| entities-relevance-sweep.medium/compose/steady | 17.78 ms | 24.49 ms | -3.4% |
| entities-relevance-sweep.medium/compose/teardown | 1.10 ms | 1.45 ms | +0.9% |
| entities-relevance-sweep.medium/memory/mounted | 2645 KiB | 2645 KiB | +0.0% |
| entities-relevance-sweep.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-relevance-sweep.medium/plain/burst | 4.73 ms | 5.77 ms | +12.9% |
| entities-relevance-sweep.medium/plain/cold | 2.15 ms | 5.30 ms | +9.4% |
| entities-relevance-sweep.medium/plain/settle | 1.1 µs | 2.2 µs | +68.1% |
| entities-relevance-sweep.medium/plain/steady | 4.05 ms | 6.33 ms | -6.4% |
| entities-relevance-sweep.medium/plain/teardown | 359.0 µs | 521.9 µs | +11.8% |
| entity-labels-sparse.extreme/compose/burst | 34.85 ms | 45.10 ms | -9.7% |
| entity-labels-sparse.extreme/compose/cold | 24.41 ms | 41.24 ms | -3.8% |
| entity-labels-sparse.extreme/compose/counts | 107.06 ms | 107.06 ms | -10.6% |
| entity-labels-sparse.extreme/compose/settle | 2.5 µs | 3.4 µs | -17.8% |
| entity-labels-sparse.extreme/compose/steady | 4.56 ms | 5.48 ms | +1.0% |
| entity-labels-sparse.extreme/compose/teardown | 15.51 ms | 17.54 ms | +1.2% |
| entity-labels-sparse.extreme/memory/mounted | 12973 KiB | 12973 KiB | -0.1% |
| entity-labels-sparse.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.extreme/plain/burst | 9.37 ms | 15.74 ms | +0.1% |
| entity-labels-sparse.extreme/plain/cold | 11.86 ms | 14.74 ms | +35.5% |
| entity-labels-sparse.extreme/plain/settle | 1.4 µs | 2.1 µs | -17.3% |
| entity-labels-sparse.extreme/plain/steady | 938.8 µs | 1.29 ms | -0.7% |
| entity-labels-sparse.extreme/plain/teardown | 6.59 ms | 8.19 ms | -1.4% |
| entity-labels-sparse.large/compose/burst | 14.23 ms | 20.04 ms | +30.6% |
| entity-labels-sparse.large/compose/cold | 14.01 ms | 18.44 ms | +13.4% |
| entity-labels-sparse.large/compose/counts | 47.40 ms | 47.40 ms | +1.9% |
| entity-labels-sparse.large/compose/settle | 1.6 µs | 2.3 µs | -6.0% |
| entity-labels-sparse.large/compose/steady | 2.01 ms | 2.50 ms | +24.2% |
| entity-labels-sparse.large/compose/teardown | 4.93 ms | 5.83 ms | +22.7% |
| entity-labels-sparse.large/memory/mounted | 6744 KiB | 6744 KiB | +0.0% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.large/plain/burst | 5.18 ms | 6.73 ms | +28.9% |
| entity-labels-sparse.large/plain/cold | 5.17 ms | 9.73 ms | +9.3% |
| entity-labels-sparse.large/plain/settle | 1.1 µs | 2.9 µs | +20.7% |
| entity-labels-sparse.large/plain/steady | 475.3 µs | 592.9 µs | +14.9% |
| entity-labels-sparse.large/plain/teardown | 2.20 ms | 3.04 ms | +23.1% |
| entity-labels-sparse.medium/compose/burst | 5.43 ms | 8.69 ms | +32.0% |
| entity-labels-sparse.medium/compose/cold | 4.36 ms | 9.02 ms | -5.6% |
| entity-labels-sparse.medium/compose/counts | 19.00 ms | 19.00 ms | +4.5% |
| entity-labels-sparse.medium/compose/settle | 1.3 µs | 1.7 µs | +13.0% |
| entity-labels-sparse.medium/compose/steady | 899.3 µs | 960.4 µs | +23.8% |
| entity-labels-sparse.medium/compose/teardown | 1.47 ms | 1.67 ms | +18.5% |
| entity-labels-sparse.medium/memory/mounted | 2978 KiB | 2978 KiB | -0.3% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.medium/plain/burst | 1.58 ms | 2.68 ms | +31.5% |
| entity-labels-sparse.medium/plain/cold | 2.11 ms | 2.99 ms | +49.4% |
| entity-labels-sparse.medium/plain/settle | 0.6 µs | 0.8 µs | -3.3% |
| entity-labels-sparse.medium/plain/steady | 215.9 µs | 273.1 µs | +35.7% |
| entity-labels-sparse.medium/plain/teardown | 539.9 µs | 865.1 µs | +27.1% |
| entity-labels.extreme/compose/burst | 29.33 ms | 31.94 ms | +8.0% |
| entity-labels.extreme/compose/cold | 22.59 ms | 27.38 ms | -18.8% |
| entity-labels.extreme/compose/counts | 108.75 ms | 108.75 ms | -12.4% |
| entity-labels.extreme/compose/settle | 1.9 µs | 2.4 µs | +22.1% |
| entity-labels.extreme/compose/steady | 21.79 ms | 29.93 ms | -27.9% |
| entity-labels.extreme/compose/teardown | 13.02 ms | 14.04 ms | +6.7% |
| entity-labels.extreme/memory/mounted | 13492 KiB | 13492 KiB | +0.1% |
| entity-labels.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entity-labels.extreme/plain/burst | 8.33 ms | 11.53 ms | -16.0% |
| entity-labels.extreme/plain/cold | 8.49 ms | 12.57 ms | -3.5% |
| entity-labels.extreme/plain/settle | 1.4 µs | 1.5 µs | +48.2% |
| entity-labels.extreme/plain/steady | 937.0 µs | 1.17 ms | +12.0% |
| entity-labels.extreme/plain/teardown | 6.33 ms | 7.39 ms | +11.8% |
| entity-labels.large/compose/burst | 15.26 ms | 17.61 ms | +1.1% |
| entity-labels.large/compose/cold | 15.02 ms | 23.78 ms | +15.2% |
| entity-labels.large/compose/counts | 64.23 ms | 64.23 ms | -6.5% |
| entity-labels.large/compose/settle | 1.8 µs | 2.3 µs | -22.8% |
| entity-labels.large/compose/steady | 14.86 ms | 19.60 ms | +16.7% |
| entity-labels.large/compose/teardown | 5.23 ms | 6.25 ms | -0.6% |
| entity-labels.large/memory/mounted | 7014 KiB | 7014 KiB | -0.1% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.large/plain/burst | 4.16 ms | 5.42 ms | +8.8% |
| entity-labels.large/plain/cold | 4.71 ms | 10.82 ms | -15.9% |
| entity-labels.large/plain/settle | 0.9 µs | 1.7 µs | -33.2% |
| entity-labels.large/plain/steady | 450.4 µs | 560.2 µs | +6.0% |
| entity-labels.large/plain/teardown | 2.04 ms | 2.27 ms | -0.1% |
| entity-labels.medium/compose/burst | 4.39 ms | 5.99 ms | -13.5% |
| entity-labels.medium/compose/cold | 4.34 ms | 7.14 ms | -7.4% |
| entity-labels.medium/compose/counts | 20.71 ms | 20.71 ms | -13.9% |
| entity-labels.medium/compose/settle | 1.2 µs | 1.3 µs | +51.6% |
| entity-labels.medium/compose/steady | 4.51 ms | 4.85 ms | -28.3% |
| entity-labels.medium/compose/teardown | 1.35 ms | 1.55 ms | -1.6% |
| entity-labels.medium/memory/mounted | 3115 KiB | 3115 KiB | -0.0% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.29 ms | 2.24 ms | -30.5% |
| entity-labels.medium/plain/cold | 2.00 ms | 4.14 ms | +33.0% |
| entity-labels.medium/plain/settle | 1.0 µs | 2.6 µs | +67.4% |
| entity-labels.medium/plain/steady | 205.9 µs | 245.1 µs | -1.9% |
| entity-labels.medium/plain/teardown | 507.5 µs | 754.8 µs | -1.8% |
| events/compose | 11.43 ms | 13.22 ms | -22.9% |
| events/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 9.05 ms | 11.12 ms | -28.7% |
| inspector.extreme/compose/burst | 7.03 ms | 8.21 ms | +19.5% |
| inspector.extreme/compose/cold | 18.92 ms | 21.29 ms | +8.4% |
| inspector.extreme/compose/counts | 30.16 ms | 30.16 ms | -14.0% |
| inspector.extreme/compose/settle | 1.0 µs | 1.9 µs | -46.1% |
| inspector.extreme/compose/steady | 192.3 µs | 248.5 µs | -16.9% |
| inspector.extreme/compose/teardown | 2.19 ms | 2.52 ms | -23.2% |
| inspector.extreme/memory/mounted | 18497 KiB | 18497 KiB | +0.0% |
| inspector.extreme/memory/teardown | 16 KiB | 16 KiB | — |
| inspector.extreme/plain/burst | 1.31 ms | 1.45 ms | +5.5% |
| inspector.extreme/plain/cold | 7.28 ms | 9.15 ms | +21.6% |
| inspector.extreme/plain/settle | 0.6 µs | 1.2 µs | -22.9% |
| inspector.extreme/plain/steady | 57.7 µs | 81.2 µs | -7.9% |
| inspector.extreme/plain/teardown | 4.62 ms | 5.26 ms | -5.3% |
| inspector.large/compose/burst | 4.09 ms | 4.60 ms | -7.9% |
| inspector.large/compose/cold | 8.20 ms | 12.92 ms | -2.3% |
| inspector.large/compose/counts | 17.09 ms | 17.09 ms | -3.7% |
| inspector.large/compose/settle | 0.7 µs | 0.9 µs | -28.1% |
| inspector.large/compose/steady | 195.6 µs | 214.7 µs | -10.1% |
| inspector.large/compose/teardown | 1.10 ms | 1.20 ms | -12.2% |
| inspector.large/memory/mounted | 6582 KiB | 6582 KiB | +0.0% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 777.5 µs | 894.1 µs | +6.3% |
| inspector.large/plain/cold | 2.64 ms | 5.29 ms | -11.2% |
| inspector.large/plain/settle | 0.6 µs | 0.6 µs | -9.7% |
| inspector.large/plain/steady | 66.5 µs | 77.8 µs | +1.0% |
| inspector.large/plain/teardown | 1.59 ms | 1.71 ms | -11.7% |
| inspector.medium/compose/burst | 1.47 ms | 1.72 ms | +24.3% |
| inspector.medium/compose/cold | 2.28 ms | 4.02 ms | +36.7% |
| inspector.medium/compose/counts | 4.75 ms | 4.75 ms | +27.4% |
| inspector.medium/compose/settle | 0.7 µs | 1.0 µs | +35.3% |
| inspector.medium/compose/steady | 195.4 µs | 220.8 µs | +28.6% |
| inspector.medium/compose/teardown | 409.6 µs | 740.6 µs | +14.5% |
| inspector.medium/memory/mounted | 1888 KiB | 1888 KiB | +0.4% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 243.1 µs | 279.9 µs | +31.6% |
| inspector.medium/plain/cold | 1.15 ms | 2.66 ms | +1.2% |
| inspector.medium/plain/settle | 0.5 µs | 0.6 µs | +51.9% |
| inspector.medium/plain/steady | 64.1 µs | 70.7 µs | +35.6% |
| inspector.medium/plain/teardown | 354.4 µs | 453.3 µs | +28.7% |
| keyed-append/compose | 1.17 ms | 1.56 ms | +4.0% |
| keyed-append/memory/mounted | 2430 KiB | 2430 KiB | +0.0% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-append/plain | 1.58 ms | 2.69 ms | +33.3% |
| keyed-insert/compose | 2.23 ms | 3.13 ms | +7.9% |
| keyed-insert/memory/mounted | 2434 KiB | 2434 KiB | +0.0% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-insert/plain | 1.43 ms | 1.58 ms | +3.5% |
| keyed-prepend/compose | 3.38 ms | 3.54 ms | +24.6% |
| keyed-prepend/memory/mounted | 2438 KiB | 2438 KiB | +0.0% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-prepend/plain | 1.44 ms | 1.65 ms | +11.7% |
| keyed-remove/compose | 2.65 ms | 2.93 ms | +0.6% |
| keyed-remove/memory/mounted | 2445 KiB | 2445 KiB | +0.3% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | — |
| keyed-remove/plain | 1.63 ms | 1.88 ms | -2.0% |
| keyed-replace/compose | 59.01 ms | 71.50 ms | +6.5% |
| keyed-replace/memory/mounted | 2481 KiB | 2481 KiB | +0.3% |
| keyed-replace/memory/teardown | 8 KiB | 8 KiB | — |
| keyed-replace/plain | 32.78 ms | 36.53 ms | -0.2% |
| keyed-reverse/compose | 2.31 ms | 2.43 ms | -0.1% |
| keyed-reverse/memory/mounted | 2433 KiB | 2433 KiB | -0.0% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-reverse/plain | 1.08 ms | 1.16 ms | -2.4% |
| keyed-rotate/compose | 3.07 ms | 3.47 ms | +26.6% |
| keyed-rotate/memory/mounted | 2425 KiB | 2425 KiB | -0.3% |
| keyed-rotate/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-rotate/plain | 1.49 ms | 1.59 ms | +39.5% |
| keyed-shuffle/compose | 3.16 ms | 3.42 ms | +33.3% |
| keyed-shuffle/memory/mounted | 2433 KiB | 2433 KiB | +0.3% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.49 ms | 1.60 ms | +30.5% |
| mount-cycles/compose | 24.27 ms | 31.53 ms | -4.8% |
| mount-cycles/memory/mounted | 2 KiB | 2 KiB | — |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| mount-cycles/plain | 20.39 ms | 24.63 ms | +31.0% |
| mount-dispose/compose | 8.32 ms | 13.60 ms | -17.3% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 8.02 ms | 9.52 ms | +8.1% |
| ordered-window-scroll/compose | 233.8 µs | 242.1 µs | -8.7% |
| ordered-window-scroll/memory/mounted | 1198 KiB | 1198 KiB | +0.6% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/compose | 14.04 ms | 15.49 ms | +76.1% |
| projection-keyed-append-500/memory/mounted | 3418 KiB | 3418 KiB | -0.2% |
| projection-keyed-append-500/memory/teardown | 8 KiB | 8 KiB | — |
| projection-keyed-append-500/plain | 2.75 ms | 3.59 ms | +10.6% |
| projection-observe-100/compose | 1.24 ms | 1.87 ms | -12.7% |
| projection-observe-100/memory/mounted | 82 KiB | 82 KiB | +10.8% |
| projection-observe-100/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| projection-selection-500/compose | 1.05 ms | 1.08 ms | -19.9% |
| projection-selection-500/memory/mounted | 4342 KiB | 4342 KiB | +0.0% |
| projection-selection-500/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| projection-selection-500/plain | 152.8 µs | 190.1 µs | -12.5% |
| scene-2d.extreme/compose/burst | 21.62 ms | 28.24 ms | -20.4% |
| scene-2d.extreme/compose/cold | 11.27 ms | 20.03 ms | +10.8% |
| scene-2d.extreme/compose/counts | 178.74 ms | 178.74 ms | -8.4% |
| scene-2d.extreme/compose/settle | 2.3 µs | 3.2 µs | +52.9% |
| scene-2d.extreme/compose/steady | 78.52 ms | 87.12 ms | -9.1% |
| scene-2d.extreme/compose/teardown | 1.02 ms | 1.13 ms | -8.2% |
| scene-2d.extreme/memory/mounted | 10298 KiB | 10298 KiB | -0.0% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.extreme/plain/burst | 7.78 ms | 10.47 ms | -2.9% |
| scene-2d.extreme/plain/cold | 1.36 ms | 2.67 ms | -28.2% |
| scene-2d.extreme/plain/settle | 1.6 µs | 2.1 µs | +56.3% |
| scene-2d.extreme/plain/steady | 42.41 ms | 48.23 ms | -19.0% |
| scene-2d.extreme/plain/teardown | 475.7 µs | 652.5 µs | -5.0% |
| scene-2d.large/compose/burst | 23.90 ms | 30.51 ms | -18.1% |
| scene-2d.large/compose/cold | 7.08 ms | 16.32 ms | +27.5% |
| scene-2d.large/compose/counts | 189.40 ms | 189.40 ms | -5.0% |
| scene-2d.large/compose/settle | 1.5 µs | 2.0 µs | -31.6% |
| scene-2d.large/compose/steady | 90.39 ms | 99.26 ms | -1.4% |
| scene-2d.large/compose/teardown | 1.15 ms | 1.96 ms | -13.9% |
| scene-2d.large/memory/mounted | 4322 KiB | 4322 KiB | -0.2% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.large/plain/burst | 8.75 ms | 13.79 ms | -8.8% |
| scene-2d.large/plain/cold | 2.43 ms | 5.45 ms | +6.9% |
| scene-2d.large/plain/settle | 1.2 µs | 1.8 µs | -31.0% |
| scene-2d.large/plain/steady | 52.23 ms | 54.40 ms | -5.3% |
| scene-2d.large/plain/teardown | 522.6 µs | 804.9 µs | -13.5% |
| scene-2d.medium/compose/burst | 18.22 ms | 21.55 ms | -16.4% |
| scene-2d.medium/compose/cold | 3.47 ms | 5.41 ms | -2.3% |
| scene-2d.medium/compose/counts | 120.99 ms | 120.99 ms | -16.3% |
| scene-2d.medium/compose/settle | 1.6 µs | 2.0 µs | +48.8% |
| scene-2d.medium/compose/steady | 52.45 ms | 56.71 ms | -21.5% |
| scene-2d.medium/compose/teardown | 786.2 µs | 1.01 ms | -7.7% |
| scene-2d.medium/memory/mounted | 2415 KiB | 2415 KiB | +0.3% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 5.11 ms | 9.80 ms | -10.6% |
| scene-2d.medium/plain/cold | 1.23 ms | 2.34 ms | -35.2% |
| scene-2d.medium/plain/settle | 1.5 µs | 1.9 µs | +86.6% |
| scene-2d.medium/plain/steady | 34.30 ms | 36.95 ms | -13.7% |
| scene-2d.medium/plain/teardown | 406.0 µs | 581.1 µs | -0.5% |
| scene-3d/compose | 5.29 ms | 7.50 ms | -32.3% |
| scene-3d/memory/mounted | 1374 KiB | 1374 KiB | -0.6% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | — |
| scene-3d/plain | 2.91 ms | 3.58 ms | -15.7% |
| session-cycle.extreme/compose/burst | 121.42 ms | 162.15 ms | +7.5% |
| session-cycle.extreme/compose/cold | 5.3 µs | 8.1 µs | +31.1% |
| session-cycle.extreme/compose/counts | 336.41 ms | 336.41 ms | -10.0% |
| session-cycle.extreme/compose/settle | 2.6 µs | 13.7 µs | +30.0% |
| session-cycle.extreme/compose/steady | 176.75 ms | 252.08 ms | -5.8% |
| session-cycle.extreme/compose/teardown | 2.6 µs | 5.5 µs | +16.7% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | -80.0% |
| session-cycle.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| session-cycle.extreme/plain/burst | 105.53 ms | 175.61 ms | -3.5% |
| session-cycle.extreme/plain/cold | 4.8 µs | 7.9 µs | +10.0% |
| session-cycle.extreme/plain/settle | 2.5 µs | 10.2 µs | +25.0% |
| session-cycle.extreme/plain/steady | 193.09 ms | 241.90 ms | -2.2% |
| session-cycle.extreme/plain/teardown | 2.4 µs | 3.0 µs | +24.6% |
| session-cycle.large/compose/burst | 35.36 ms | 63.68 ms | -7.2% |
| session-cycle.large/compose/cold | 4.3 µs | 6.6 µs | +12.6% |
| session-cycle.large/compose/counts | 108.64 ms | 108.64 ms | -15.3% |
| session-cycle.large/compose/settle | 2.1 µs | 2.6 µs | +14.9% |
| session-cycle.large/compose/steady | 69.82 ms | 92.07 ms | -8.0% |
| session-cycle.large/compose/teardown | 2.3 µs | 2.6 µs | +23.1% |
| session-cycle.large/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 40.01 ms | 53.64 ms | -13.8% |
| session-cycle.large/plain/cold | 4.4 µs | 6.1 µs | +17.6% |
| session-cycle.large/plain/settle | 2.0 µs | 2.7 µs | +23.7% |
| session-cycle.large/plain/steady | 62.64 ms | 80.18 ms | +13.1% |
| session-cycle.large/plain/teardown | 2.1 µs | 2.5 µs | +29.0% |
| session-cycle.medium/compose/burst | 15.52 ms | 24.24 ms | -8.3% |
| session-cycle.medium/compose/cold | 3.8 µs | 6.4 µs | -7.3% |
| session-cycle.medium/compose/counts | 41.48 ms | 41.48 ms | -5.1% |
| session-cycle.medium/compose/settle | 1.4 µs | 1.9 µs | -40.2% |
| session-cycle.medium/compose/steady | 20.67 ms | 31.85 ms | -2.3% |
| session-cycle.medium/compose/teardown | 1.3 µs | 2.0 µs | -39.9% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 9.33 ms | 16.40 ms | -14.0% |
| session-cycle.medium/plain/cold | 3.4 µs | 3.9 µs | -22.6% |
| session-cycle.medium/plain/settle | 1.1 µs | 1.8 µs | -25.9% |
| session-cycle.medium/plain/steady | 16.85 ms | 22.87 ms | -24.8% |
| session-cycle.medium/plain/teardown | 1.3 µs | 1.4 µs | -15.5% |
| spatial-scene.extreme/compose/burst | 134.48 ms | 145.53 ms | -4.3% |
| spatial-scene.extreme/compose/cold | 10.30 ms | 16.37 ms | -3.8% |
| spatial-scene.extreme/compose/counts | 235.41 ms | 235.41 ms | -0.4% |
| spatial-scene.extreme/compose/settle | 2.7 µs | 3.3 µs | -1.1% |
| spatial-scene.extreme/compose/steady | 56.32 ms | 70.52 ms | +19.4% |
| spatial-scene.extreme/compose/teardown | 3.87 ms | 5.57 ms | -30.3% |
| spatial-scene.extreme/memory/mounted | 6068 KiB | 6068 KiB | -2.7% |
| spatial-scene.extreme/memory/teardown | 9 KiB | 9 KiB | -96.5% |
| spatial-scene.extreme/plain/burst | 60.63 ms | 70.79 ms | -2.0% |
| spatial-scene.extreme/plain/cold | 3.54 ms | 8.99 ms | +11.9% |
| spatial-scene.extreme/plain/settle | 2.5 µs | 3.4 µs | -25.4% |
| spatial-scene.extreme/plain/steady | 80.87 ms | 85.54 ms | +24.7% |
| spatial-scene.extreme/plain/teardown | 1.45 ms | 2.50 ms | -33.3% |
| spatial-scene.large/compose/burst | 37.38 ms | 39.65 ms | +3.6% |
| spatial-scene.large/compose/cold | 3.25 ms | 8.57 ms | +1.7% |
| spatial-scene.large/compose/counts | 75.81 ms | 75.81 ms | +5.8% |
| spatial-scene.large/compose/settle | 1.4 µs | 2.3 µs | -25.5% |
| spatial-scene.large/compose/steady | 19.87 ms | 21.77 ms | +9.1% |
| spatial-scene.large/compose/teardown | 808.8 µs | 1.05 ms | -4.8% |
| spatial-scene.large/memory/mounted | 1897 KiB | 1897 KiB | +0.0% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.large/plain/burst | 11.97 ms | 16.97 ms | -24.3% |
| spatial-scene.large/plain/cold | 1.27 ms | 3.02 ms | +9.4% |
| spatial-scene.large/plain/settle | 1.2 µs | 1.8 µs | -36.5% |
| spatial-scene.large/plain/steady | 24.72 ms | 26.74 ms | +5.4% |
| spatial-scene.large/plain/teardown | 302.3 µs | 379.0 µs | -6.1% |
| spatial-scene.medium/compose/burst | 10.85 ms | 14.28 ms | +28.7% |
| spatial-scene.medium/compose/cold | 1.04 ms | 3.19 ms | +21.4% |
| spatial-scene.medium/compose/counts | 24.48 ms | 24.48 ms | +10.3% |
| spatial-scene.medium/compose/settle | 1.5 µs | 2.0 µs | +49.6% |
| spatial-scene.medium/compose/steady | 7.23 ms | 9.27 ms | +3.2% |
| spatial-scene.medium/compose/teardown | 265.3 µs | 289.1 µs | +14.3% |
| spatial-scene.medium/memory/mounted | 748 KiB | 748 KiB | -1.1% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 4.44 ms | 7.41 ms | +26.1% |
| spatial-scene.medium/plain/cold | 382.8 µs | 734.1 µs | +14.1% |
| spatial-scene.medium/plain/settle | 1.3 µs | 2.3 µs | +87.2% |
| spatial-scene.medium/plain/steady | 7.29 ms | 9.44 ms | +2.1% |
| spatial-scene.medium/plain/teardown | 86.7 µs | 131.4 µs | +11.2% |
| status-panel/compose | 532.3 µs | 567.6 µs | +18.0% |
| status-panel/memory/mounted | 44 KiB | 44 KiB | -15.4% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 266.0 µs | 317.7 µs | +26.9% |
| unwind/compose | 4.31 ms | 5.87 ms | +13.2% |
| unwind/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| unwind/memory/teardown | 1 KiB | 1 KiB | — |
| unwind/plain | 3.03 ms | 3.96 ms | -18.5% |
| update-batched/compose | 1.97 ms | 2.11 ms | -32.2% |
| update-batched/memory/mounted | 1991 KiB | 1991 KiB | +0.0% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 735.7 µs | 767.5 µs | -27.3% |
| update-fanout/compose | 1.64 ms | 1.81 ms | +51.2% |
| update-fanout/memory/mounted | 1934 KiB | 1934 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 1.03 ms | 1.16 ms | +56.5% |
| update-leaf/compose | 34.0 µs | 37.1 µs | -24.9% |
| update-leaf/memory/mounted | 2963 KiB | 2963 KiB | +0.3% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | — |
| update-leaf/plain | 14.0 µs | 26.5 µs | -36.4% |
| update-repeated/compose | 213.5 µs | 245.3 µs | -16.8% |
| update-repeated/memory/mounted | 18 KiB | 18 KiB | +0.0% |
| update-repeated/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-repeated/plain | 35.5 µs | 36.1 µs | -12.8% |
| virtual-filtered-list.extreme/compose/burst | 840.59 ms | 859.52 ms | +30.7% |
| virtual-filtered-list.extreme/compose/cold | 516.20 ms | 537.16 ms | +33.6% |
| virtual-filtered-list.extreme/compose/counts | 1382.54 ms | 1382.54 ms | +34.8% |
| virtual-filtered-list.extreme/compose/settle | 2.5 µs | 2.7 µs | +1.6% |
| virtual-filtered-list.extreme/compose/steady | 11.56 ms | 16.16 ms | +38.7% |
| virtual-filtered-list.extreme/compose/teardown | 584.8 µs | 701.6 µs | +26.2% |
| virtual-filtered-list.extreme/memory/mounted | 29318 KiB | 29318 KiB | +0.5% |
| virtual-filtered-list.extreme/memory/teardown | 9 KiB | 9 KiB | -43.8% |
| virtual-filtered-list.extreme/plain/burst | 811.81 ms | 845.29 ms | +37.4% |
| virtual-filtered-list.extreme/plain/cold | 515.41 ms | 545.55 ms | +39.6% |
| virtual-filtered-list.extreme/plain/settle | 3.0 µs | 3.3 µs | +7.2% |
| virtual-filtered-list.extreme/plain/steady | 9.92 ms | 12.91 ms | +7.5% |
| virtual-filtered-list.extreme/plain/teardown | 194.7 µs | 277.3 µs | +31.1% |
| virtual-filtered-list.large/compose/burst | 103.63 ms | 109.87 ms | +30.0% |
| virtual-filtered-list.large/compose/cold | 60.70 ms | 68.99 ms | +30.0% |
| virtual-filtered-list.large/compose/counts | 180.78 ms | 180.78 ms | +34.0% |
| virtual-filtered-list.large/compose/settle | 2.2 µs | 2.6 µs | -8.5% |
| virtual-filtered-list.large/compose/steady | 9.84 ms | 12.72 ms | +59.9% |
| virtual-filtered-list.large/compose/teardown | 274.7 µs | 320.0 µs | +37.7% |
| virtual-filtered-list.large/memory/mounted | 6590 KiB | 6590 KiB | +0.1% |
| virtual-filtered-list.large/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| virtual-filtered-list.large/plain/burst | 91.35 ms | 96.26 ms | +33.8% |
| virtual-filtered-list.large/plain/cold | 56.86 ms | 60.00 ms | +32.5% |
| virtual-filtered-list.large/plain/settle | 2.2 µs | 2.6 µs | +2.4% |
| virtual-filtered-list.large/plain/steady | 6.77 ms | 9.10 ms | +25.3% |
| virtual-filtered-list.large/plain/teardown | 99.9 µs | 243.3 µs | +46.2% |
| virtual-filtered-list.medium/compose/burst | 24.17 ms | 27.54 ms | -7.1% |
| virtual-filtered-list.medium/compose/cold | 12.87 ms | 14.89 ms | +3.7% |
| virtual-filtered-list.medium/compose/counts | 54.19 ms | 54.19 ms | -7.0% |
| virtual-filtered-list.medium/compose/settle | 1.0 µs | 1.5 µs | -54.8% |
| virtual-filtered-list.medium/compose/steady | 9.58 ms | 16.04 ms | -3.1% |
| virtual-filtered-list.medium/compose/teardown | 196.0 µs | 239.7 µs | -7.9% |
| virtual-filtered-list.medium/memory/mounted | 1689 KiB | 1689 KiB | -0.5% |
| virtual-filtered-list.medium/memory/teardown | 0 KiB | 0 KiB | — |
| virtual-filtered-list.medium/plain/burst | 18.71 ms | 20.50 ms | -3.0% |
| virtual-filtered-list.medium/plain/cold | 11.16 ms | 11.91 ms | -0.6% |
| virtual-filtered-list.medium/plain/settle | 1.3 µs | 2.5 µs | -17.7% |
| virtual-filtered-list.medium/plain/steady | 6.11 ms | 8.01 ms | -8.2% |
| virtual-filtered-list.medium/plain/teardown | 69.4 µs | 137.3 µs | +8.9% |

## Trends over the last 3 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 3
    line [7066.0, 5543.7, 7237.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [7973.4, 4469.2, 6372.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [10165.4, 9216.8, 9665.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [82802.3, 50581.5, 69828.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.0, 1.4, 0.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [35005.4, 18632.4, 27080.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2433.2, 2448.0, 2047.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [3977.2, 3224.9, 4140.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [5290.3, 4827.2, 5663.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [67246.0, 49519.1, 68492.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 1.5, 1.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [27760.5, 21861.1, 28776.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1322.6, 1369.8, 1473.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [1323.9, 1003.8, 1015.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [1476.2, 1252.8, 1534.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [23867.1, 19387.9, 19009.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.6, 0.5, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [10761.6, 7884.6, 7858.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [324.9, 265.1, 360.2]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 3
    line [4364.7, 4110.5, 2967.2]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 3
    line [711.2, 800.6, 607.6]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 3
    line [7902.9, 7477.1, 6241.6]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 3
    line [78609.4, 92594.9, 68205.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [1000995.4, 649605.7, 827609.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [577895.2, 378612.6, 488248.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [1654603.7, 1079198.6, 1175097.4]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.4, 2.3, 2.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [15779.8, 10502.8, 11138.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1548.2, 1027.8, 1454.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [154890.4, 128444.6, 160634.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [85427.7, 67633.1, 88323.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [239021.5, 215132.1, 252864.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.3, 2.6, 2.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [12579.7, 10061.1, 11578.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [645.5, 560.0, 667.9]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [60973.5, 38031.4, 52376.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [34661.7, 22286.8, 27784.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [118514.1, 79511.4, 99478.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 1.7, 2.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [11085.7, 7253.2, 10012.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [321.2, 197.5, 272.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [14803.3, 14614.1, 16726.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [494.7, 460.2, 556.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [24076.5, 20102.2, 26337.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.9, 1.4, 1.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [898.5, 738.2, 915.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [505.0, 483.9, 570.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [9267.5, 7649.3, 8819.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [364.9, 363.0, 352.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [17186.9, 15138.1, 17133.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 1.3, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [900.6, 740.9, 960.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [293.1, 268.3, 300.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [2903.0, 2205.0, 2099.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [235.7, 151.9, 177.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [6235.9, 4301.7, 4056.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.7, 0.5, 0.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [900.7, 721.7, 726.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [129.6, 93.9, 92.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [43944.8, 49652.7, 47988.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [24318.3, 29383.2, 27673.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [171957.2, 186039.1, 167310.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.5, 2.4, 1.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [55777.6, 53577.7, 50133.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1166.2, 1250.5, 1210.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [14223.9, 10112.5, 12562.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [10085.2, 8093.3, 10786.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [61324.7, 43273.8, 49318.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.3, 2.3, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [17757.5, 11250.2, 13808.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [402.0, 334.5, 342.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [6598.0, 5759.0, 5832.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [5533.0, 4973.6, 4379.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [36821.5, 27186.0, 29297.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.0, 0.8, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [8122.5, 6013.4, 6587.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [209.9, 162.9, 178.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [43856.4, 30819.5, 39620.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [35272.0, 22316.5, 25958.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [299395.8, 224918.6, 354874.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.0, 2.3, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [138828.9, 114442.8, 130389.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1113.1, 1008.7, 1135.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [14799.5, 16107.6, 15068.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [9959.0, 11012.2, 12054.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [108575.7, 122392.3, 109901.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.4, 2.3, 1.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [54663.7, 53686.1, 49520.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [426.8, 468.9, 421.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [9587.3, 8032.4, 8990.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [7363.0, 4577.9, 5476.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [66811.1, 53620.8, 58818.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.0, 2.4, 1.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [30611.6, 24331.2, 26350.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [343.8, 275.0, 275.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [56918.5, 57816.9, 64861.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [37585.3, 33439.3, 26639.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [299971.8, 290261.6, 275882.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.2, 2.5, 2.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [111100.1, 98602.0, 108843.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1695.6, 1492.8, 1554.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [14579.0, 10613.4, 14545.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [11822.7, 8962.3, 10446.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [106981.6, 68152.6, 84031.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.5, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [32130.3, 24615.2, 26060.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [444.3, 312.1, 398.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [7886.3, 5951.2, 5651.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4741.2, 4034.3, 4349.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [39739.3, 28322.1, 30443.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.9, 1.8, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [13505.6, 10554.5, 10764.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [219.7, 209.5, 176.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [21545.6, 16593.9, 19732.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [108357.4, 97604.6, 94554.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [380852.7, 318600.3, 305469.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.6, 2.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [108117.0, 86268.3, 85563.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [58095.6, 47581.7, 53524.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [12272.4, 8336.9, 9602.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [44369.0, 37505.6, 42657.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [167975.4, 156757.3, 178778.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.9, 2.2, 2.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [59586.7, 47559.2, 52936.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [20125.3, 18784.0, 18141.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [7716.5, 5306.9, 5607.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [21813.3, 15408.9, 18680.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [115027.8, 65603.9, 79817.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.9, 1.1, 1.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [43725.5, 23670.9, 26073.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [8434.1, 5180.9, 6439.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [68538.4, 64651.8, 71363.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [30533.7, 18067.7, 24857.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [214046.5, 183672.4, 194654.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.7, 2.8, 2.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [40959.9, 41895.2, 45104.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [12574.4, 12110.7, 12281.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [25138.0, 29117.1, 26084.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [11042.2, 9049.6, 9356.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [93732.8, 86681.3, 82697.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.4, 2.9, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [15319.7, 16098.0, 14467.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2935.6, 4085.6, 3071.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [11385.0, 12950.9, 11111.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4668.4, 5256.4, 5871.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [35454.1, 40535.5, 35093.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.8, 1.7, 1.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [7724.8, 9185.6, 7616.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1145.7, 1272.3, 1097.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [140397.7, 148326.6, 131611.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [25019.6, 33925.3, 31218.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [373375.2, 386115.4, 369867.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.6, 2.7, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [121050.5, 127031.9, 128855.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [15043.8, 16492.8, 13210.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [41078.1, 34277.5, 38519.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [10292.0, 7577.0, 8738.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [127397.4, 84635.3, 108901.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.6, 2.2, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [43098.3, 26645.0, 36343.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [3211.8, 2923.8, 3086.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [22636.1, 18106.0, 18715.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [6971.5, 6940.3, 6135.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [70724.6, 62309.9, 61495.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.9, 1.0, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [21462.4, 18406.4, 17783.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1468.9, 1088.2, 1098.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [35492.8, 38602.6, 34853.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [25381.9, 25373.2, 24411.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [109609.2, 119787.4, 107055.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.2, 3.1, 2.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [4326.5, 4520.8, 4564.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [14348.5, 15324.6, 15509.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [14055.7, 10898.0, 14228.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [9940.6, 12355.7, 14006.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [47881.0, 46492.0, 47396.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.8, 1.7, 1.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [2208.7, 1616.4, 2008.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [4892.3, 4018.5, 4929.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [5473.9, 4110.7, 5427.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4287.2, 4624.6, 4364.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [19123.3, 18176.0, 18997.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.9, 1.2, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [863.8, 726.5, 899.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1391.5, 1238.5, 1467.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [35946.3, 27146.4, 29329.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [28235.2, 27816.7, 22586.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [154106.7, 124071.9, 108745.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.4, 1.6, 1.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [34056.0, 30224.5, 21788.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [14673.6, 12207.9, 13021.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [17732.3, 15097.1, 15259.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [16897.1, 13038.8, 15023.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [71479.3, 68708.5, 64235.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.2, 2.4, 1.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [18561.6, 12725.0, 14855.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [5599.3, 5261.8, 5232.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [5689.1, 5080.1, 4394.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [5193.7, 4689.2, 4341.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [26376.9, 24044.1, 20707.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 0.8, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [6834.0, 6284.3, 4505.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1516.4, 1367.4, 1346.2]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 3
    line [12197.4, 14827.2, 11431.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [8488.5, 5878.7, 7025.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [19992.7, 17445.9, 18918.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [33878.1, 35074.4, 30162.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.9, 1.9, 1.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [217.2, 231.3, 192.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2387.5, 2847.7, 2186.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [3280.9, 4437.2, 4088.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [7897.4, 8389.0, 8199.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [15822.8, 17748.2, 17092.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.4, 1.0, 0.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [189.5, 217.6, 195.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1237.9, 1247.6, 1095.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [1527.7, 1183.3, 1470.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [2017.3, 1670.7, 2283.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [5005.1, 3727.9, 4751.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [0.6, 0.5, 0.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [192.2, 151.9, 195.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [405.5, 357.7, 409.6]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 3
    line [1388.4, 1121.1, 1165.5]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 3
    line [2947.2, 2067.9, 2230.9]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 3
    line [4310.0, 2715.8, 3384.8]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 3
    line [2195.4, 2629.4, 2645.7]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 3
    line [62427.3, 55411.9, 59007.2]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 3
    line [3260.2, 2310.3, 2308.4]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 3
    line [3123.4, 2426.1, 3070.7]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 3
    line [3153.5, 2368.2, 3156.9]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 3
    line [23507.6, 25502.7, 24268.1]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 3
    line [8589.5, 10063.8, 8321.7]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 3
    line [210.1, 255.9, 233.8]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 3
    line [12737.8, 7972.3, 14040.4]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 3
    line [1114.2, 1418.0, 1237.9]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 3
    line [1383.2, 1315.4, 1053.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [30587.6, 27153.8, 21618.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [10856.9, 10168.8, 11266.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [220548.6, 195202.9, 178735.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.5, 2.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [95344.4, 86399.7, 78517.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1440.2, 1108.3, 1017.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [28331.7, 29194.4, 23898.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [5033.3, 5556.1, 7082.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [164944.4, 199293.7, 189399.8]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.3, 2.2, 1.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [78144.2, 91648.4, 90392.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1131.9, 1340.4, 1154.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [23453.3, 21799.1, 18220.6]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [3916.3, 3552.1, 3471.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [157341.3, 144619.5, 120989.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.6, 1.1, 1.6]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [68137.6, 66827.8, 52448.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1127.7, 851.7, 786.2]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 3
    line [9311.5, 7812.6, 5289.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [150273.0, 112911.0, 121416.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4.7, 4.1, 5.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [372778.1, 373769.6, 336406.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.2, 2.0, 2.6]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [195514.6, 187714.9, 176753.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2.7, 2.2, 2.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [47787.7, 38098.6, 35356.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4.7, 3.8, 4.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [137328.3, 128306.1, 108640.8]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.9, 2.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [73648.7, 75887.3, 69815.8]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [2.2, 1.9, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [11026.1, 16918.2, 15521.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [3.4, 4.1, 3.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [38312.0, 43711.1, 41478.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.6, 2.3, 1.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [22879.8, 21158.9, 20669.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [1.6, 2.2, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [144191.5, 140514.2, 134485.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [11248.1, 10707.8, 10302.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [260366.7, 236326.5, 235406.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.2, 2.7, 2.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [59382.1, 47163.0, 56325.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [4749.9, 5546.4, 3865.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [34412.2, 36085.4, 37382.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [4669.2, 3198.3, 3252.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [68108.7, 71660.9, 75806.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 1.9, 1.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [18186.3, 18219.7, 19870.3]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [905.4, 849.6, 808.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [13158.0, 8429.4, 10848.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [1280.2, 858.7, 1042.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [30461.1, 22198.7, 24478.9]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.2, 1.0, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [9951.3, 7008.1, 7229.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [295.6, 232.2, 265.3]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 3
    line [648.8, 451.0, 532.3]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 3
    line [5245.3, 3804.5, 4306.4]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 3
    line [2780.0, 2903.7, 1969.5]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 3
    line [1566.5, 1082.5, 1636.5]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 3
    line [38.4, 45.2, 34.0]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 3
    line [260.3, 256.5, 213.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 3
    line [755372.8, 643335.3, 840593.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 3
    line [450019.9, 386255.9, 516199.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 3
    line [1211615.7, 1025435.3, 1382544.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 3
    line [2.1, 2.4, 2.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 3
    line [13279.0, 8339.0, 11562.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [544.4, 463.4, 584.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 3
    line [121470.1, 79686.1, 103625.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 3
    line [74703.0, 46699.4, 60701.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 3
    line [217228.4, 134954.8, 180781.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.5, 2.4, 2.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 3
    line [13239.5, 6151.5, 9835.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [343.3, 199.6, 274.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 3
    line [21378.5, 26026.2, 24174.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 3
    line [10758.2, 12413.2, 12867.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 3
    line [50886.2, 58244.0, 54192.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 3
    line [1.8, 2.2, 1.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 3
    line [10427.3, 9883.8, 9577.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 3
    line [178.1, 212.9, 196.0]
```
