# Compose performance

Latest: `8ba86cadb0cd9b656a2133c5849bd6d5ffaaeeff` on 2026-12-23T030639Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 5.40 ms | 5.63 ms | +86.8% |
| animate-many/memory/mounted | 2074 KiB | 2074 KiB | +0.0% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animate-many/plain | 1.65 ms | 1.70 ms | +53.3% |
| animated-navigation.extreme/compose/burst | 6.15 ms | 6.40 ms | +37.9% |
| animated-navigation.extreme/compose/cold | 9.66 ms | 12.29 ms | +30.5% |
| animated-navigation.extreme/compose/counts | 58.48 ms | 58.48 ms | +37.4% |
| animated-navigation.extreme/compose/settle | 0.8 µs | 1.2 µs | +17.3% |
| animated-navigation.extreme/compose/steady | 20.38 ms | 21.59 ms | +48.2% |
| animated-navigation.extreme/compose/teardown | 2.33 ms | 2.90 ms | +30.0% |
| animated-navigation.extreme/memory/mounted | 6509 KiB | 6509 KiB | +0.0% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.extreme/plain/burst | 1.05 ms | 1.09 ms | +39.7% |
| animated-navigation.extreme/plain/cold | 4.11 ms | 7.23 ms | +25.8% |
| animated-navigation.extreme/plain/settle | 0.6 µs | 0.7 µs | +58.4% |
| animated-navigation.extreme/plain/steady | 13.45 ms | 13.92 ms | +33.3% |
| animated-navigation.extreme/plain/teardown | 3.20 ms | 3.93 ms | +11.5% |
| animated-navigation.large/compose/burst | 1.77 ms | 1.82 ms | -44.9% |
| animated-navigation.large/compose/cold | 3.48 ms | 5.74 ms | -41.7% |
| animated-navigation.large/compose/counts | 27.97 ms | 27.97 ms | -48.1% |
| animated-navigation.large/compose/settle | 0.5 µs | 0.7 µs | -41.0% |
| animated-navigation.large/compose/steady | 10.66 ms | 10.81 ms | -48.9% |
| animated-navigation.large/compose/teardown | 892.9 µs | 1.03 ms | -28.1% |
| animated-navigation.large/memory/mounted | 3253 KiB | 3253 KiB | +0.0% |
| animated-navigation.large/memory/teardown | 8 KiB | 8 KiB | — |
| animated-navigation.large/plain/burst | 391.8 µs | 415.7 µs | -45.6% |
| animated-navigation.large/plain/cold | 1.60 ms | 3.05 ms | -43.2% |
| animated-navigation.large/plain/settle | 0.4 µs | 0.5 µs | -54.7% |
| animated-navigation.large/plain/steady | 5.20 ms | 5.34 ms | -43.5% |
| animated-navigation.large/plain/teardown | 882.7 µs | 1.01 ms | -33.8% |
| animated-navigation.medium/compose/burst | 503.3 µs | 533.9 µs | -16.0% |
| animated-navigation.medium/compose/cold | 1.13 ms | 2.03 ms | -11.6% |
| animated-navigation.medium/compose/counts | 10.12 ms | 10.12 ms | -14.3% |
| animated-navigation.medium/compose/settle | 0.3 µs | 0.7 µs | -20.8% |
| animated-navigation.medium/compose/steady | 3.75 ms | 3.88 ms | -15.2% |
| animated-navigation.medium/compose/teardown | 312.8 µs | 573.6 µs | +43.9% |
| animated-navigation.medium/memory/mounted | 1067 KiB | 1067 KiB | +0.0% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.medium/plain/burst | 122.6 µs | 202.9 µs | -19.8% |
| animated-navigation.medium/plain/cold | 526.2 µs | 1.37 ms | +26.0% |
| animated-navigation.medium/plain/settle | 0.2 µs | 0.4 µs | -30.1% |
| animated-navigation.medium/plain/steady | 1.49 ms | 1.62 ms | -17.3% |
| animated-navigation.medium/plain/teardown | 135.3 µs | 313.5 µs | -20.7% |
| branch-swap/compose | 4.41 ms | 6.09 ms | +70.7% |
| branch-swap/memory/mounted | 23 KiB | 23 KiB | +0.0% |
| branch-swap/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| branch-swap/plain | 3.41 ms | 4.44 ms | +35.0% |
| cold-mount-100/compose | 741.3 µs | 911.9 µs | +37.0% |
| cold-mount-100/memory/mounted | 2439 KiB | 2439 KiB | -0.7% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 517.9 µs | 897.9 µs | +22.4% |
| cold-mount-1000/compose | 5.04 ms | 6.36 ms | -6.2% |
| cold-mount-1000/memory/mounted | 24043 KiB | 24043 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-1000/plain | 2.75 ms | 3.97 ms | -37.3% |
| cold-mount-10000/compose | 73.27 ms | 110.50 ms | -13.7% |
| cold-mount-10000/memory/mounted | 245529 KiB | 245529 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 8 KiB | 8 KiB | — |
| cold-mount-10000/plain | 79.88 ms | 91.35 ms | +23.2% |
| data-grid.extreme/compose/burst | 609.45 ms | 668.01 ms | +12.0% |
| data-grid.extreme/compose/cold | 380.59 ms | 432.71 ms | +19.0% |
| data-grid.extreme/compose/counts | 1098.73 ms | 1098.73 ms | +24.8% |
| data-grid.extreme/compose/settle | 2.4 µs | 2.7 µs | +89.1% |
| data-grid.extreme/compose/steady | 8.97 ms | 17.39 ms | +2.6% |
| data-grid.extreme/compose/teardown | 1.39 ms | 1.84 ms | +20.6% |
| data-grid.extreme/memory/mounted | 30375 KiB | 30375 KiB | -0.0% |
| data-grid.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| data-grid.extreme/plain/burst | 538.64 ms | 584.71 ms | +9.0% |
| data-grid.extreme/plain/cold | 351.93 ms | 376.47 ms | +15.4% |
| data-grid.extreme/plain/settle | 2.4 µs | 3.3 µs | +80.3% |
| data-grid.extreme/plain/steady | 10.99 ms | 21.25 ms | -12.8% |
| data-grid.extreme/plain/teardown | 720.9 µs | 924.2 µs | +51.9% |
| data-grid.large/compose/burst | 94.85 ms | 98.17 ms | -32.8% |
| data-grid.large/compose/cold | 52.60 ms | 59.07 ms | -33.2% |
| data-grid.large/compose/counts | 163.56 ms | 163.56 ms | -33.4% |
| data-grid.large/compose/settle | 1.9 µs | 2.3 µs | -1.6% |
| data-grid.large/compose/steady | 8.30 ms | 15.44 ms | -48.5% |
| data-grid.large/compose/teardown | 526.3 µs | 650.9 µs | -18.9% |
| data-grid.large/memory/mounted | 7046 KiB | 7046 KiB | +0.0% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.large/plain/burst | 79.18 ms | 81.59 ms | -34.2% |
| data-grid.large/plain/cold | 48.71 ms | 50.46 ms | -33.3% |
| data-grid.large/plain/settle | 2.0 µs | 20.3 µs | +2.2% |
| data-grid.large/plain/steady | 8.43 ms | 12.33 ms | -27.0% |
| data-grid.large/plain/teardown | 226.6 µs | 324.9 µs | +10.5% |
| data-grid.medium/compose/burst | 59.21 ms | 63.42 ms | +37.1% |
| data-grid.medium/compose/cold | 32.56 ms | 36.83 ms | +40.3% |
| data-grid.medium/compose/counts | 117.78 ms | 117.78 ms | +36.3% |
| data-grid.medium/compose/settle | 1.5 µs | 2.9 µs | -12.6% |
| data-grid.medium/compose/steady | 10.44 ms | 16.43 ms | +15.0% |
| data-grid.medium/compose/teardown | 322.1 µs | 415.7 µs | +23.1% |
| data-grid.medium/memory/mounted | 3668 KiB | 3668 KiB | -0.2% |
| data-grid.medium/memory/teardown | 0 KiB | 0 KiB | — |
| data-grid.medium/plain/burst | 49.68 ms | 50.95 ms | +39.0% |
| data-grid.medium/plain/cold | 30.50 ms | 31.62 ms | +44.3% |
| data-grid.medium/plain/settle | 1.4 µs | 2.0 µs | +13.4% |
| data-grid.medium/plain/steady | 6.19 ms | 9.87 ms | +30.1% |
| data-grid.medium/plain/teardown | 90.7 µs | 150.3 µs | +12.0% |
| dense-dashboard.extreme/compose/burst | 13.59 ms | 19.71 ms | +35.6% |
| dense-dashboard.extreme/compose/cold | 481.3 µs | 825.4 µs | +42.5% |
| dense-dashboard.extreme/compose/counts | 21.60 ms | 21.60 ms | +30.1% |
| dense-dashboard.extreme/compose/settle | 0.6 µs | 0.7 µs | -25.5% |
| dense-dashboard.extreme/compose/steady | 1.00 ms | 1.03 ms | +59.6% |
| dense-dashboard.extreme/compose/teardown | 503.3 µs | 607.3 µs | +31.4% |
| dense-dashboard.extreme/memory/mounted | 1315 KiB | 1315 KiB | +0.6% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 5.50 ms | 6.77 ms | +25.2% |
| dense-dashboard.extreme/plain/cold | 195.1 µs | 474.7 µs | +40.4% |
| dense-dashboard.extreme/plain/settle | 0.6 µs | 0.6 µs | -36.8% |
| dense-dashboard.extreme/plain/steady | 138.5 µs | 151.6 µs | +46.4% |
| dense-dashboard.extreme/plain/teardown | 206.7 µs | 298.6 µs | +25.3% |
| dense-dashboard.large/compose/burst | 5.52 ms | 8.02 ms | -38.2% |
| dense-dashboard.large/compose/cold | 302.1 µs | 722.3 µs | -16.4% |
| dense-dashboard.large/compose/counts | 9.16 ms | 9.16 ms | -36.3% |
| dense-dashboard.large/compose/settle | 0.8 µs | 1.0 µs | -3.9% |
| dense-dashboard.large/compose/steady | 632.3 µs | 676.9 µs | -37.0% |
| dense-dashboard.large/compose/teardown | 213.7 µs | 285.7 µs | -33.9% |
| dense-dashboard.large/memory/mounted | 692 KiB | 692 KiB | +0.0% |
| dense-dashboard.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| dense-dashboard.large/plain/burst | 1.71 ms | 2.87 ms | -56.0% |
| dense-dashboard.large/plain/cold | 104.2 µs | 266.2 µs | -23.5% |
| dense-dashboard.large/plain/settle | 0.9 µs | 1.1 µs | +52.6% |
| dense-dashboard.large/plain/steady | 93.2 µs | 97.2 µs | -32.8% |
| dense-dashboard.large/plain/teardown | 82.8 µs | 140.5 µs | -26.6% |
| dense-dashboard.medium/compose/burst | 1.90 ms | 3.03 ms | -9.5% |
| dense-dashboard.medium/compose/cold | 155.6 µs | 637.1 µs | -7.9% |
| dense-dashboard.medium/compose/counts | 4.00 ms | 4.00 ms | -13.3% |
| dense-dashboard.medium/compose/settle | 0.4 µs | 0.8 µs | -36.3% |
| dense-dashboard.medium/compose/steady | 527.0 µs | 566.7 µs | -15.9% |
| dense-dashboard.medium/compose/teardown | 76.9 µs | 131.7 µs | -18.8% |
| dense-dashboard.medium/memory/mounted | 337 KiB | 337 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 829.4 µs | 2.03 ms | +18.5% |
| dense-dashboard.medium/plain/cold | 64.7 µs | 182.1 µs | +7.3% |
| dense-dashboard.medium/plain/settle | 0.3 µs | 0.5 µs | -47.9% |
| dense-dashboard.medium/plain/steady | 76.4 µs | 83.7 µs | -16.5% |
| dense-dashboard.medium/plain/teardown | 32.2 µs | 45.9 µs | -11.9% |
| entities-identity-churn-10.extreme/compose/burst | 44.87 ms | 51.19 ms | -4.8% |
| entities-identity-churn-10.extreme/compose/cold | 25.08 ms | 39.66 ms | -37.8% |
| entities-identity-churn-10.extreme/compose/counts | 174.98 ms | 174.98 ms | -14.4% |
| entities-identity-churn-10.extreme/compose/settle | 1.8 µs | 2.1 µs | +14.8% |
| entities-identity-churn-10.extreme/compose/steady | 47.42 ms | 55.88 ms | -4.6% |
| entities-identity-churn-10.extreme/compose/teardown | 1.20 ms | 1.81 ms | -10.0% |
| entities-identity-churn-10.extreme/memory/mounted | 4486 KiB | 4486 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 15.72 ms | 23.62 ms | -2.2% |
| entities-identity-churn-10.extreme/plain/cold | 10.63 ms | 17.46 ms | +2.4% |
| entities-identity-churn-10.extreme/plain/settle | 1.7 µs | 2.1 µs | +9.1% |
| entities-identity-churn-10.extreme/plain/steady | 32.64 ms | 42.53 ms | +7.2% |
| entities-identity-churn-10.extreme/plain/teardown | 373.4 µs | 545.5 µs | -3.9% |
| entities-identity-churn-10.large/compose/burst | 14.14 ms | 19.38 ms | +34.1% |
| entities-identity-churn-10.large/compose/cold | 10.69 ms | 16.91 ms | +34.2% |
| entities-identity-churn-10.large/compose/counts | 62.39 ms | 62.39 ms | +39.0% |
| entities-identity-churn-10.large/compose/settle | 1.1 µs | 1.8 µs | -7.1% |
| entities-identity-churn-10.large/compose/steady | 17.16 ms | 18.87 ms | +32.1% |
| entities-identity-churn-10.large/compose/teardown | 398.0 µs | 675.5 µs | +23.4% |
| entities-identity-churn-10.large/memory/mounted | 1809 KiB | 1809 KiB | +0.0% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.large/plain/burst | 4.97 ms | 8.61 ms | +32.1% |
| entities-identity-churn-10.large/plain/cold | 3.42 ms | 5.44 ms | +27.2% |
| entities-identity-churn-10.large/plain/settle | 1.1 µs | 1.4 µs | +25.2% |
| entities-identity-churn-10.large/plain/steady | 11.52 ms | 12.54 ms | +58.3% |
| entities-identity-churn-10.large/plain/teardown | 106.8 µs | 244.4 µs | +24.1% |
| entities-identity-churn-10.medium/compose/burst | 6.76 ms | 9.61 ms | +41.1% |
| entities-identity-churn-10.medium/compose/cold | 3.71 ms | 8.19 ms | +16.4% |
| entities-identity-churn-10.medium/compose/counts | 26.79 ms | 26.79 ms | -1.6% |
| entities-identity-churn-10.medium/compose/settle | 1.6 µs | 2.3 µs | +104.7% |
| entities-identity-churn-10.medium/compose/steady | 5.14 ms | 6.40 ms | +3.8% |
| entities-identity-churn-10.medium/compose/teardown | 191.4 µs | 240.3 µs | +26.8% |
| entities-identity-churn-10.medium/memory/mounted | 966 KiB | 966 KiB | -0.1% |
| entities-identity-churn-10.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 1.84 ms | 4.10 ms | +8.9% |
| entities-identity-churn-10.medium/plain/cold | 1.76 ms | 2.83 ms | +92.6% |
| entities-identity-churn-10.medium/plain/settle | 0.9 µs | 2.3 µs | +7.8% |
| entities-identity-churn-10.medium/plain/steady | 3.11 ms | 5.29 ms | -4.5% |
| entities-identity-churn-10.medium/plain/teardown | 57.5 µs | 150.1 µs | +38.9% |
| entities-identity-churn-50.extreme/compose/burst | 43.30 ms | 49.33 ms | +26.7% |
| entities-identity-churn-50.extreme/compose/cold | 31.04 ms | 49.90 ms | +53.0% |
| entities-identity-churn-50.extreme/compose/counts | 302.46 ms | 302.46 ms | +14.8% |
| entities-identity-churn-50.extreme/compose/settle | 1.6 µs | 2.3 µs | -19.0% |
| entities-identity-churn-50.extreme/compose/steady | 141.87 ms | 173.83 ms | +4.5% |
| entities-identity-churn-50.extreme/compose/teardown | 1.16 ms | 1.40 ms | +15.3% |
| entities-identity-churn-50.extreme/memory/mounted | 4497 KiB | 4497 KiB | +0.2% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 17.09 ms | 29.08 ms | +12.8% |
| entities-identity-churn-50.extreme/plain/cold | 6.99 ms | 15.48 ms | +39.6% |
| entities-identity-churn-50.extreme/plain/settle | 1.7 µs | 2.1 µs | -15.0% |
| entities-identity-churn-50.extreme/plain/steady | 66.40 ms | 86.33 ms | +10.2% |
| entities-identity-churn-50.extreme/plain/teardown | 422.2 µs | 833.0 µs | +18.3% |
| entities-identity-churn-50.large/compose/burst | 14.85 ms | 19.21 ms | -20.4% |
| entities-identity-churn-50.large/compose/cold | 11.08 ms | 17.10 ms | +0.4% |
| entities-identity-churn-50.large/compose/counts | 106.45 ms | 106.45 ms | -9.9% |
| entities-identity-churn-50.large/compose/settle | 1.6 µs | 2.5 µs | +21.1% |
| entities-identity-churn-50.large/compose/steady | 50.62 ms | 59.86 ms | -5.5% |
| entities-identity-churn-50.large/compose/teardown | 436.2 µs | 779.2 µs | -9.0% |
| entities-identity-churn-50.large/memory/mounted | 1915 KiB | 1915 KiB | +0.0% |
| entities-identity-churn-50.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-50.large/plain/burst | 6.29 ms | 12.08 ms | +12.1% |
| entities-identity-churn-50.large/plain/cold | 2.73 ms | 5.96 ms | -33.7% |
| entities-identity-churn-50.large/plain/settle | 1.2 µs | 1.5 µs | +11.4% |
| entities-identity-churn-50.large/plain/steady | 20.39 ms | 26.74 ms | -5.0% |
| entities-identity-churn-50.large/plain/teardown | 131.9 µs | 198.4 µs | +4.5% |
| entities-identity-churn-50.medium/compose/burst | 6.49 ms | 10.41 ms | -35.0% |
| entities-identity-churn-50.medium/compose/cold | 3.48 ms | 6.11 ms | -50.4% |
| entities-identity-churn-50.medium/compose/counts | 50.56 ms | 50.56 ms | -29.0% |
| entities-identity-churn-50.medium/compose/settle | 1.1 µs | 1.3 µs | -22.8% |
| entities-identity-churn-50.medium/compose/steady | 16.82 ms | 25.56 ms | -32.1% |
| entities-identity-churn-50.medium/compose/teardown | 207.1 µs | 265.4 µs | -35.9% |
| entities-identity-churn-50.medium/memory/mounted | 1101 KiB | 1101 KiB | +1.5% |
| entities-identity-churn-50.medium/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| entities-identity-churn-50.medium/plain/burst | 2.39 ms | 3.84 ms | -20.1% |
| entities-identity-churn-50.medium/plain/cold | 863.7 µs | 1.71 ms | -39.9% |
| entities-identity-churn-50.medium/plain/settle | 0.9 µs | 1.1 µs | -3.3% |
| entities-identity-churn-50.medium/plain/steady | 7.43 ms | 11.32 ms | -35.6% |
| entities-identity-churn-50.medium/plain/teardown | 53.8 µs | 74.7 µs | -37.6% |
| entities-identity-churn.extreme/compose/burst | 44.93 ms | 59.03 ms | -19.6% |
| entities-identity-churn.extreme/compose/cold | 28.50 ms | 40.91 ms | -25.1% |
| entities-identity-churn.extreme/compose/counts | 190.59 ms | 190.59 ms | -25.1% |
| entities-identity-churn.extreme/compose/settle | 2.2 µs | 2.4 µs | +27.3% |
| entities-identity-churn.extreme/compose/steady | 79.38 ms | 93.27 ms | -12.4% |
| entities-identity-churn.extreme/compose/teardown | 1.31 ms | 1.45 ms | -11.6% |
| entities-identity-churn.extreme/memory/mounted | 4831 KiB | 4831 KiB | +0.1% |
| entities-identity-churn.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.extreme/plain/burst | 16.42 ms | 26.89 ms | -6.6% |
| entities-identity-churn.extreme/plain/cold | 7.69 ms | 13.29 ms | -26.5% |
| entities-identity-churn.extreme/plain/settle | 1.6 µs | 2.1 µs | -7.5% |
| entities-identity-churn.extreme/plain/steady | 43.38 ms | 54.59 ms | -1.1% |
| entities-identity-churn.extreme/plain/teardown | 429.2 µs | 626.3 µs | -6.0% |
| entities-identity-churn.large/compose/burst | 10.74 ms | 16.32 ms | +1.0% |
| entities-identity-churn.large/compose/cold | 8.21 ms | 12.51 ms | +14.9% |
| entities-identity-churn.large/compose/counts | 64.98 ms | 64.98 ms | -6.7% |
| entities-identity-churn.large/compose/settle | 1.4 µs | 2.2 µs | +24.4% |
| entities-identity-churn.large/compose/steady | 17.91 ms | 22.86 ms | -16.0% |
| entities-identity-churn.large/compose/teardown | 266.8 µs | 381.8 µs | -14.9% |
| entities-identity-churn.large/memory/mounted | 1816 KiB | 1816 KiB | +0.9% |
| entities-identity-churn.large/memory/teardown | 9 KiB | 9 KiB | — |
| entities-identity-churn.large/plain/burst | 3.12 ms | 7.60 ms | -19.1% |
| entities-identity-churn.large/plain/cold | 1.98 ms | 8.22 ms | +13.0% |
| entities-identity-churn.large/plain/settle | 0.9 µs | 1.2 µs | -3.5% |
| entities-identity-churn.large/plain/steady | 8.71 ms | 11.40 ms | -12.8% |
| entities-identity-churn.large/plain/teardown | 72.5 µs | 107.5 µs | -14.3% |
| entities-identity-churn.medium/compose/burst | 8.53 ms | 12.58 ms | +29.5% |
| entities-identity-churn.medium/compose/cold | 5.19 ms | 9.03 ms | +44.6% |
| entities-identity-churn.medium/compose/counts | 38.80 ms | 38.80 ms | +21.2% |
| entities-identity-churn.medium/compose/settle | 1.0 µs | 1.9 µs | +0.1% |
| entities-identity-churn.medium/compose/steady | 12.96 ms | 15.71 ms | +38.5% |
| entities-identity-churn.medium/compose/teardown | 222.6 µs | 346.8 µs | +28.3% |
| entities-identity-churn.medium/memory/mounted | 1042 KiB | 1042 KiB | +0.9% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.medium/plain/burst | 2.39 ms | 3.60 ms | +28.9% |
| entities-identity-churn.medium/plain/cold | 1.21 ms | 3.00 ms | -5.9% |
| entities-identity-churn.medium/plain/settle | 0.8 µs | 1.1 µs | -3.4% |
| entities-identity-churn.medium/plain/steady | 7.42 ms | 10.49 ms | +27.7% |
| entities-identity-churn.medium/plain/teardown | 59.8 µs | 85.1 µs | +11.4% |
| entities-integrated.extreme/compose/burst | 8.47 ms | 10.00 ms | -55.8% |
| entities-integrated.extreme/compose/cold | 74.54 ms | 86.79 ms | -29.4% |
| entities-integrated.extreme/compose/counts | 194.69 ms | 194.69 ms | -39.0% |
| entities-integrated.extreme/compose/settle | 1.3 µs | 1.8 µs | -35.9% |
| entities-integrated.extreme/compose/steady | 49.46 ms | 65.94 ms | -47.8% |
| entities-integrated.extreme/compose/teardown | 35.92 ms | 38.49 ms | -42.7% |
| entities-integrated.extreme/memory/mounted | 44866 KiB | 44866 KiB | -1.0% |
| entities-integrated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.extreme/plain/burst | 3.46 ms | 4.71 ms | -48.7% |
| entities-integrated.extreme/plain/cold | 24.22 ms | 38.70 ms | -15.5% |
| entities-integrated.extreme/plain/settle | 0.9 µs | 1.3 µs | -54.9% |
| entities-integrated.extreme/plain/steady | 14.98 ms | 20.83 ms | -45.8% |
| entities-integrated.extreme/plain/teardown | 17.11 ms | 19.13 ms | -29.1% |
| entities-integrated.large/compose/burst | 8.97 ms | 14.09 ms | -3.1% |
| entities-integrated.large/compose/cold | 31.30 ms | 44.15 ms | -26.7% |
| entities-integrated.large/compose/counts | 123.23 ms | 123.23 ms | -24.8% |
| entities-integrated.large/compose/settle | 1.7 µs | 2.0 µs | +14.1% |
| entities-integrated.large/compose/steady | 41.66 ms | 49.31 ms | -24.3% |
| entities-integrated.large/compose/teardown | 15.89 ms | 18.70 ms | -5.6% |
| entities-integrated.large/memory/mounted | 18714 KiB | 18714 KiB | +0.0% |
| entities-integrated.large/memory/teardown | 9 KiB | 9 KiB | — |
| entities-integrated.large/plain/burst | 2.63 ms | 4.35 ms | -16.3% |
| entities-integrated.large/plain/cold | 10.46 ms | 18.69 ms | -16.1% |
| entities-integrated.large/plain/settle | 1.2 µs | 1.6 µs | +36.6% |
| entities-integrated.large/plain/steady | 11.72 ms | 14.69 ms | -12.6% |
| entities-integrated.large/plain/teardown | 5.37 ms | 6.46 ms | -8.2% |
| entities-integrated.medium/compose/burst | 4.09 ms | 5.07 ms | -17.2% |
| entities-integrated.medium/compose/cold | 11.11 ms | 22.85 ms | -25.6% |
| entities-integrated.medium/compose/counts | 58.03 ms | 58.03 ms | +0.6% |
| entities-integrated.medium/compose/settle | 1.4 µs | 1.8 µs | +82.2% |
| entities-integrated.medium/compose/steady | 20.14 ms | 26.61 ms | -15.0% |
| entities-integrated.medium/compose/teardown | 5.63 ms | 7.55 ms | +8.6% |
| entities-integrated.medium/memory/mounted | 10127 KiB | 10127 KiB | +0.1% |
| entities-integrated.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-integrated.medium/plain/burst | 1.29 ms | 3.56 ms | -14.4% |
| entities-integrated.medium/plain/cold | 4.10 ms | 12.15 ms | +29.5% |
| entities-integrated.medium/plain/settle | 0.8 µs | 1.6 µs | +2.8% |
| entities-integrated.medium/plain/steady | 6.08 ms | 9.81 ms | -11.4% |
| entities-integrated.medium/plain/teardown | 1.67 ms | 3.15 ms | -2.3% |
| entities-relevance-saturated.extreme/compose/burst | 69.09 ms | 82.01 ms | +3.5% |
| entities-relevance-saturated.extreme/compose/cold | 25.58 ms | 33.89 ms | +8.6% |
| entities-relevance-saturated.extreme/compose/counts | 228.41 ms | 228.41 ms | +21.7% |
| entities-relevance-saturated.extreme/compose/settle | 1.7 µs | 2.8 µs | -27.7% |
| entities-relevance-saturated.extreme/compose/steady | 50.46 ms | 82.40 ms | +7.6% |
| entities-relevance-saturated.extreme/compose/teardown | 11.56 ms | 12.09 ms | -8.0% |
| entities-relevance-saturated.extreme/memory/mounted | 13612 KiB | 13612 KiB | -0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 17.17 ms | 34.25 ms | +18.1% |
| entities-relevance-saturated.extreme/plain/cold | 8.54 ms | 25.01 ms | +7.3% |
| entities-relevance-saturated.extreme/plain/settle | 1.8 µs | 2.3 µs | -12.6% |
| entities-relevance-saturated.extreme/plain/steady | 101.47 ms | 112.72 ms | +19.6% |
| entities-relevance-saturated.extreme/plain/teardown | 2.67 ms | 3.44 ms | +38.7% |
| entities-relevance-saturated.large/compose/burst | 27.90 ms | 37.68 ms | +24.8% |
| entities-relevance-saturated.large/compose/cold | 9.90 ms | 15.18 ms | +13.3% |
| entities-relevance-saturated.large/compose/counts | 79.91 ms | 79.91 ms | +40.1% |
| entities-relevance-saturated.large/compose/settle | 1.4 µs | 1.7 µs | +7.0% |
| entities-relevance-saturated.large/compose/steady | 15.14 ms | 23.24 ms | +23.2% |
| entities-relevance-saturated.large/compose/teardown | 2.79 ms | 3.03 ms | +12.5% |
| entities-relevance-saturated.large/memory/mounted | 5419 KiB | 5419 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-relevance-saturated.large/plain/burst | 6.70 ms | 10.42 ms | +41.7% |
| entities-relevance-saturated.large/plain/cold | 4.17 ms | 9.06 ms | +98.7% |
| entities-relevance-saturated.large/plain/settle | 1.4 µs | 2.1 µs | +23.4% |
| entities-relevance-saturated.large/plain/steady | 35.80 ms | 40.48 ms | +52.8% |
| entities-relevance-saturated.large/plain/teardown | 927.3 µs | 1.12 ms | +5.9% |
| entities-relevance-saturated.medium/compose/burst | 11.84 ms | 16.97 ms | -14.1% |
| entities-relevance-saturated.medium/compose/cold | 4.63 ms | 8.46 ms | -31.2% |
| entities-relevance-saturated.medium/compose/counts | 35.22 ms | 35.22 ms | -4.6% |
| entities-relevance-saturated.medium/compose/settle | 1.4 µs | 1.8 µs | +75.4% |
| entities-relevance-saturated.medium/compose/steady | 7.88 ms | 12.22 ms | -2.0% |
| entities-relevance-saturated.medium/compose/teardown | 1.07 ms | 1.17 ms | -6.0% |
| entities-relevance-saturated.medium/memory/mounted | 2708 KiB | 2708 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-relevance-saturated.medium/plain/burst | 2.55 ms | 4.53 ms | -15.0% |
| entities-relevance-saturated.medium/plain/cold | 1.44 ms | 4.81 ms | -40.7% |
| entities-relevance-saturated.medium/plain/settle | 1.2 µs | 1.7 µs | +69.5% |
| entities-relevance-saturated.medium/plain/steady | 14.89 ms | 17.92 ms | -13.3% |
| entities-relevance-saturated.medium/plain/teardown | 460.1 µs | 595.3 µs | +6.1% |
| entities-relevance-sweep.extreme/compose/burst | 133.01 ms | 153.51 ms | -0.7% |
| entities-relevance-sweep.extreme/compose/cold | 24.60 ms | 53.17 ms | -15.5% |
| entities-relevance-sweep.extreme/compose/counts | 360.21 ms | 360.21 ms | -3.3% |
| entities-relevance-sweep.extreme/compose/settle | 1.9 µs | 2.2 µs | +5.3% |
| entities-relevance-sweep.extreme/compose/steady | 121.51 ms | 154.04 ms | -0.7% |
| entities-relevance-sweep.extreme/compose/teardown | 13.84 ms | 16.31 ms | +6.9% |
| entities-relevance-sweep.extreme/memory/mounted | 13778 KiB | 13778 KiB | +0.0% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.extreme/plain/burst | 32.51 ms | 48.02 ms | -1.9% |
| entities-relevance-sweep.extreme/plain/cold | 9.92 ms | 22.40 ms | -6.9% |
| entities-relevance-sweep.extreme/plain/settle | 1.9 µs | 2.3 µs | +23.6% |
| entities-relevance-sweep.extreme/plain/steady | 27.98 ms | 45.21 ms | +4.6% |
| entities-relevance-sweep.extreme/plain/teardown | 3.26 ms | 3.86 ms | -2.8% |
| entities-relevance-sweep.large/compose/burst | 44.70 ms | 52.41 ms | +16.4% |
| entities-relevance-sweep.large/compose/cold | 10.02 ms | 23.40 ms | +29.1% |
| entities-relevance-sweep.large/compose/counts | 136.80 ms | 136.80 ms | +34.4% |
| entities-relevance-sweep.large/compose/settle | 1.7 µs | 2.1 µs | -4.7% |
| entities-relevance-sweep.large/compose/steady | 46.68 ms | 58.57 ms | +30.6% |
| entities-relevance-sweep.large/compose/teardown | 2.97 ms | 4.88 ms | +4.1% |
| entities-relevance-sweep.large/memory/mounted | 5523 KiB | 5523 KiB | -0.1% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.large/plain/burst | 9.23 ms | 21.08 ms | +21.4% |
| entities-relevance-sweep.large/plain/cold | 2.98 ms | 10.02 ms | +24.9% |
| entities-relevance-sweep.large/plain/settle | 1.4 µs | 1.7 µs | +26.9% |
| entities-relevance-sweep.large/plain/steady | 10.19 ms | 13.27 ms | +28.2% |
| entities-relevance-sweep.large/plain/teardown | 895.5 µs | 1.60 ms | +22.9% |
| entities-relevance-sweep.medium/compose/burst | 11.14 ms | 13.73 ms | -46.2% |
| entities-relevance-sweep.medium/compose/cold | 3.23 ms | 6.92 ms | -28.2% |
| entities-relevance-sweep.medium/compose/counts | 33.09 ms | 33.09 ms | -47.0% |
| entities-relevance-sweep.medium/compose/settle | 0.6 µs | 0.8 µs | -69.3% |
| entities-relevance-sweep.medium/compose/steady | 10.39 ms | 14.25 ms | -42.3% |
| entities-relevance-sweep.medium/compose/teardown | 663.8 µs | 842.0 µs | -46.3% |
| entities-relevance-sweep.medium/memory/mounted | 2773 KiB | 2773 KiB | -0.3% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.medium/plain/burst | 2.83 ms | 5.98 ms | -56.9% |
| entities-relevance-sweep.medium/plain/cold | 1.48 ms | 1.85 ms | -17.8% |
| entities-relevance-sweep.medium/plain/settle | 0.4 µs | 0.7 µs | -66.1% |
| entities-relevance-sweep.medium/plain/steady | 2.98 ms | 4.66 ms | -40.8% |
| entities-relevance-sweep.medium/plain/teardown | 191.4 µs | 530.6 µs | -65.0% |
| entity-labels-sparse.extreme/compose/burst | 26.62 ms | 32.81 ms | -22.4% |
| entity-labels-sparse.extreme/compose/cold | 17.53 ms | 25.69 ms | -33.4% |
| entity-labels-sparse.extreme/compose/counts | 83.32 ms | 83.32 ms | -26.8% |
| entity-labels-sparse.extreme/compose/settle | 1.6 µs | 2.0 µs | -14.2% |
| entity-labels-sparse.extreme/compose/steady | 2.61 ms | 3.17 ms | -24.0% |
| entity-labels-sparse.extreme/compose/teardown | 11.28 ms | 11.82 ms | -20.5% |
| entity-labels-sparse.extreme/memory/mounted | 12717 KiB | 12717 KiB | +0.1% |
| entity-labels-sparse.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.extreme/plain/burst | 8.14 ms | 10.88 ms | -26.5% |
| entity-labels-sparse.extreme/plain/cold | 6.45 ms | 11.39 ms | -38.7% |
| entity-labels-sparse.extreme/plain/settle | 1.1 µs | 1.4 µs | +6.6% |
| entity-labels-sparse.extreme/plain/steady | 809.8 µs | 985.4 µs | -17.7% |
| entity-labels-sparse.extreme/plain/teardown | 5.50 ms | 6.26 ms | -13.4% |
| entity-labels-sparse.large/compose/burst | 10.63 ms | 12.31 ms | -24.4% |
| entity-labels-sparse.large/compose/cold | 7.23 ms | 11.88 ms | -44.6% |
| entity-labels-sparse.large/compose/counts | 31.46 ms | 31.46 ms | -31.1% |
| entity-labels-sparse.large/compose/settle | 1.2 µs | 1.4 µs | -0.8% |
| entity-labels-sparse.large/compose/steady | 1.25 ms | 1.38 ms | -21.3% |
| entity-labels-sparse.large/compose/teardown | 3.62 ms | 4.31 ms | -24.6% |
| entity-labels-sparse.large/memory/mounted | 6611 KiB | 6611 KiB | +0.1% |
| entity-labels-sparse.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.large/plain/burst | 2.72 ms | 4.47 ms | -37.1% |
| entity-labels-sparse.large/plain/cold | 3.08 ms | 4.96 ms | -39.7% |
| entity-labels-sparse.large/plain/settle | 0.9 µs | 0.9 µs | +25.3% |
| entity-labels-sparse.large/plain/steady | 341.5 µs | 514.3 µs | -23.7% |
| entity-labels-sparse.large/plain/teardown | 1.67 ms | 1.82 ms | -6.9% |
| entity-labels-sparse.medium/compose/burst | 5.17 ms | 6.96 ms | +32.4% |
| entity-labels-sparse.medium/compose/cold | 5.17 ms | 8.07 ms | +82.2% |
| entity-labels-sparse.medium/compose/counts | 21.25 ms | 21.25 ms | +47.2% |
| entity-labels-sparse.medium/compose/settle | 0.6 µs | 0.7 µs | -26.0% |
| entity-labels-sparse.medium/compose/steady | 753.2 µs | 801.4 µs | +45.6% |
| entity-labels-sparse.medium/compose/teardown | 1.29 ms | 1.51 ms | +16.4% |
| entity-labels-sparse.medium/memory/mounted | 2921 KiB | 2921 KiB | +0.0% |
| entity-labels-sparse.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entity-labels-sparse.medium/plain/burst | 1.35 ms | 2.51 ms | -1.9% |
| entity-labels-sparse.medium/plain/cold | 1.31 ms | 2.73 ms | +48.0% |
| entity-labels-sparse.medium/plain/settle | 0.5 µs | 0.6 µs | -36.6% |
| entity-labels-sparse.medium/plain/steady | 203.8 µs | 213.6 µs | +36.9% |
| entity-labels-sparse.medium/plain/teardown | 501.3 µs | 576.3 µs | +19.6% |
| entity-labels.extreme/compose/burst | 16.14 ms | 22.26 ms | -50.3% |
| entity-labels.extreme/compose/cold | 16.05 ms | 21.61 ms | -31.3% |
| entity-labels.extreme/compose/counts | 69.51 ms | 69.51 ms | -28.8% |
| entity-labels.extreme/compose/settle | 0.8 µs | 1.0 µs | -60.9% |
| entity-labels.extreme/compose/steady | 10.62 ms | 13.58 ms | -33.1% |
| entity-labels.extreme/compose/teardown | 7.94 ms | 9.17 ms | -39.4% |
| entity-labels.extreme/memory/mounted | 13413 KiB | 13413 KiB | -0.1% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.extreme/plain/burst | 5.98 ms | 9.37 ms | -37.9% |
| entity-labels.extreme/plain/cold | 4.44 ms | 9.36 ms | -37.8% |
| entity-labels.extreme/plain/settle | 0.5 µs | 1.1 µs | -52.1% |
| entity-labels.extreme/plain/steady | 466.0 µs | 700.2 µs | -50.2% |
| entity-labels.extreme/plain/teardown | 3.95 ms | 5.78 ms | -36.5% |
| entity-labels.large/compose/burst | 11.31 ms | 13.13 ms | -34.0% |
| entity-labels.large/compose/cold | 9.28 ms | 13.96 ms | -35.1% |
| entity-labels.large/compose/counts | 47.56 ms | 47.56 ms | -40.2% |
| entity-labels.large/compose/settle | 1.1 µs | 1.2 µs | -37.3% |
| entity-labels.large/compose/steady | 6.50 ms | 7.82 ms | -50.9% |
| entity-labels.large/compose/teardown | 4.04 ms | 4.50 ms | -29.3% |
| entity-labels.large/memory/mounted | 6977 KiB | 6977 KiB | +0.1% |
| entity-labels.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entity-labels.large/plain/burst | 2.53 ms | 5.60 ms | -39.3% |
| entity-labels.large/plain/cold | 2.04 ms | 4.31 ms | -61.2% |
| entity-labels.large/plain/settle | 0.9 µs | 1.0 µs | -11.9% |
| entity-labels.large/plain/steady | 336.7 µs | 380.3 µs | -33.0% |
| entity-labels.large/plain/teardown | 1.66 ms | 1.76 ms | -13.4% |
| entity-labels.medium/compose/burst | 3.01 ms | 4.26 ms | -38.7% |
| entity-labels.medium/compose/cold | 2.40 ms | 4.49 ms | -37.2% |
| entity-labels.medium/compose/counts | 11.43 ms | 11.43 ms | -35.0% |
| entity-labels.medium/compose/settle | 0.4 µs | 0.5 µs | -49.9% |
| entity-labels.medium/compose/steady | 2.30 ms | 2.59 ms | -29.6% |
| entity-labels.medium/compose/teardown | 850.0 µs | 1.06 ms | -36.3% |
| entity-labels.medium/memory/mounted | 3089 KiB | 3089 KiB | -0.3% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 766.1 µs | 1.82 ms | -48.4% |
| entity-labels.medium/plain/cold | 845.4 µs | 1.92 ms | -55.0% |
| entity-labels.medium/plain/settle | 0.4 µs | 0.4 µs | -49.7% |
| entity-labels.medium/plain/steady | 119.0 µs | 122.0 µs | -29.7% |
| entity-labels.medium/plain/teardown | 303.8 µs | 374.1 µs | -37.7% |
| events/compose | 10.27 ms | 14.03 ms | +9.0% |
| events/memory/mounted | 1 KiB | 1 KiB | — |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 9.52 ms | 12.03 ms | +21.5% |
| inspector.extreme/compose/burst | 7.24 ms | 7.57 ms | +30.1% |
| inspector.extreme/compose/cold | 20.00 ms | 27.59 ms | +46.8% |
| inspector.extreme/compose/counts | 34.82 ms | 34.82 ms | +31.2% |
| inspector.extreme/compose/settle | 1.3 µs | 2.1 µs | +21.6% |
| inspector.extreme/compose/steady | 219.9 µs | 245.3 µs | +46.2% |
| inspector.extreme/compose/teardown | 2.50 ms | 2.70 ms | +27.9% |
| inspector.extreme/memory/mounted | 18656 KiB | 18656 KiB | +0.0% |
| inspector.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| inspector.extreme/plain/burst | 1.67 ms | 2.33 ms | +34.6% |
| inspector.extreme/plain/cold | 7.46 ms | 12.08 ms | +27.4% |
| inspector.extreme/plain/settle | 0.8 µs | 1.1 µs | -14.2% |
| inspector.extreme/plain/steady | 82.9 µs | 103.0 µs | +6.0% |
| inspector.extreme/plain/teardown | 5.15 ms | 5.47 ms | +6.0% |
| inspector.large/compose/burst | 2.68 ms | 3.19 ms | -27.2% |
| inspector.large/compose/cold | 6.87 ms | 9.64 ms | -4.0% |
| inspector.large/compose/counts | 18.09 ms | 18.09 ms | -7.5% |
| inspector.large/compose/settle | 1.0 µs | 1.2 µs | +68.3% |
| inspector.large/compose/steady | 174.2 µs | 194.3 µs | -10.0% |
| inspector.large/compose/teardown | 1.09 ms | 1.43 ms | +1.4% |
| inspector.large/memory/mounted | 6669 KiB | 6669 KiB | +0.1% |
| inspector.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| inspector.large/plain/burst | 586.3 µs | 781.1 µs | -26.1% |
| inspector.large/plain/cold | 2.82 ms | 4.63 ms | -4.9% |
| inspector.large/plain/settle | 0.5 µs | 0.7 µs | +8.5% |
| inspector.large/plain/steady | 65.0 µs | 73.3 µs | +0.2% |
| inspector.large/plain/teardown | 1.64 ms | 1.92 ms | +5.0% |
| inspector.medium/compose/burst | 1.32 ms | 1.42 ms | +76.6% |
| inspector.medium/compose/cold | 2.30 ms | 3.45 ms | +83.2% |
| inspector.medium/compose/counts | 5.82 ms | 5.82 ms | +59.2% |
| inspector.medium/compose/settle | 0.5 µs | 0.6 µs | +1.0% |
| inspector.medium/compose/steady | 187.4 µs | 205.3 µs | +54.9% |
| inspector.medium/compose/teardown | 397.9 µs | 534.0 µs | +45.0% |
| inspector.medium/memory/mounted | 1924 KiB | 1924 KiB | +0.0% |
| inspector.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| inspector.medium/plain/burst | 248.1 µs | 319.1 µs | +51.0% |
| inspector.medium/plain/cold | 869.5 µs | 2.12 ms | +36.7% |
| inspector.medium/plain/settle | 0.4 µs | 0.5 µs | +13.8% |
| inspector.medium/plain/steady | 62.8 µs | 70.5 µs | +28.3% |
| inspector.medium/plain/teardown | 352.8 µs | 472.5 µs | +37.3% |
| keyed-append/compose | 748.7 µs | 1.10 ms | -34.4% |
| keyed-append/memory/mounted | 2313 KiB | 2313 KiB | +0.0% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-append/plain | 1.12 ms | 1.42 ms | -34.7% |
| keyed-insert/compose | 1.36 ms | 1.79 ms | -5.7% |
| keyed-insert/memory/mounted | 2306 KiB | 2306 KiB | +0.0% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-insert/plain | 1.24 ms | 1.47 ms | +4.3% |
| keyed-prepend/compose | 3.51 ms | 3.82 ms | +43.7% |
| keyed-prepend/memory/mounted | 2305 KiB | 2305 KiB | +0.0% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-prepend/plain | 1.73 ms | 2.02 ms | +30.0% |
| keyed-remove/compose | 1.92 ms | 2.43 ms | -27.6% |
| keyed-remove/memory/mounted | 2309 KiB | 2309 KiB | +0.0% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-remove/plain | 1.40 ms | 1.94 ms | -17.4% |
| keyed-replace/compose | 39.30 ms | 43.44 ms | -29.0% |
| keyed-replace/memory/mounted | 2357 KiB | 2357 KiB | +0.0% |
| keyed-replace/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| keyed-replace/plain | 21.51 ms | 26.56 ms | -34.2% |
| keyed-reverse/compose | 1.37 ms | 1.57 ms | -8.9% |
| keyed-reverse/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-reverse/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| keyed-reverse/plain | 836.7 µs | 940.3 µs | -17.6% |
| keyed-rotate/compose | 1.53 ms | 1.63 ms | -48.4% |
| keyed-rotate/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-rotate/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-rotate/plain | 983.5 µs | 1.05 ms | -31.0% |
| keyed-shuffle/compose | 2.89 ms | 3.04 ms | +79.1% |
| keyed-shuffle/memory/mounted | 2325 KiB | 2325 KiB | +0.0% |
| keyed-shuffle/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-shuffle/plain | 1.46 ms | 1.60 ms | +38.4% |
| mount-cycles/compose | 15.35 ms | 25.29 ms | -33.1% |
| mount-cycles/memory/mounted | 1 KiB | 1 KiB | -88.9% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/plain | 13.46 ms | 15.25 ms | -42.5% |
| mount-dispose/compose | 7.35 ms | 13.33 ms | -21.2% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 6.96 ms | 8.02 ms | -5.9% |
| ordered-window-scroll/compose | 203.2 µs | 224.0 µs | -18.1% |
| ordered-window-scroll/memory/mounted | 1182 KiB | 1182 KiB | +0.0% |
| ordered-window-scroll/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| projection-keyed-append-500/compose | 11.11 ms | 12.20 ms | +89.6% |
| projection-keyed-append-500/memory/mounted | 3417 KiB | 3417 KiB | +0.2% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/plain | 2.16 ms | 3.35 ms | +19.7% |
| projection-observe-100/compose | 1.08 ms | 1.81 ms | -16.7% |
| projection-observe-100/memory/mounted | 73 KiB | 73 KiB | +12.3% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 688.5 µs | 717.2 µs | -26.9% |
| projection-selection-500/memory/mounted | 4342 KiB | 4342 KiB | +0.2% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/plain | 102.2 µs | 107.3 µs | -22.4% |
| scene-2d.extreme/compose/burst | 13.51 ms | 20.67 ms | -48.4% |
| scene-2d.extreme/compose/cold | 5.76 ms | 10.87 ms | -29.8% |
| scene-2d.extreme/compose/counts | 109.32 ms | 109.32 ms | -32.4% |
| scene-2d.extreme/compose/settle | 0.9 µs | 1.4 µs | -63.5% |
| scene-2d.extreme/compose/steady | 46.64 ms | 57.29 ms | -27.3% |
| scene-2d.extreme/compose/teardown | 628.0 µs | 1.18 ms | -43.0% |
| scene-2d.extreme/memory/mounted | 10241 KiB | 10241 KiB | -0.2% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.extreme/plain/burst | 5.97 ms | 9.49 ms | -18.4% |
| scene-2d.extreme/plain/cold | 934.4 µs | 1.61 ms | -28.0% |
| scene-2d.extreme/plain/settle | 0.6 µs | 1.0 µs | -76.4% |
| scene-2d.extreme/plain/steady | 28.84 ms | 33.05 ms | -20.0% |
| scene-2d.extreme/plain/teardown | 285.9 µs | 405.8 µs | -55.1% |
| scene-2d.large/compose/burst | 22.20 ms | 29.94 ms | -25.1% |
| scene-2d.large/compose/cold | 6.22 ms | 7.60 ms | +5.7% |
| scene-2d.large/compose/counts | 174.16 ms | 174.16 ms | -11.6% |
| scene-2d.large/compose/settle | 1.7 µs | 2.1 µs | +27.6% |
| scene-2d.large/compose/steady | 74.93 ms | 81.76 ms | -17.0% |
| scene-2d.large/compose/teardown | 993.9 µs | 1.64 ms | -22.6% |
| scene-2d.large/memory/mounted | 4272 KiB | 4272 KiB | -0.2% |
| scene-2d.large/memory/teardown | 1 KiB | 1 KiB | — |
| scene-2d.large/plain/burst | 7.42 ms | 13.66 ms | -23.0% |
| scene-2d.large/plain/cold | 1.37 ms | 3.52 ms | -33.6% |
| scene-2d.large/plain/settle | 1.4 µs | 1.7 µs | +22.1% |
| scene-2d.large/plain/steady | 43.89 ms | 50.31 ms | -22.3% |
| scene-2d.large/plain/teardown | 514.6 µs | 891.3 µs | +3.2% |
| scene-2d.medium/compose/burst | 9.57 ms | 10.32 ms | -39.1% |
| scene-2d.medium/compose/cold | 1.72 ms | 1.85 ms | -65.5% |
| scene-2d.medium/compose/counts | 68.23 ms | 68.23 ms | -38.6% |
| scene-2d.medium/compose/settle | 0.5 µs | 0.7 µs | -68.6% |
| scene-2d.medium/compose/steady | 33.31 ms | 33.57 ms | -26.6% |
| scene-2d.medium/compose/teardown | 396.1 µs | 410.8 µs | -55.6% |
| scene-2d.medium/memory/mounted | 2358 KiB | 2358 KiB | +0.0% |
| scene-2d.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.medium/plain/burst | 3.39 ms | 5.13 ms | -56.0% |
| scene-2d.medium/plain/cold | 743.3 µs | 1.60 ms | -36.1% |
| scene-2d.medium/plain/settle | 0.5 µs | 0.6 µs | -73.9% |
| scene-2d.medium/plain/steady | 21.38 ms | 23.82 ms | -27.8% |
| scene-2d.medium/plain/teardown | 220.7 µs | 305.4 µs | -44.8% |
| scene-3d/compose | 3.61 ms | 4.47 ms | -31.0% |
| scene-3d/memory/mounted | 1349 KiB | 1349 KiB | -0.6% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-3d/plain | 1.63 ms | 2.25 ms | -39.2% |
| session-cycle.extreme/compose/burst | 107.32 ms | 129.28 ms | -29.7% |
| session-cycle.extreme/compose/cold | 4.0 µs | 6.5 µs | -17.7% |
| session-cycle.extreme/compose/counts | 238.64 ms | 238.64 ms | -24.9% |
| session-cycle.extreme/compose/settle | 1.7 µs | 2.4 µs | -28.7% |
| session-cycle.extreme/compose/steady | 120.37 ms | 187.96 ms | -31.7% |
| session-cycle.extreme/compose/teardown | 2.2 µs | 2.3 µs | -4.2% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.extreme/plain/burst | 76.27 ms | 133.99 ms | -38.9% |
| session-cycle.extreme/plain/cold | 4.0 µs | 5.4 µs | -17.2% |
| session-cycle.extreme/plain/settle | 1.9 µs | 2.5 µs | -29.3% |
| session-cycle.extreme/plain/steady | 140.21 ms | 209.96 ms | -35.0% |
| session-cycle.extreme/plain/teardown | 2.0 µs | 2.3 µs | -25.1% |
| session-cycle.large/compose/burst | 31.06 ms | 55.41 ms | -39.5% |
| session-cycle.large/compose/cold | 4.0 µs | 6.8 µs | -20.3% |
| session-cycle.large/compose/counts | 89.43 ms | 89.43 ms | -21.9% |
| session-cycle.large/compose/settle | 1.5 µs | 2.1 µs | -38.4% |
| session-cycle.large/compose/steady | 43.67 ms | 65.33 ms | -33.1% |
| session-cycle.large/compose/teardown | 1.9 µs | 2.2 µs | -30.7% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | -80.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 24.47 ms | 41.43 ms | -47.5% |
| session-cycle.large/plain/cold | 3.8 µs | 4.3 µs | -17.4% |
| session-cycle.large/plain/settle | 1.4 µs | 9.4 µs | -40.5% |
| session-cycle.large/plain/steady | 50.39 ms | 74.00 ms | -25.2% |
| session-cycle.large/plain/teardown | 1.6 µs | 1.7 µs | -25.3% |
| session-cycle.medium/compose/burst | 9.84 ms | 20.66 ms | -9.0% |
| session-cycle.medium/compose/cold | 2.7 µs | 6.7 µs | -18.6% |
| session-cycle.medium/compose/counts | 36.90 ms | 36.90 ms | -1.4% |
| session-cycle.medium/compose/settle | 1.2 µs | 1.3 µs | +6.4% |
| session-cycle.medium/compose/steady | 20.08 ms | 29.43 ms | -13.5% |
| session-cycle.medium/compose/teardown | 1.2 µs | 1.6 µs | -8.4% |
| session-cycle.medium/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.medium/memory/teardown | 8 KiB | 8 KiB | — |
| session-cycle.medium/plain/burst | 11.63 ms | 13.94 ms | -2.4% |
| session-cycle.medium/plain/cold | 2.7 µs | 3.7 µs | -16.1% |
| session-cycle.medium/plain/settle | 1.1 µs | 1.2 µs | -6.3% |
| session-cycle.medium/plain/steady | 14.95 ms | 20.93 ms | -13.9% |
| session-cycle.medium/plain/teardown | 1.2 µs | 1.3 µs | +1.0% |
| spatial-scene.extreme/compose/burst | 106.89 ms | 119.74 ms | -24.1% |
| spatial-scene.extreme/compose/cold | 10.60 ms | 18.42 ms | -12.2% |
| spatial-scene.extreme/compose/counts | 179.16 ms | 179.16 ms | -37.4% |
| spatial-scene.extreme/compose/settle | 1.8 µs | 1.9 µs | +17.9% |
| spatial-scene.extreme/compose/steady | 38.61 ms | 46.45 ms | -32.9% |
| spatial-scene.extreme/compose/teardown | 4.12 ms | 5.67 ms | -18.5% |
| spatial-scene.extreme/memory/mounted | 6795 KiB | 6795 KiB | -10.4% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.extreme/plain/burst | 45.68 ms | 48.78 ms | -8.9% |
| spatial-scene.extreme/plain/cold | 2.15 ms | 5.42 ms | -58.3% |
| spatial-scene.extreme/plain/settle | 1.9 µs | 2.8 µs | +5.5% |
| spatial-scene.extreme/plain/steady | 56.46 ms | 61.03 ms | -30.1% |
| spatial-scene.extreme/plain/teardown | 1.99 ms | 2.35 ms | +37.4% |
| spatial-scene.large/compose/burst | 31.51 ms | 38.72 ms | -20.5% |
| spatial-scene.large/compose/cold | 4.37 ms | 4.94 ms | +24.3% |
| spatial-scene.large/compose/counts | 66.50 ms | 66.50 ms | -11.0% |
| spatial-scene.large/compose/settle | 1.4 µs | 1.9 µs | +11.3% |
| spatial-scene.large/compose/steady | 17.44 ms | 18.68 ms | -10.5% |
| spatial-scene.large/compose/teardown | 830.0 µs | 1.13 ms | -22.2% |
| spatial-scene.large/memory/mounted | 1856 KiB | 1856 KiB | -0.4% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.large/plain/burst | 14.24 ms | 16.38 ms | +6.1% |
| spatial-scene.large/plain/cold | 975.9 µs | 3.00 ms | -10.7% |
| spatial-scene.large/plain/settle | 1.3 µs | 1.8 µs | -6.5% |
| spatial-scene.large/plain/steady | 21.19 ms | 23.91 ms | -13.3% |
| spatial-scene.large/plain/teardown | 301.6 µs | 687.9 µs | -6.0% |
| spatial-scene.medium/compose/burst | 8.69 ms | 12.35 ms | +7.6% |
| spatial-scene.medium/compose/cold | 899.4 µs | 1.44 ms | +11.8% |
| spatial-scene.medium/compose/counts | 21.53 ms | 21.53 ms | -9.6% |
| spatial-scene.medium/compose/settle | 1.0 µs | 2.4 µs | +25.2% |
| spatial-scene.medium/compose/steady | 5.54 ms | 8.37 ms | -13.7% |
| spatial-scene.medium/compose/teardown | 222.5 µs | 297.1 µs | +4.8% |
| spatial-scene.medium/memory/mounted | 733 KiB | 733 KiB | -1.1% |
| spatial-scene.medium/memory/teardown | 1 KiB | 1 KiB | — |
| spatial-scene.medium/plain/burst | 3.67 ms | 4.76 ms | +15.6% |
| spatial-scene.medium/plain/cold | 314.9 µs | 692.6 µs | +15.9% |
| spatial-scene.medium/plain/settle | 0.7 µs | 1.1 µs | -26.9% |
| spatial-scene.medium/plain/steady | 5.71 ms | 7.25 ms | -12.6% |
| spatial-scene.medium/plain/teardown | 90.1 µs | 127.5 µs | +30.7% |
| status-panel/compose | 371.7 µs | 426.5 µs | -37.8% |
| status-panel/memory/mounted | 59 KiB | 59 KiB | +15.7% |
| status-panel/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| status-panel/plain | 64.6 µs | 247.8 µs | -33.7% |
| unwind/compose | 1.98 ms | 3.53 ms | -25.6% |
| unwind/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| unwind/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| unwind/plain | 1.45 ms | 2.46 ms | -52.4% |
| update-batched/compose | 1.02 ms | 1.04 ms | -21.8% |
| update-batched/memory/mounted | 2017 KiB | 2017 KiB | +0.0% |
| update-batched/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-batched/plain | 445.8 µs | 457.9 µs | -25.3% |
| update-fanout/compose | 1.86 ms | 1.94 ms | +91.0% |
| update-fanout/memory/mounted | 1989 KiB | 1989 KiB | -0.4% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 1.04 ms | 1.06 ms | +82.0% |
| update-leaf/compose | 37.2 µs | 44.8 µs | +26.7% |
| update-leaf/memory/mounted | 3019 KiB | 3019 KiB | +0.0% |
| update-leaf/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-leaf/plain | 16.2 µs | 18.8 µs | +12.7% |
| update-repeated/compose | 141.0 µs | 152.7 µs | -21.3% |
| update-repeated/memory/mounted | 16 KiB | 16 KiB | +0.0% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | — |
| update-repeated/plain | 18.7 µs | 19.1 µs | -33.3% |
| virtual-filtered-list.extreme/compose/burst | 771.09 ms | 792.84 ms | +38.8% |
| virtual-filtered-list.extreme/compose/cold | 461.32 ms | 477.60 ms | +42.2% |
| virtual-filtered-list.extreme/compose/counts | 1274.07 ms | 1274.07 ms | +45.3% |
| virtual-filtered-list.extreme/compose/settle | 1.7 µs | 2.0 µs | -17.5% |
| virtual-filtered-list.extreme/compose/steady | 14.44 ms | 17.01 ms | +50.1% |
| virtual-filtered-list.extreme/compose/teardown | 615.5 µs | 844.8 µs | +28.4% |
| virtual-filtered-list.extreme/memory/mounted | 29123 KiB | 29123 KiB | +0.1% |
| virtual-filtered-list.extreme/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| virtual-filtered-list.extreme/plain/burst | 721.87 ms | 776.47 ms | +39.4% |
| virtual-filtered-list.extreme/plain/cold | 463.05 ms | 488.13 ms | +42.7% |
| virtual-filtered-list.extreme/plain/settle | 1.9 µs | 2.2 µs | -17.1% |
| virtual-filtered-list.extreme/plain/steady | 11.41 ms | 12.17 ms | +71.5% |
| virtual-filtered-list.extreme/plain/teardown | 191.2 µs | 236.3 µs | -10.6% |
| virtual-filtered-list.large/compose/burst | 119.43 ms | 132.68 ms | +33.4% |
| virtual-filtered-list.large/compose/cold | 71.69 ms | 76.45 ms | +43.1% |
| virtual-filtered-list.large/compose/counts | 216.46 ms | 216.46 ms | +41.3% |
| virtual-filtered-list.large/compose/settle | 1.7 µs | 2.1 µs | -0.5% |
| virtual-filtered-list.large/compose/steady | 13.21 ms | 16.57 ms | +69.3% |
| virtual-filtered-list.large/compose/teardown | 333.0 µs | 400.1 µs | +18.4% |
| virtual-filtered-list.large/memory/mounted | 6524 KiB | 6524 KiB | +0.0% |
| virtual-filtered-list.large/memory/teardown | 1 KiB | 1 KiB | — |
| virtual-filtered-list.large/plain/burst | 110.66 ms | 113.04 ms | +40.7% |
| virtual-filtered-list.large/plain/cold | 69.91 ms | 73.67 ms | +45.0% |
| virtual-filtered-list.large/plain/settle | 1.7 µs | 2.9 µs | -8.2% |
| virtual-filtered-list.large/plain/steady | 6.25 ms | 10.28 ms | +18.0% |
| virtual-filtered-list.large/plain/teardown | 102.6 µs | 157.6 µs | -5.9% |
| virtual-filtered-list.medium/compose/burst | 21.32 ms | 25.47 ms | -11.4% |
| virtual-filtered-list.medium/compose/cold | 10.19 ms | 11.34 ms | -20.5% |
| virtual-filtered-list.medium/compose/counts | 49.72 ms | 49.72 ms | -14.9% |
| virtual-filtered-list.medium/compose/settle | 1.3 µs | 1.7 µs | +28.9% |
| virtual-filtered-list.medium/compose/steady | 8.75 ms | 12.70 ms | -23.5% |
| virtual-filtered-list.medium/compose/teardown | 190.6 µs | 268.8 µs | -18.7% |
| virtual-filtered-list.medium/memory/mounted | 1657 KiB | 1657 KiB | +0.5% |
| virtual-filtered-list.medium/memory/teardown | 0 KiB | 0 KiB | — |
| virtual-filtered-list.medium/plain/burst | 16.25 ms | 18.28 ms | -14.7% |
| virtual-filtered-list.medium/plain/cold | 9.36 ms | 12.16 ms | -16.2% |
| virtual-filtered-list.medium/plain/settle | 1.4 µs | 1.9 µs | +31.4% |
| virtual-filtered-list.medium/plain/steady | 5.07 ms | 7.03 ms | -14.4% |
| virtual-filtered-list.medium/plain/teardown | 57.1 µs | 90.0 µs | -16.2% |

## Trends over the last 5 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 5
    line [5309.1, 3930.7, 2825.2, 2889.8, 5398.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [3258.4, 4532.7, 4595.4, 4462.2, 6154.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [6300.8, 6879.1, 5534.5, 7403.3, 9660.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [39322.4, 39055.0, 40096.3, 42568.6, 58481.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.5, 0.9, 0.9, 0.7, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [12225.0, 13538.2, 13764.1, 13756.1, 20383.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1139.8, 1618.4, 1664.9, 1790.5, 2328.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [2531.8, 1775.5, 1773.1, 3204.3, 1765.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [3507.7, 3820.0, 4369.6, 5967.2, 3478.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [42614.6, 29082.1, 30741.2, 53890.6, 27973.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.6, 0.7, 0.8, 0.8, 0.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [15652.8, 10726.8, 10772.6, 20843.1, 10657.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [907.6, 734.1, 840.2, 1241.4, 892.9]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [855.0, 1082.2, 597.2, 599.4, 503.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [2012.2, 1484.5, 980.0, 1275.9, 1128.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [17411.7, 20674.8, 11676.3, 11807.6, 10119.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.0, 0.6, 0.5, 0.4, 0.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [5968.8, 7851.1, 4546.6, 4426.5, 3752.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [486.5, 349.8, 220.2, 217.4, 312.8]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 5
    line [2500.0, 2445.7, 2552.2, 2584.1, 4410.4]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 5
    line [625.7, 593.2, 553.0, 541.3, 741.3]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 5
    line [6577.0, 7311.7, 7794.2, 5376.9, 5041.7]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 5
    line [110736.8, 92567.8, 107819.9, 84935.0, 73265.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [741803.2, 833069.7, 646100.1, 544074.5, 609450.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [448922.9, 495198.1, 366116.4, 319854.6, 380590.7]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [1261835.8, 1380213.8, 1048610.2, 880494.6, 1098730.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.4, 2.2, 3.1, 1.3, 2.4]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [12042.9, 16924.0, 9783.0, 8745.2, 8969.9]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1297.7, 1490.0, 1240.3, 1151.5, 1389.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [107366.7, 90474.6, 91154.9, 141199.7, 94850.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [60597.7, 50873.8, 50626.4, 78694.9, 52600.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [187195.8, 155968.0, 159034.9, 245684.3, 163555.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.7, 1.2, 1.7, 1.9, 1.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [9406.9, 7679.9, 9842.1, 16109.3, 8295.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [494.4, 467.0, 483.7, 648.6, 526.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [37079.7, 42528.1, 41736.2, 43197.1, 59212.9]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [20437.5, 22692.4, 22261.8, 23207.3, 32563.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [67948.5, 86389.4, 83366.7, 86380.5, 117779.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.7, 1.2, 1.3, 1.7, 1.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [6830.0, 9426.0, 8612.6, 9083.6, 10443.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [189.7, 227.9, 241.1, 261.6, 322.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [15859.4, 11369.8, 11380.2, 10023.3, 13591.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [617.0, 395.0, 402.7, 337.7, 481.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [19888.8, 17984.6, 15943.5, 16606.2, 21599.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.8, 0.7, 1.1, 0.8, 0.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [1031.3, 809.0, 611.3, 626.9, 1000.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [534.2, 427.7, 383.1, 382.9, 503.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [5969.8, 4400.4, 4461.2, 8933.1, 5521.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [267.1, 244.0, 228.0, 361.3, 302.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [11158.1, 7452.1, 8912.4, 14389.0, 9160.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.6, 0.9, 0.9, 0.9, 0.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [832.7, 605.9, 629.7, 1003.8, 632.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [214.7, 181.6, 184.6, 323.0, 213.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [2465.9, 3169.8, 1842.2, 2099.2, 1900.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [205.7, 227.7, 167.8, 169.0, 155.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [4367.6, 5450.8, 3653.4, 4617.8, 4004.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.6, 0.6, 1.0, 0.7, 0.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [836.2, 1000.5, 638.5, 626.6, 527.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [102.9, 118.0, 89.7, 94.8, 76.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [54152.9, 38892.5, 45185.3, 47142.3, 44867.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [36900.6, 31896.7, 31671.4, 40341.1, 25078.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [231825.1, 148883.4, 168242.3, 204527.4, 174981.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.6, 1.8, 1.6, 1.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [65539.5, 39402.9, 49010.2, 49698.6, 47417.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1840.1, 1039.8, 1397.4, 1330.3, 1197.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [8829.0, 11203.0, 9607.5, 10546.9, 14139.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [7156.8, 6599.3, 7889.1, 7969.4, 10691.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [32372.8, 41535.4, 40845.1, 44895.3, 62387.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.8, 1.2, 1.1, 1.2, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [8861.5, 12010.3, 11616.5, 12986.4, 17159.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [249.7, 298.8, 297.1, 322.5, 398.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [6648.1, 8948.4, 5421.7, 4786.0, 6755.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4388.3, 7160.6, 5002.4, 3189.6, 3711.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [27526.7, 39401.4, 30670.0, 27233.4, 26786.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.1, 1.1, 1.0, 0.8, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [6512.3, 8710.6, 5612.2, 4949.7, 5137.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [186.7, 261.4, 188.8, 150.9, 191.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [32152.0, 32352.8, 30723.8, 34186.0, 43302.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [18926.3, 18025.8, 18617.9, 20286.8, 31043.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [235510.7, 220474.6, 233726.3, 263457.0, 302463.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.7, 1.9, 1.4, 2.0, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [110593.1, 123523.4, 120306.0, 135736.9, 141865.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [840.0, 950.1, 941.4, 1010.6, 1164.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [19771.0, 13105.3, 15625.6, 18647.1, 14850.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [11531.2, 11559.5, 10430.0, 11043.5, 11084.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [138481.5, 95590.1, 110374.4, 118134.7, 106454.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.8, 2.0, 1.3, 1.3, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [63489.7, 42617.3, 48311.1, 53591.3, 50617.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [598.3, 385.9, 475.5, 479.2, 436.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [7274.4, 5968.9, 5774.0, 9975.6, 6488.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4498.9, 3389.8, 3180.7, 7014.3, 3477.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [47630.5, 43461.1, 42686.5, 71245.1, 50559.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 1.1, 1.0, 1.4, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [19165.7, 17078.7, 16195.7, 24764.9, 16821.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [227.6, 185.0, 192.4, 323.1, 207.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [47282.1, 39873.7, 41379.4, 55880.8, 44932.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [30851.5, 17725.6, 23982.8, 38074.2, 28499.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [217514.2, 163017.7, 181183.2, 254528.0, 190586.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.2, 1.5, 1.9, 1.7, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [72057.9, 67266.9, 73735.7, 90642.7, 79375.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1221.8, 1013.4, 1116.9, 1484.1, 1312.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [14497.1, 15063.9, 12724.1, 10633.5, 10739.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [10648.3, 12250.2, 7900.3, 7148.0, 8213.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [82788.8, 102189.2, 68158.2, 69677.4, 64984.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.0, 1.8, 1.6, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [26448.7, 31174.5, 24215.6, 21323.6, 17910.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [413.7, 438.2, 354.6, 313.6, 266.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [4432.0, 6096.5, 5293.2, 6583.9, 8528.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [3171.3, 3527.2, 3206.4, 3590.1, 5190.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [20153.5, 29228.1, 29605.3, 32019.2, 38802.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.8, 1.0, 1.0, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [7376.7, 8990.8, 9108.4, 9358.4, 12963.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [130.3, 162.1, 174.1, 173.5, 222.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [15580.6, 20270.6, 15467.3, 19165.8, 8471.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [92065.5, 96593.1, 115131.3, 105560.3, 74542.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [314246.7, 304359.4, 353318.6, 319106.2, 194686.2]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.0, 2.3, 1.7, 2.1, 1.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [85114.5, 86145.4, 83442.4, 94815.6, 49461.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [57234.6, 57364.2, 50976.0, 62707.2, 35919.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [7439.6, 7781.5, 7894.2, 9254.7, 8970.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [33029.2, 29556.5, 30212.6, 42716.2, 31301.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [135531.8, 117804.6, 122729.5, 163778.0, 123227.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.5, 1.2, 1.3, 1.5, 1.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [37117.6, 34009.4, 34700.5, 55052.8, 41657.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [13188.6, 11168.8, 11285.8, 16826.3, 15888.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [5859.2, 7296.3, 6313.2, 4939.8, 4089.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [17188.8, 17946.9, 13707.8, 14936.3, 11112.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [79142.3, 97523.6, 66630.0, 57667.6, 58025.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.6, 1.3, 1.8, 0.8, 1.4]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [29631.9, 38628.0, 27959.1, 23687.4, 20137.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [7159.0, 7520.6, 6676.9, 5181.7, 5629.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [50373.1, 56168.2, 57526.7, 66727.8, 69085.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [20514.4, 18001.8, 19193.5, 23563.8, 25579.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [150804.7, 166373.4, 166312.3, 187719.1, 228405.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.7, 1.7, 2.1, 2.3, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [27089.9, 42399.3, 38830.1, 46886.1, 50463.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [9680.6, 10738.5, 10642.6, 12567.8, 11561.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [17769.5, 20721.5, 20183.6, 22353.4, 27897.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [6322.1, 7554.1, 7115.6, 8742.3, 9900.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [46158.2, 72940.6, 74148.4, 57040.0, 79910.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.1, 1.4, 1.5, 1.3, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [8837.0, 11942.8, 12587.5, 12290.6, 15139.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2067.3, 2443.3, 2359.5, 2481.6, 2791.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [14073.0, 11126.3, 13590.7, 13781.9, 11842.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [6365.9, 4274.1, 5561.2, 6735.2, 4634.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [43165.9, 27743.2, 37889.8, 36914.5, 35217.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.1, 1.0, 0.8, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [8343.0, 6289.1, 7630.6, 8039.6, 7880.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1354.1, 1018.9, 1101.2, 1135.0, 1067.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [172645.3, 110678.3, 133676.5, 133898.9, 133005.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [29472.4, 31457.8, 32170.1, 29102.3, 24601.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [436124.2, 329656.0, 369693.5, 372379.9, 360205.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.6, 2.1, 1.8, 1.8, 1.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [153499.9, 94572.1, 122687.3, 122361.2, 121512.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [15300.6, 11756.0, 13180.0, 12944.1, 13842.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [27012.3, 37780.6, 34417.8, 38416.6, 44700.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [6346.2, 7629.0, 7444.6, 7763.2, 10019.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [76461.3, 95000.5, 96401.6, 101752.9, 136800.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.4, 1.5, 1.5, 1.8, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [24619.0, 33180.5, 35598.7, 35746.8, 46683.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2513.6, 2848.3, 2749.4, 2850.3, 2967.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [19371.1, 21235.8, 19321.5, 20690.8, 11139.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4788.9, 4801.1, 5434.9, 4501.5, 3229.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [60064.8, 68514.5, 75731.2, 62459.5, 33088.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.8, 1.6, 1.2, 2.1, 0.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [16543.8, 19316.0, 21200.4, 17984.8, 10385.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1354.8, 1114.5, 1199.5, 1235.1, 663.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [24998.5, 21857.9, 22023.1, 34306.4, 26622.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [21655.9, 15455.1, 17076.8, 26338.4, 17532.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [91880.3, 75132.1, 77791.4, 113796.1, 83319.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.8, 1.5, 1.5, 1.8, 1.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [2635.3, 2111.4, 2184.9, 3429.3, 2606.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [11502.9, 9802.1, 10003.8, 14180.1, 11279.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [11400.3, 9328.7, 10035.4, 14058.0, 10630.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [8946.3, 7253.0, 7720.8, 13055.3, 7233.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [36052.9, 29772.9, 29928.4, 45693.8, 31462.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.9, 1.1, 1.3, 1.2, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [1350.8, 1077.0, 1158.7, 1589.3, 1250.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [3694.4, 3254.3, 3584.7, 4808.5, 3623.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [4961.9, 4190.0, 3395.0, 3904.5, 5168.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4691.8, 3205.8, 2808.0, 2838.9, 5171.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [15850.9, 14071.7, 12183.2, 14437.0, 21245.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.7, 0.7, 1.0, 0.8, 0.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [766.9, 579.7, 486.5, 517.4, 753.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1294.3, 1111.9, 1027.4, 1111.8, 1294.4]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [30156.0, 29602.0, 34049.5, 32478.5, 16138.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [26498.2, 25075.2, 29166.9, 23356.7, 16051.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [113983.9, 107944.6, 141142.8, 97621.7, 69509.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.0, 1.8, 1.6, 2.1, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [19961.2, 17398.3, 25421.0, 15878.0, 10624.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [12564.4, 13720.0, 13550.5, 13094.5, 7941.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [12993.8, 10954.3, 10755.2, 17126.1, 11310.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [11531.8, 8227.8, 8802.4, 14288.9, 9279.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [55953.0, 42679.6, 42929.6, 79484.1, 47563.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 1.2, 1.3, 1.8, 1.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [8515.9, 6320.8, 6266.6, 13250.7, 6500.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [4406.1, 3670.3, 3698.0, 5718.8, 4040.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [5559.5, 4755.3, 5611.7, 4907.9, 3010.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4587.1, 4209.3, 5133.0, 3831.0, 2404.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [23151.0, 21534.7, 25536.3, 17586.5, 11426.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.3, 1.1, 0.7, 0.9, 0.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [3863.7, 3730.1, 4877.6, 3268.7, 2299.6]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1452.2, 1423.7, 1499.5, 1334.9, 850.0]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 5
    line [7603.8, 8214.2, 8541.0, 9421.9, 10267.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [4239.5, 5652.2, 5401.4, 5568.3, 7243.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [12201.6, 12637.6, 12208.4, 13622.7, 20001.4]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [22665.0, 23928.6, 24130.6, 26528.1, 34816.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.8, 1.2, 1.2, 1.1, 1.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [134.9, 156.6, 147.4, 150.4, 219.9]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1523.0, 1981.0, 1839.2, 1954.4, 2499.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [4013.2, 3010.9, 3625.5, 3683.1, 2682.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [9183.5, 6611.0, 7545.9, 7161.2, 6873.3]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [17436.2, 14392.6, 16070.8, 19555.0, 18091.8]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.1, 0.8, 0.7, 0.6, 1.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [256.6, 182.3, 191.4, 193.5, 174.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1398.8, 959.0, 1053.2, 1079.4, 1094.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [1351.8, 1028.8, 718.3, 745.1, 1315.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [2494.4, 1653.1, 1265.2, 1253.0, 2296.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [4643.4, 4488.3, 3579.6, 3657.6, 5822.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [0.6, 0.5, 0.6, 0.5, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [186.2, 158.3, 120.6, 121.0, 187.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [402.3, 341.1, 268.6, 274.4, 397.9]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 5
    line [793.1, 714.6, 725.1, 1140.9, 748.7]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 5
    line [2001.0, 2575.8, 1591.6, 1440.0, 1358.2]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 5
    line [2226.6, 2332.0, 2272.6, 2440.0, 3506.1]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 5
    line [2624.0, 1826.4, 2409.4, 2651.5, 1919.8]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 5
    line [45807.2, 32439.3, 33564.2, 55337.4, 39298.4]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 5
    line [2283.3, 2903.9, 1539.8, 1503.0, 1369.2]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 5
    line [2207.1, 1527.5, 1515.4, 2968.5, 1531.8]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 5
    line [2890.9, 2192.6, 1559.1, 1616.3, 2894.0]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 5
    line [17493.8, 14826.1, 15277.9, 22953.1, 15349.2]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 5
    line [10202.5, 6970.8, 8762.4, 9335.8, 7353.2]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 5
    line [251.6, 208.9, 250.4, 248.1, 203.2]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 5
    line [11157.0, 6752.9, 6498.6, 5861.3, 11114.8]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 5
    line [1309.1, 1036.5, 1241.6, 1302.5, 1084.6]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 5
    line [1184.8, 1151.2, 1364.1, 941.9, 688.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [23462.1, 27107.7, 27832.2, 26197.0, 13505.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [8646.0, 11268.1, 11998.9, 8193.3, 5755.6]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [173314.8, 189758.3, 217468.5, 161706.7, 109322.6]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.4, 2.4, 1.6, 2.4, 0.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [70400.8, 72616.1, 88573.3, 64140.9, 46636.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1019.3, 1061.0, 1076.3, 1101.3, 628.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [27885.9, 24935.9, 27500.9, 29629.5, 22195.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [5491.5, 4515.3, 5313.5, 5883.8, 6219.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [203204.0, 165009.0, 196486.3, 196944.2, 174158.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.8, 1.3, 1.1, 1.4, 1.7]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [94418.2, 69019.5, 90228.2, 90289.1, 74934.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [1245.3, 1021.0, 1158.7, 1284.0, 993.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [17594.9, 19195.3, 21149.9, 15727.8, 9574.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [3358.0, 3454.0, 3719.1, 4971.1, 1715.6]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [121139.4, 123927.9, 148763.9, 111114.4, 68227.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.2, 1.9, 1.2, 1.5, 0.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [51610.0, 54093.7, 67222.8, 45391.0, 33310.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [817.1, 816.7, 889.4, 892.7, 396.1]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 5
    line [7420.4, 6352.0, 8443.6, 5227.1, 3605.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [120648.0, 106676.5, 93746.0, 152704.6, 107319.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4.5, 4.7, 3.9, 4.8, 4.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [471065.8, 325182.0, 335080.1, 317619.4, 238640.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.4, 2.2, 2.1, 2.4, 1.7]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [173883.9, 198837.5, 197169.9, 176141.0, 120369.7]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2.4, 2.3, 2.2, 2.3, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [47742.0, 44568.5, 56047.4, 51371.6, 31062.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [4.4, 4.2, 3.4, 5.0, 4.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [133047.6, 117560.2, 118695.0, 114562.9, 89430.4]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.9, 1.5, 2.4, 1.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [60508.7, 59375.2, 59684.9, 65271.0, 43670.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2.3, 2.1, 1.8, 2.7, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [13079.7, 12967.9, 15622.1, 10816.3, 9844.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [3.9, 3.3, 3.0, 3.3, 2.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [41601.7, 34221.7, 41619.1, 37420.8, 36896.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.9, 1.4, 1.1, 1.1, 1.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [25697.9, 14219.8, 18890.0, 23217.4, 20083.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2.1, 1.4, 1.1, 1.3, 1.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [102628.5, 85180.6, 81629.4, 140739.4, 106886.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [9488.7, 6726.8, 10757.8, 12077.7, 10604.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [200550.8, 180814.3, 164834.8, 286106.9, 179156.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.5, 1.3, 1.5, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [44072.2, 36388.5, 40088.4, 57554.4, 38612.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [2878.1, 2756.5, 2964.0, 5051.2, 4118.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [39252.1, 26988.1, 35414.2, 39659.3, 31510.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [3473.1, 2596.8, 3258.6, 3516.4, 4370.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [80467.3, 57165.5, 73986.9, 74720.3, 66495.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.6, 1.1, 0.9, 1.3, 1.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [20767.6, 13962.4, 19474.5, 19492.3, 17441.8]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [928.2, 680.1, 891.5, 1067.4, 830.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [10647.5, 13235.2, 8908.7, 8081.1, 8692.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [1130.3, 1348.3, 898.2, 804.7, 899.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [27366.3, 36150.4, 25133.2, 23823.8, 21533.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.5, 1.1, 1.2, 0.8, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [7448.8, 10234.8, 6487.2, 6417.6, 5541.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [291.6, 322.2, 231.8, 212.3, 222.5]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 5
    line [415.1, 350.4, 352.5, 597.7, 371.7]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 5
    line [3620.9, 4338.4, 4640.8, 2656.9, 1976.9]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 5
    line [1686.4, 1638.8, 2317.7, 1299.2, 1015.4]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 5
    line [1803.6, 1229.0, 934.3, 972.0, 1856.8]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 5
    line [22.6, 30.2, 30.7, 29.4, 37.2]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 5
    line [221.9, 228.0, 259.8, 179.1, 141.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 5
    line [724842.7, 632002.3, 584169.5, 555454.3, 771090.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 5
    line [446844.8, 381898.4, 341546.6, 324406.5, 461319.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 5
    line [1192075.0, 1035528.5, 933528.3, 876601.4, 1274072.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.0, 2.4, 3.4, 2.1, 1.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 5
    line [12791.7, 9114.9, 8878.9, 9617.6, 14439.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [645.1, 534.3, 573.6, 479.2, 615.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 5
    line [74141.3, 87476.1, 84161.5, 89554.3, 119433.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 5
    line [45256.4, 50046.8, 49322.3, 50108.7, 71688.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 5
    line [131246.7, 150494.7, 148912.6, 153193.6, 216462.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 5
    line [1.1, 1.7, 1.6, 1.7, 1.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 5
    line [6298.8, 8037.8, 8243.5, 7799.5, 13207.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [212.0, 247.3, 265.7, 281.3, 333.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 5
    line [28196.6, 22145.1, 24177.6, 24074.5, 21318.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 5
    line [13119.1, 10001.6, 12045.1, 12819.1, 10194.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 5
    line [62105.4, 44490.1, 53915.7, 58410.4, 49720.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 5
    line [2.0, 1.1, 0.7, 1.0, 1.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 5
    line [12840.1, 8042.8, 11595.4, 11447.1, 8752.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 5
    line [286.6, 190.4, 223.4, 234.4, 190.6]
```
