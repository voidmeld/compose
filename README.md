# Compose performance

Latest: `514fe5f76ba9e3133707976071f31a6dd8be5c8d` on 2026-12-23T032004Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 5.34 ms | 5.66 ms | -1.1% |
| animate-many/memory/mounted | 2074 KiB | 2074 KiB | +0.0% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 1.63 ms | 1.72 ms | -1.0% |
| animated-navigation.extreme/compose/burst | 4.58 ms | 4.80 ms | -25.5% |
| animated-navigation.extreme/compose/cold | 8.30 ms | 11.65 ms | -14.1% |
| animated-navigation.extreme/compose/counts | 42.10 ms | 42.10 ms | -28.0% |
| animated-navigation.extreme/compose/settle | 0.8 µs | 1.0 µs | -8.3% |
| animated-navigation.extreme/compose/steady | 14.07 ms | 14.31 ms | -31.0% |
| animated-navigation.extreme/compose/teardown | 1.81 ms | 2.11 ms | -22.4% |
| animated-navigation.extreme/memory/mounted | 6501 KiB | 6501 KiB | -0.1% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.extreme/plain/burst | 770.8 µs | 826.1 µs | -26.3% |
| animated-navigation.extreme/plain/cold | 3.47 ms | 6.84 ms | -15.5% |
| animated-navigation.extreme/plain/settle | 0.6 µs | 0.7 µs | -8.8% |
| animated-navigation.extreme/plain/steady | 10.21 ms | 10.45 ms | -24.1% |
| animated-navigation.extreme/plain/teardown | 3.04 ms | 3.51 ms | -5.2% |
| animated-navigation.large/compose/burst | 1.76 ms | 1.81 ms | -0.2% |
| animated-navigation.large/compose/cold | 3.61 ms | 5.05 ms | +3.8% |
| animated-navigation.large/compose/counts | 29.28 ms | 29.28 ms | +4.7% |
| animated-navigation.large/compose/settle | 0.5 µs | 0.6 µs | +9.2% |
| animated-navigation.large/compose/steady | 10.77 ms | 10.92 ms | +1.0% |
| animated-navigation.large/compose/teardown | 759.3 µs | 964.9 µs | -15.0% |
| animated-navigation.large/memory/mounted | 3253 KiB | 3253 KiB | +0.0% |
| animated-navigation.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| animated-navigation.large/plain/burst | 380.0 µs | 396.4 µs | -3.0% |
| animated-navigation.large/plain/cold | 996.2 µs | 2.26 ms | -37.6% |
| animated-navigation.large/plain/settle | 0.4 µs | 0.5 µs | +7.8% |
| animated-navigation.large/plain/steady | 5.14 ms | 5.23 ms | -1.2% |
| animated-navigation.large/plain/teardown | 815.2 µs | 877.7 µs | -7.7% |
| animated-navigation.medium/compose/burst | 1.13 ms | 1.30 ms | +123.7% |
| animated-navigation.medium/compose/cold | 1.75 ms | 2.70 ms | +54.7% |
| animated-navigation.medium/compose/counts | 20.37 ms | 20.37 ms | +101.3% |
| animated-navigation.medium/compose/settle | 0.7 µs | 1.0 µs | +122.5% |
| animated-navigation.medium/compose/steady | 7.94 ms | 8.26 ms | +111.7% |
| animated-navigation.medium/compose/teardown | 420.7 µs | 742.1 µs | +34.5% |
| animated-navigation.medium/memory/mounted | 1068 KiB | 1068 KiB | +0.1% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.medium/plain/burst | 231.7 µs | 300.2 µs | +89.0% |
| animated-navigation.medium/plain/cold | 702.4 µs | 1.70 ms | +33.5% |
| animated-navigation.medium/plain/settle | 0.4 µs | 0.4 µs | +67.9% |
| animated-navigation.medium/plain/steady | 2.57 ms | 2.66 ms | +72.0% |
| animated-navigation.medium/plain/teardown | 214.0 µs | 370.2 µs | +58.2% |
| branch-swap/compose | 2.44 ms | 4.62 ms | -44.6% |
| branch-swap/memory/mounted | 23 KiB | 23 KiB | +0.0% |
| branch-swap/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| branch-swap/plain | 2.47 ms | 2.97 ms | -27.5% |
| cold-mount-100/compose | 552.9 µs | 663.9 µs | -25.4% |
| cold-mount-100/memory/mounted | 2447 KiB | 2447 KiB | +0.3% |
| cold-mount-100/memory/teardown | 1 KiB | 1 KiB | — |
| cold-mount-100/plain | 436.4 µs | 805.1 µs | -15.7% |
| cold-mount-1000/compose | 7.66 ms | 10.19 ms | +51.9% |
| cold-mount-1000/memory/mounted | 24043 KiB | 24043 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 1 KiB | 1 KiB | — |
| cold-mount-1000/plain | 6.22 ms | 8.88 ms | +126.1% |
| cold-mount-10000/compose | 57.39 ms | 58.00 ms | -21.7% |
| cold-mount-10000/memory/mounted | 245529 KiB | 245529 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| cold-mount-10000/plain | 44.14 ms | 48.12 ms | -44.7% |
| data-grid.extreme/compose/burst | 913.18 ms | 934.28 ms | +49.8% |
| data-grid.extreme/compose/cold | 540.14 ms | 566.05 ms | +41.9% |
| data-grid.extreme/compose/counts | 1432.80 ms | 1432.80 ms | +30.4% |
| data-grid.extreme/compose/settle | 2.0 µs | 2.3 µs | -16.2% |
| data-grid.extreme/compose/steady | 16.74 ms | 23.14 ms | +86.6% |
| data-grid.extreme/compose/teardown | 1.69 ms | 2.76 ms | +21.7% |
| data-grid.extreme/memory/mounted | 30375 KiB | 30375 KiB | +0.0% |
| data-grid.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| data-grid.extreme/plain/burst | 810.53 ms | 870.96 ms | +50.5% |
| data-grid.extreme/plain/cold | 514.14 ms | 531.25 ms | +46.1% |
| data-grid.extreme/plain/settle | 2.0 µs | 2.6 µs | -15.8% |
| data-grid.extreme/plain/steady | 20.86 ms | 26.09 ms | +89.9% |
| data-grid.extreme/plain/teardown | 515.4 µs | 675.9 µs | -28.5% |
| data-grid.large/compose/burst | 91.96 ms | 99.19 ms | -3.0% |
| data-grid.large/compose/cold | 50.92 ms | 56.26 ms | -3.2% |
| data-grid.large/compose/counts | 155.94 ms | 155.94 ms | -4.7% |
| data-grid.large/compose/settle | 1.3 µs | 2.0 µs | -30.0% |
| data-grid.large/compose/steady | 7.95 ms | 13.34 ms | -4.2% |
| data-grid.large/compose/teardown | 489.5 µs | 886.5 µs | -7.0% |
| data-grid.large/memory/mounted | 7046 KiB | 7046 KiB | +0.0% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.large/plain/burst | 77.66 ms | 79.99 ms | -1.9% |
| data-grid.large/plain/cold | 46.66 ms | 48.40 ms | -4.2% |
| data-grid.large/plain/settle | 1.1 µs | 1.4 µs | -46.0% |
| data-grid.large/plain/steady | 7.30 ms | 9.09 ms | -13.5% |
| data-grid.large/plain/teardown | 141.0 µs | 265.9 µs | -37.8% |
| data-grid.medium/compose/burst | 44.73 ms | 48.53 ms | -24.5% |
| data-grid.medium/compose/cold | 23.06 ms | 25.06 ms | -29.2% |
| data-grid.medium/compose/counts | 87.55 ms | 87.55 ms | -25.7% |
| data-grid.medium/compose/settle | 1.7 µs | 2.1 µs | +10.7% |
| data-grid.medium/compose/steady | 8.75 ms | 10.26 ms | -16.2% |
| data-grid.medium/compose/teardown | 251.5 µs | 522.7 µs | -21.9% |
| data-grid.medium/memory/mounted | 3668 KiB | 3668 KiB | +0.0% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.medium/plain/burst | 35.37 ms | 37.88 ms | -28.8% |
| data-grid.medium/plain/cold | 21.24 ms | 26.29 ms | -30.3% |
| data-grid.medium/plain/settle | 1.5 µs | 1.9 µs | +8.5% |
| data-grid.medium/plain/steady | 5.02 ms | 8.28 ms | -18.9% |
| data-grid.medium/plain/teardown | 88.4 µs | 131.3 µs | -2.6% |
| dense-dashboard.extreme/compose/burst | 15.86 ms | 20.92 ms | +16.7% |
| dense-dashboard.extreme/compose/cold | 529.5 µs | 785.4 µs | +10.0% |
| dense-dashboard.extreme/compose/counts | 22.25 ms | 22.25 ms | +3.0% |
| dense-dashboard.extreme/compose/settle | 0.7 µs | 0.9 µs | +18.0% |
| dense-dashboard.extreme/compose/steady | 1.04 ms | 1.07 ms | +3.7% |
| dense-dashboard.extreme/compose/teardown | 532.2 µs | 599.0 µs | +5.7% |
| dense-dashboard.extreme/memory/mounted | 1315 KiB | 1315 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| dense-dashboard.extreme/plain/burst | 6.74 ms | 9.98 ms | +22.4% |
| dense-dashboard.extreme/plain/cold | 216.4 µs | 544.7 µs | +10.9% |
| dense-dashboard.extreme/plain/settle | 0.6 µs | 0.7 µs | +14.3% |
| dense-dashboard.extreme/plain/steady | 137.1 µs | 148.9 µs | -1.0% |
| dense-dashboard.extreme/plain/teardown | 232.8 µs | 284.8 µs | +12.6% |
| dense-dashboard.large/compose/burst | 5.11 ms | 7.81 ms | -7.5% |
| dense-dashboard.large/compose/cold | 226.9 µs | 537.7 µs | -24.9% |
| dense-dashboard.large/compose/counts | 8.32 ms | 8.32 ms | -9.2% |
| dense-dashboard.large/compose/settle | 0.8 µs | 1.0 µs | -0.5% |
| dense-dashboard.large/compose/steady | 619.4 µs | 659.4 µs | -2.0% |
| dense-dashboard.large/compose/teardown | 196.3 µs | 274.0 µs | -8.1% |
| dense-dashboard.large/memory/mounted | 692 KiB | 692 KiB | +0.0% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.large/plain/burst | 1.85 ms | 2.98 ms | +8.0% |
| dense-dashboard.large/plain/cold | 81.0 µs | 202.8 µs | -22.2% |
| dense-dashboard.large/plain/settle | 0.8 µs | 1.0 µs | -9.8% |
| dense-dashboard.large/plain/steady | 93.7 µs | 110.9 µs | +0.5% |
| dense-dashboard.large/plain/teardown | 84.0 µs | 131.4 µs | +1.4% |
| dense-dashboard.medium/compose/burst | 2.87 ms | 4.62 ms | +50.8% |
| dense-dashboard.medium/compose/cold | 230.9 µs | 350.8 µs | +48.4% |
| dense-dashboard.medium/compose/counts | 7.07 ms | 7.07 ms | +76.6% |
| dense-dashboard.medium/compose/settle | 0.6 µs | 0.6 µs | +27.2% |
| dense-dashboard.medium/compose/steady | 1.02 ms | 1.05 ms | +93.6% |
| dense-dashboard.medium/compose/teardown | 120.6 µs | 168.7 µs | +56.8% |
| dense-dashboard.medium/memory/mounted | 345 KiB | 345 KiB | +2.4% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 1.21 ms | 2.59 ms | +45.9% |
| dense-dashboard.medium/plain/cold | 132.9 µs | 324.3 µs | +105.3% |
| dense-dashboard.medium/plain/settle | 0.7 µs | 1.2 µs | +91.7% |
| dense-dashboard.medium/plain/steady | 136.8 µs | 238.3 µs | +79.1% |
| dense-dashboard.medium/plain/teardown | 57.8 µs | 118.2 µs | +79.5% |
| entities-identity-churn-10.extreme/compose/burst | 31.40 ms | 40.40 ms | -30.0% |
| entities-identity-churn-10.extreme/compose/cold | 18.44 ms | 26.42 ms | -26.5% |
| entities-identity-churn-10.extreme/compose/counts | 122.42 ms | 122.42 ms | -30.0% |
| entities-identity-churn-10.extreme/compose/settle | 1.0 µs | 1.3 µs | -44.7% |
| entities-identity-churn-10.extreme/compose/steady | 36.27 ms | 39.14 ms | -23.5% |
| entities-identity-churn-10.extreme/compose/teardown | 925.1 µs | 1.60 ms | -22.8% |
| entities-identity-churn-10.extreme/memory/mounted | 4485 KiB | 4485 KiB | -0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.extreme/plain/burst | 11.02 ms | 18.69 ms | -29.9% |
| entities-identity-churn-10.extreme/plain/cold | 5.52 ms | 11.43 ms | -48.1% |
| entities-identity-churn-10.extreme/plain/settle | 1.0 µs | 1.1 µs | -39.8% |
| entities-identity-churn-10.extreme/plain/steady | 25.14 ms | 27.43 ms | -23.0% |
| entities-identity-churn-10.extreme/plain/teardown | 300.4 µs | 475.9 µs | -19.6% |
| entities-identity-churn-10.large/compose/burst | 10.77 ms | 15.30 ms | -23.8% |
| entities-identity-churn-10.large/compose/cold | 8.87 ms | 15.68 ms | -17.0% |
| entities-identity-churn-10.large/compose/counts | 46.99 ms | 46.99 ms | -24.7% |
| entities-identity-churn-10.large/compose/settle | 1.2 µs | 1.5 µs | +1.9% |
| entities-identity-churn-10.large/compose/steady | 13.33 ms | 16.05 ms | -22.3% |
| entities-identity-churn-10.large/compose/teardown | 312.6 µs | 620.1 µs | -21.4% |
| entities-identity-churn-10.large/memory/mounted | 1809 KiB | 1809 KiB | +0.0% |
| entities-identity-churn-10.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.large/plain/burst | 3.45 ms | 5.46 ms | -30.5% |
| entities-identity-churn-10.large/plain/cold | 2.11 ms | 5.28 ms | -38.4% |
| entities-identity-churn-10.large/plain/settle | 0.9 µs | 1.1 µs | -16.1% |
| entities-identity-churn-10.large/plain/steady | 7.27 ms | 10.70 ms | -36.9% |
| entities-identity-churn-10.large/plain/teardown | 86.7 µs | 143.9 µs | -18.8% |
| entities-identity-churn-10.medium/compose/burst | 8.50 ms | 14.54 ms | +25.8% |
| entities-identity-churn-10.medium/compose/cold | 5.69 ms | 11.43 ms | +53.2% |
| entities-identity-churn-10.medium/compose/counts | 45.58 ms | 45.58 ms | +70.1% |
| entities-identity-churn-10.medium/compose/settle | 1.5 µs | 2.3 µs | -7.5% |
| entities-identity-churn-10.medium/compose/steady | 9.54 ms | 11.18 ms | +85.6% |
| entities-identity-churn-10.medium/compose/teardown | 293.9 µs | 491.1 µs | +53.6% |
| entities-identity-churn-10.medium/memory/mounted | 966 KiB | 966 KiB | +0.0% |
| entities-identity-churn-10.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 2.25 ms | 3.74 ms | +22.4% |
| entities-identity-churn-10.medium/plain/cold | 1.36 ms | 7.21 ms | -22.8% |
| entities-identity-churn-10.medium/plain/settle | 0.8 µs | 1.5 µs | -8.8% |
| entities-identity-churn-10.medium/plain/steady | 5.42 ms | 7.18 ms | +73.9% |
| entities-identity-churn-10.medium/plain/teardown | 62.5 µs | 94.4 µs | +8.7% |
| entities-identity-churn-50.extreme/compose/burst | 34.72 ms | 43.71 ms | -19.8% |
| entities-identity-churn-50.extreme/compose/cold | 23.76 ms | 43.61 ms | -23.5% |
| entities-identity-churn-50.extreme/compose/counts | 260.50 ms | 260.50 ms | -13.9% |
| entities-identity-churn-50.extreme/compose/settle | 1.9 µs | 2.1 µs | +20.7% |
| entities-identity-churn-50.extreme/compose/steady | 133.45 ms | 145.34 ms | -5.9% |
| entities-identity-churn-50.extreme/compose/teardown | 1.04 ms | 1.37 ms | -10.9% |
| entities-identity-churn-50.extreme/memory/mounted | 4505 KiB | 4505 KiB | +0.2% |
| entities-identity-churn-50.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 13.99 ms | 26.05 ms | -18.1% |
| entities-identity-churn-50.extreme/plain/cold | 5.17 ms | 10.28 ms | -26.0% |
| entities-identity-churn-50.extreme/plain/settle | 2.0 µs | 2.4 µs | +14.8% |
| entities-identity-churn-50.extreme/plain/steady | 57.94 ms | 73.79 ms | -12.7% |
| entities-identity-churn-50.extreme/plain/teardown | 362.3 µs | 541.2 µs | -14.2% |
| entities-identity-churn-50.large/compose/burst | 10.09 ms | 12.82 ms | -32.0% |
| entities-identity-churn-50.large/compose/cold | 7.48 ms | 10.59 ms | -32.5% |
| entities-identity-churn-50.large/compose/counts | 77.11 ms | 77.11 ms | -27.6% |
| entities-identity-churn-50.large/compose/settle | 0.9 µs | 1.0 µs | -45.9% |
| entities-identity-churn-50.large/compose/steady | 35.36 ms | 42.22 ms | -30.1% |
| entities-identity-churn-50.large/compose/teardown | 305.4 µs | 357.6 µs | -30.0% |
| entities-identity-churn-50.large/memory/mounted | 1923 KiB | 1923 KiB | +0.4% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.large/plain/burst | 3.51 ms | 6.26 ms | -44.2% |
| entities-identity-churn-50.large/plain/cold | 1.62 ms | 4.56 ms | -40.5% |
| entities-identity-churn-50.large/plain/settle | 1.0 µs | 1.0 µs | -15.9% |
| entities-identity-churn-50.large/plain/steady | 16.03 ms | 20.39 ms | -21.4% |
| entities-identity-churn-50.large/plain/teardown | 87.7 µs | 135.9 µs | -33.5% |
| entities-identity-churn-50.medium/compose/burst | 5.93 ms | 9.16 ms | -8.6% |
| entities-identity-churn-50.medium/compose/cold | 3.29 ms | 6.44 ms | -5.3% |
| entities-identity-churn-50.medium/compose/counts | 48.36 ms | 48.36 ms | -4.4% |
| entities-identity-churn-50.medium/compose/settle | 0.9 µs | 1.1 µs | -18.9% |
| entities-identity-churn-50.medium/compose/steady | 16.92 ms | 20.65 ms | +0.6% |
| entities-identity-churn-50.medium/compose/teardown | 192.1 µs | 248.9 µs | -7.2% |
| entities-identity-churn-50.medium/memory/mounted | 1101 KiB | 1101 KiB | +0.0% |
| entities-identity-churn-50.medium/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| entities-identity-churn-50.medium/plain/burst | 2.56 ms | 4.10 ms | +6.9% |
| entities-identity-churn-50.medium/plain/cold | 826.1 µs | 1.55 ms | -4.4% |
| entities-identity-churn-50.medium/plain/settle | 0.9 µs | 0.9 µs | -3.3% |
| entities-identity-churn-50.medium/plain/steady | 6.82 ms | 9.63 ms | -8.2% |
| entities-identity-churn-50.medium/plain/teardown | 51.7 µs | 86.7 µs | -3.8% |
| entities-identity-churn.extreme/compose/burst | 41.08 ms | 48.81 ms | -8.6% |
| entities-identity-churn.extreme/compose/cold | 25.92 ms | 38.20 ms | -9.0% |
| entities-identity-churn.extreme/compose/counts | 167.74 ms | 167.74 ms | -12.0% |
| entities-identity-churn.extreme/compose/settle | 1.3 µs | 2.5 µs | -39.7% |
| entities-identity-churn.extreme/compose/steady | 72.38 ms | 78.95 ms | -8.8% |
| entities-identity-churn.extreme/compose/teardown | 1.09 ms | 1.43 ms | -17.2% |
| entities-identity-churn.extreme/memory/mounted | 4823 KiB | 4823 KiB | -0.2% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.extreme/plain/burst | 15.68 ms | 18.86 ms | -4.5% |
| entities-identity-churn.extreme/plain/cold | 6.17 ms | 12.71 ms | -19.7% |
| entities-identity-churn.extreme/plain/settle | 1.1 µs | 1.4 µs | -34.5% |
| entities-identity-churn.extreme/plain/steady | 41.21 ms | 46.65 ms | -5.0% |
| entities-identity-churn.extreme/plain/teardown | 365.8 µs | 520.9 µs | -14.8% |
| entities-identity-churn.large/compose/burst | 17.60 ms | 25.26 ms | +63.8% |
| entities-identity-churn.large/compose/cold | 13.12 ms | 21.97 ms | +59.7% |
| entities-identity-churn.large/compose/counts | 104.55 ms | 104.55 ms | +60.9% |
| entities-identity-churn.large/compose/settle | 1.6 µs | 1.9 µs | +16.7% |
| entities-identity-churn.large/compose/steady | 34.11 ms | 44.25 ms | +90.5% |
| entities-identity-churn.large/compose/teardown | 482.9 µs | 599.9 µs | +81.0% |
| entities-identity-churn.large/memory/mounted | 1799 KiB | 1799 KiB | -0.9% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.large/plain/burst | 5.07 ms | 8.32 ms | +62.3% |
| entities-identity-churn.large/plain/cold | 3.52 ms | 8.27 ms | +77.3% |
| entities-identity-churn.large/plain/settle | 1.5 µs | 1.6 µs | +74.3% |
| entities-identity-churn.large/plain/steady | 16.36 ms | 19.62 ms | +87.8% |
| entities-identity-churn.large/plain/teardown | 130.7 µs | 299.4 µs | +80.3% |
| entities-identity-churn.medium/compose/burst | 6.55 ms | 8.54 ms | -23.2% |
| entities-identity-churn.medium/compose/cold | 3.76 ms | 6.27 ms | -27.6% |
| entities-identity-churn.medium/compose/counts | 28.66 ms | 28.66 ms | -26.1% |
| entities-identity-churn.medium/compose/settle | 0.9 µs | 1.3 µs | -4.6% |
| entities-identity-churn.medium/compose/steady | 9.43 ms | 12.13 ms | -27.3% |
| entities-identity-churn.medium/compose/teardown | 175.0 µs | 307.3 µs | -21.4% |
| entities-identity-churn.medium/memory/mounted | 1034 KiB | 1034 KiB | -0.8% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.medium/plain/burst | 1.80 ms | 2.82 ms | -24.4% |
| entities-identity-churn.medium/plain/cold | 896.3 µs | 2.68 ms | -25.7% |
| entities-identity-churn.medium/plain/settle | 1.0 µs | 1.1 µs | +20.0% |
| entities-identity-churn.medium/plain/steady | 5.25 ms | 8.17 ms | -29.2% |
| entities-identity-churn.medium/plain/teardown | 48.1 µs | 62.2 µs | -19.6% |
| entities-integrated.extreme/compose/burst | 16.20 ms | 22.24 ms | +91.2% |
| entities-integrated.extreme/compose/cold | 113.12 ms | 136.31 ms | +51.8% |
| entities-integrated.extreme/compose/counts | 354.10 ms | 354.10 ms | +81.9% |
| entities-integrated.extreme/compose/settle | 1.5 µs | 1.8 µs | +14.9% |
| entities-integrated.extreme/compose/steady | 91.81 ms | 105.52 ms | +85.6% |
| entities-integrated.extreme/compose/teardown | 51.97 ms | 55.48 ms | +44.7% |
| entities-integrated.extreme/memory/mounted | 45323 KiB | 45323 KiB | +1.0% |
| entities-integrated.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entities-integrated.extreme/plain/burst | 5.92 ms | 9.11 ms | +71.0% |
| entities-integrated.extreme/plain/cold | 32.08 ms | 52.40 ms | +32.4% |
| entities-integrated.extreme/plain/settle | 1.4 µs | 1.7 µs | +59.0% |
| entities-integrated.extreme/plain/steady | 24.95 ms | 39.90 ms | +66.6% |
| entities-integrated.extreme/plain/teardown | 23.78 ms | 30.24 ms | +39.0% |
| entities-integrated.large/compose/burst | 7.86 ms | 12.14 ms | -12.4% |
| entities-integrated.large/compose/cold | 28.16 ms | 38.89 ms | -10.0% |
| entities-integrated.large/compose/counts | 108.14 ms | 108.14 ms | -12.2% |
| entities-integrated.large/compose/settle | 1.0 µs | 1.3 µs | -42.0% |
| entities-integrated.large/compose/steady | 33.78 ms | 39.15 ms | -18.9% |
| entities-integrated.large/compose/teardown | 11.18 ms | 13.75 ms | -29.6% |
| entities-integrated.large/memory/mounted | 18707 KiB | 18707 KiB | -0.0% |
| entities-integrated.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-integrated.large/plain/burst | 1.95 ms | 3.20 ms | -25.7% |
| entities-integrated.large/plain/cold | 8.74 ms | 11.30 ms | -16.5% |
| entities-integrated.large/plain/settle | 0.9 µs | 1.0 µs | -28.2% |
| entities-integrated.large/plain/steady | 9.22 ms | 13.65 ms | -21.4% |
| entities-integrated.large/plain/teardown | 4.08 ms | 4.61 ms | -24.0% |
| entities-integrated.medium/compose/burst | 7.81 ms | 14.78 ms | +91.0% |
| entities-integrated.medium/compose/cold | 20.29 ms | 34.13 ms | +82.6% |
| entities-integrated.medium/compose/counts | 106.52 ms | 106.52 ms | +83.6% |
| entities-integrated.medium/compose/settle | 1.5 µs | 1.9 µs | +8.7% |
| entities-integrated.medium/compose/steady | 39.30 ms | 48.01 ms | +95.2% |
| entities-integrated.medium/compose/teardown | 8.44 ms | 11.46 ms | +49.9% |
| entities-integrated.medium/memory/mounted | 10119 KiB | 10119 KiB | -0.1% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.medium/plain/burst | 2.48 ms | 3.27 ms | +91.2% |
| entities-integrated.medium/plain/cold | 5.64 ms | 14.55 ms | +37.7% |
| entities-integrated.medium/plain/settle | 1.5 µs | 2.2 µs | +72.8% |
| entities-integrated.medium/plain/steady | 10.06 ms | 16.40 ms | +65.5% |
| entities-integrated.medium/plain/teardown | 2.76 ms | 3.18 ms | +65.8% |
| entities-relevance-saturated.extreme/compose/burst | 66.59 ms | 80.58 ms | -3.6% |
| entities-relevance-saturated.extreme/compose/cold | 19.67 ms | 32.58 ms | -23.1% |
| entities-relevance-saturated.extreme/compose/counts | 176.73 ms | 176.73 ms | -22.6% |
| entities-relevance-saturated.extreme/compose/settle | 2.0 µs | 2.3 µs | +19.3% |
| entities-relevance-saturated.extreme/compose/steady | 37.42 ms | 62.61 ms | -25.8% |
| entities-relevance-saturated.extreme/compose/teardown | 11.35 ms | 12.26 ms | -1.8% |
| entities-relevance-saturated.extreme/memory/mounted | 13613 KiB | 13613 KiB | +0.0% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 14.84 ms | 20.37 ms | -13.6% |
| entities-relevance-saturated.extreme/plain/cold | 6.66 ms | 16.24 ms | -22.0% |
| entities-relevance-saturated.extreme/plain/settle | 1.9 µs | 2.0 µs | +5.9% |
| entities-relevance-saturated.extreme/plain/steady | 82.22 ms | 94.19 ms | -19.0% |
| entities-relevance-saturated.extreme/plain/teardown | 1.84 ms | 2.26 ms | -31.0% |
| entities-relevance-saturated.large/compose/burst | 22.80 ms | 32.50 ms | -18.3% |
| entities-relevance-saturated.large/compose/cold | 8.16 ms | 12.33 ms | -17.6% |
| entities-relevance-saturated.large/compose/counts | 59.11 ms | 59.11 ms | -26.0% |
| entities-relevance-saturated.large/compose/settle | 1.5 µs | 1.8 µs | +5.5% |
| entities-relevance-saturated.large/compose/steady | 12.53 ms | 22.71 ms | -17.3% |
| entities-relevance-saturated.large/compose/teardown | 2.58 ms | 2.84 ms | -7.6% |
| entities-relevance-saturated.large/memory/mounted | 5419 KiB | 5419 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-relevance-saturated.large/plain/burst | 4.80 ms | 7.39 ms | -28.4% |
| entities-relevance-saturated.large/plain/cold | 2.07 ms | 4.71 ms | -50.3% |
| entities-relevance-saturated.large/plain/settle | 1.2 µs | 1.8 µs | -17.9% |
| entities-relevance-saturated.large/plain/steady | 24.22 ms | 34.07 ms | -32.4% |
| entities-relevance-saturated.large/plain/teardown | 784.0 µs | 1.07 ms | -15.5% |
| entities-relevance-saturated.medium/compose/burst | 8.80 ms | 11.41 ms | -25.7% |
| entities-relevance-saturated.medium/compose/cold | 3.12 ms | 5.16 ms | -32.7% |
| entities-relevance-saturated.medium/compose/counts | 24.07 ms | 24.07 ms | -31.7% |
| entities-relevance-saturated.medium/compose/settle | 1.0 µs | 1.2 µs | -27.7% |
| entities-relevance-saturated.medium/compose/steady | 5.46 ms | 8.54 ms | -30.7% |
| entities-relevance-saturated.medium/compose/teardown | 802.6 µs | 931.6 µs | -24.8% |
| entities-relevance-saturated.medium/memory/mounted | 2708 KiB | 2708 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-relevance-saturated.medium/plain/burst | 2.03 ms | 3.42 ms | -20.4% |
| entities-relevance-saturated.medium/plain/cold | 1.35 ms | 2.24 ms | -6.7% |
| entities-relevance-saturated.medium/plain/settle | 1.0 µs | 1.0 µs | -21.0% |
| entities-relevance-saturated.medium/plain/steady | 10.46 ms | 12.60 ms | -29.8% |
| entities-relevance-saturated.medium/plain/teardown | 267.0 µs | 368.7 µs | -42.0% |
| entities-relevance-sweep.extreme/compose/burst | 87.49 ms | 107.83 ms | -34.2% |
| entities-relevance-sweep.extreme/compose/cold | 21.98 ms | 30.61 ms | -10.6% |
| entities-relevance-sweep.extreme/compose/counts | 262.79 ms | 262.79 ms | -27.0% |
| entities-relevance-sweep.extreme/compose/settle | 1.5 µs | 1.9 µs | -20.5% |
| entities-relevance-sweep.extreme/compose/steady | 96.80 ms | 116.49 ms | -20.3% |
| entities-relevance-sweep.extreme/compose/teardown | 10.30 ms | 12.40 ms | -25.6% |
| entities-relevance-sweep.extreme/memory/mounted | 13777 KiB | 13777 KiB | -0.0% |
| entities-relevance-sweep.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.extreme/plain/burst | 20.59 ms | 31.65 ms | -36.7% |
| entities-relevance-sweep.extreme/plain/cold | 5.94 ms | 12.29 ms | -40.1% |
| entities-relevance-sweep.extreme/plain/settle | 1.3 µs | 1.4 µs | -30.6% |
| entities-relevance-sweep.extreme/plain/steady | 20.24 ms | 38.10 ms | -27.7% |
| entities-relevance-sweep.extreme/plain/teardown | 1.90 ms | 2.20 ms | -41.9% |
| entities-relevance-sweep.large/compose/burst | 39.48 ms | 43.77 ms | -11.7% |
| entities-relevance-sweep.large/compose/cold | 7.59 ms | 16.71 ms | -24.2% |
| entities-relevance-sweep.large/compose/counts | 107.37 ms | 107.37 ms | -21.5% |
| entities-relevance-sweep.large/compose/settle | 1.9 µs | 2.4 µs | +10.2% |
| entities-relevance-sweep.large/compose/steady | 34.32 ms | 47.99 ms | -26.5% |
| entities-relevance-sweep.large/compose/teardown | 3.14 ms | 3.68 ms | +5.9% |
| entities-relevance-sweep.large/memory/mounted | 5531 KiB | 5531 KiB | +0.1% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.large/plain/burst | 9.90 ms | 14.87 ms | +7.2% |
| entities-relevance-sweep.large/plain/cold | 2.28 ms | 7.65 ms | -23.7% |
| entities-relevance-sweep.large/plain/settle | 1.3 µs | 1.5 µs | -9.6% |
| entities-relevance-sweep.large/plain/steady | 7.69 ms | 16.04 ms | -24.5% |
| entities-relevance-sweep.large/plain/teardown | 854.8 µs | 1.21 ms | -4.5% |
| entities-relevance-sweep.medium/compose/burst | 21.48 ms | 27.96 ms | +92.8% |
| entities-relevance-sweep.medium/compose/cold | 5.79 ms | 9.69 ms | +79.4% |
| entities-relevance-sweep.medium/compose/counts | 81.55 ms | 81.55 ms | +146.5% |
| entities-relevance-sweep.medium/compose/settle | 1.4 µs | 2.1 µs | +115.8% |
| entities-relevance-sweep.medium/compose/steady | 20.88 ms | 31.08 ms | +101.1% |
| entities-relevance-sweep.medium/compose/teardown | 1.32 ms | 1.44 ms | +99.3% |
| entities-relevance-sweep.medium/memory/mounted | 2780 KiB | 2780 KiB | +0.3% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 4.33 ms | 9.92 ms | +53.2% |
| entities-relevance-sweep.medium/plain/cold | 1.76 ms | 3.96 ms | +18.7% |
| entities-relevance-sweep.medium/plain/settle | 0.9 µs | 1.3 µs | +118.6% |
| entities-relevance-sweep.medium/plain/steady | 5.53 ms | 8.62 ms | +85.6% |
| entities-relevance-sweep.medium/plain/teardown | 446.7 µs | 589.6 µs | +133.4% |
| entity-labels-sparse.extreme/compose/burst | 22.97 ms | 26.56 ms | -13.7% |
| entity-labels-sparse.extreme/compose/cold | 16.65 ms | 21.87 ms | -5.0% |
| entity-labels-sparse.extreme/compose/counts | 81.91 ms | 81.91 ms | -1.7% |
| entity-labels-sparse.extreme/compose/settle | 1.2 µs | 1.4 µs | -25.0% |
| entity-labels-sparse.extreme/compose/steady | 2.37 ms | 2.55 ms | -9.1% |
| entity-labels-sparse.extreme/compose/teardown | 10.23 ms | 10.91 ms | -9.3% |
| entity-labels-sparse.extreme/memory/mounted | 12709 KiB | 12709 KiB | -0.1% |
| entity-labels-sparse.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.extreme/plain/burst | 6.78 ms | 11.37 ms | -16.6% |
| entity-labels-sparse.extreme/plain/cold | 5.55 ms | 8.79 ms | -14.0% |
| entity-labels-sparse.extreme/plain/settle | 1.0 µs | 1.2 µs | -4.9% |
| entity-labels-sparse.extreme/plain/steady | 762.4 µs | 921.8 µs | -5.9% |
| entity-labels-sparse.extreme/plain/teardown | 5.24 ms | 6.15 ms | -4.7% |
| entity-labels-sparse.large/compose/burst | 9.79 ms | 13.02 ms | -7.9% |
| entity-labels-sparse.large/compose/cold | 7.51 ms | 12.36 ms | +3.8% |
| entity-labels-sparse.large/compose/counts | 30.59 ms | 30.59 ms | -2.8% |
| entity-labels-sparse.large/compose/settle | 1.0 µs | 1.1 µs | -13.9% |
| entity-labels-sparse.large/compose/steady | 1.14 ms | 1.40 ms | -8.7% |
| entity-labels-sparse.large/compose/teardown | 3.48 ms | 4.13 ms | -4.0% |
| entity-labels-sparse.large/memory/mounted | 6602 KiB | 6602 KiB | -0.1% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.large/plain/burst | 3.50 ms | 4.18 ms | +29.0% |
| entity-labels-sparse.large/plain/cold | 1.97 ms | 4.32 ms | -36.0% |
| entity-labels-sparse.large/plain/settle | 1.0 µs | 1.2 µs | +13.0% |
| entity-labels-sparse.large/plain/steady | 338.0 µs | 395.3 µs | -1.0% |
| entity-labels-sparse.large/plain/teardown | 1.63 ms | 1.81 ms | -2.8% |
| entity-labels-sparse.medium/compose/burst | 5.28 ms | 7.08 ms | +2.2% |
| entity-labels-sparse.medium/compose/cold | 5.08 ms | 7.70 ms | -1.8% |
| entity-labels-sparse.medium/compose/counts | 21.73 ms | 21.73 ms | +2.3% |
| entity-labels-sparse.medium/compose/settle | 0.6 µs | 0.8 µs | +1.6% |
| entity-labels-sparse.medium/compose/steady | 767.4 µs | 853.8 µs | +1.9% |
| entity-labels-sparse.medium/compose/teardown | 1.33 ms | 1.49 ms | +2.5% |
| entity-labels-sparse.medium/memory/mounted | 2921 KiB | 2921 KiB | +0.0% |
| entity-labels-sparse.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.medium/plain/burst | 1.38 ms | 1.94 ms | +2.2% |
| entity-labels-sparse.medium/plain/cold | 1.34 ms | 2.67 ms | +2.7% |
| entity-labels-sparse.medium/plain/settle | 0.5 µs | 0.7 µs | -4.0% |
| entity-labels-sparse.medium/plain/steady | 210.4 µs | 231.9 µs | +3.3% |
| entity-labels-sparse.medium/plain/teardown | 502.0 µs | 570.5 µs | +0.1% |
| entity-labels.extreme/compose/burst | 36.96 ms | 43.62 ms | +129.0% |
| entity-labels.extreme/compose/cold | 30.02 ms | 35.77 ms | +87.0% |
| entity-labels.extreme/compose/counts | 137.99 ms | 137.99 ms | +98.5% |
| entity-labels.extreme/compose/settle | 1.6 µs | 1.9 µs | +97.7% |
| entity-labels.extreme/compose/steady | 27.32 ms | 28.96 ms | +157.1% |
| entity-labels.extreme/compose/teardown | 14.42 ms | 16.18 ms | +81.6% |
| entity-labels.extreme/memory/mounted | 13413 KiB | 13413 KiB | +0.0% |
| entity-labels.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entity-labels.extreme/plain/burst | 10.45 ms | 14.06 ms | +74.8% |
| entity-labels.extreme/plain/cold | 9.58 ms | 12.01 ms | +115.9% |
| entity-labels.extreme/plain/settle | 1.2 µs | 1.7 µs | +122.6% |
| entity-labels.extreme/plain/steady | 895.9 µs | 1.03 ms | +92.3% |
| entity-labels.extreme/plain/teardown | 6.26 ms | 7.91 ms | +58.6% |
| entity-labels.large/compose/burst | 10.75 ms | 12.33 ms | -5.0% |
| entity-labels.large/compose/cold | 7.81 ms | 10.97 ms | -15.8% |
| entity-labels.large/compose/counts | 45.92 ms | 45.92 ms | -3.4% |
| entity-labels.large/compose/settle | 1.1 µs | 1.2 µs | -4.9% |
| entity-labels.large/compose/steady | 6.24 ms | 7.52 ms | -4.0% |
| entity-labels.large/compose/teardown | 3.75 ms | 4.48 ms | -7.2% |
| entity-labels.large/memory/mounted | 6969 KiB | 6969 KiB | -0.1% |
| entity-labels.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entity-labels.large/plain/burst | 2.53 ms | 3.98 ms | +0.1% |
| entity-labels.large/plain/cold | 3.02 ms | 4.09 ms | +47.9% |
| entity-labels.large/plain/settle | 0.9 µs | 1.0 µs | +0.6% |
| entity-labels.large/plain/steady | 345.0 µs | 393.3 µs | +2.5% |
| entity-labels.large/plain/teardown | 1.63 ms | 1.97 ms | -1.7% |
| entity-labels.medium/compose/burst | 6.55 ms | 9.58 ms | +117.4% |
| entity-labels.medium/compose/cold | 5.96 ms | 9.00 ms | +147.9% |
| entity-labels.medium/compose/counts | 25.11 ms | 25.11 ms | +119.7% |
| entity-labels.medium/compose/settle | 1.3 µs | 1.4 µs | +186.8% |
| entity-labels.medium/compose/steady | 5.16 ms | 5.61 ms | +124.3% |
| entity-labels.medium/compose/teardown | 1.74 ms | 1.90 ms | +104.4% |
| entity-labels.medium/memory/mounted | 3089 KiB | 3089 KiB | +0.0% |
| entity-labels.medium/memory/teardown | 9 KiB | 9 KiB | — |
| entity-labels.medium/plain/burst | 1.93 ms | 2.94 ms | +152.1% |
| entity-labels.medium/plain/cold | 1.77 ms | 5.49 ms | +108.9% |
| entity-labels.medium/plain/settle | 0.6 µs | 0.8 µs | +60.4% |
| entity-labels.medium/plain/steady | 213.9 µs | 248.6 µs | +79.7% |
| entity-labels.medium/plain/teardown | 531.4 µs | 668.3 µs | +74.9% |
| events/compose | 8.31 ms | 10.51 ms | -19.1% |
| events/memory/mounted | 2 KiB | 2 KiB | +100.0% |
| events/memory/teardown | 1 KiB | 1 KiB | — |
| events/plain | 7.63 ms | 12.05 ms | -19.8% |
| inspector.extreme/compose/burst | 5.88 ms | 7.22 ms | -18.8% |
| inspector.extreme/compose/cold | 11.83 ms | 24.24 ms | -40.8% |
| inspector.extreme/compose/counts | 24.17 ms | 24.17 ms | -30.6% |
| inspector.extreme/compose/settle | 1.2 µs | 1.3 µs | -7.8% |
| inspector.extreme/compose/steady | 171.8 µs | 197.8 µs | -21.9% |
| inspector.extreme/compose/teardown | 2.27 ms | 3.29 ms | -9.2% |
| inspector.extreme/memory/mounted | 18656 KiB | 18656 KiB | +0.0% |
| inspector.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| inspector.extreme/plain/burst | 1.10 ms | 1.56 ms | -34.4% |
| inspector.extreme/plain/cold | 5.79 ms | 7.80 ms | -22.4% |
| inspector.extreme/plain/settle | 0.9 µs | 1.1 µs | +18.4% |
| inspector.extreme/plain/steady | 65.9 µs | 105.5 µs | -20.5% |
| inspector.extreme/plain/teardown | 4.58 ms | 5.57 ms | -11.1% |
| inspector.large/compose/burst | 2.13 ms | 2.97 ms | -20.5% |
| inspector.large/compose/cold | 4.75 ms | 7.33 ms | -30.8% |
| inspector.large/compose/counts | 13.45 ms | 13.45 ms | -25.7% |
| inspector.large/compose/settle | 0.9 µs | 1.1 µs | -8.8% |
| inspector.large/compose/steady | 137.1 µs | 157.4 µs | -21.3% |
| inspector.large/compose/teardown | 842.4 µs | 1.22 ms | -23.0% |
| inspector.large/memory/mounted | 6676 KiB | 6676 KiB | +0.1% |
| inspector.large/memory/teardown | 16 KiB | 16 KiB | +77.8% |
| inspector.large/plain/burst | 480.2 µs | 566.9 µs | -18.1% |
| inspector.large/plain/cold | 2.19 ms | 3.08 ms | -22.4% |
| inspector.large/plain/settle | 0.5 µs | 0.6 µs | -8.2% |
| inspector.large/plain/steady | 55.5 µs | 64.1 µs | -14.6% |
| inspector.large/plain/teardown | 1.32 ms | 1.53 ms | -19.3% |
| inspector.medium/compose/burst | 1.36 ms | 1.43 ms | +3.4% |
| inspector.medium/compose/cold | 2.46 ms | 3.72 ms | +6.9% |
| inspector.medium/compose/counts | 5.86 ms | 5.86 ms | +0.6% |
| inspector.medium/compose/settle | 0.5 µs | 0.6 µs | +8.0% |
| inspector.medium/compose/steady | 190.3 µs | 192.5 µs | +1.5% |
| inspector.medium/compose/teardown | 399.0 µs | 512.7 µs | +0.3% |
| inspector.medium/memory/mounted | 1924 KiB | 1924 KiB | +0.0% |
| inspector.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| inspector.medium/plain/burst | 256.3 µs | 315.9 µs | +3.3% |
| inspector.medium/plain/cold | 954.1 µs | 2.75 ms | +9.7% |
| inspector.medium/plain/settle | 0.4 µs | 0.6 µs | -2.1% |
| inspector.medium/plain/steady | 65.6 µs | 80.9 µs | +4.4% |
| inspector.medium/plain/teardown | 381.0 µs | 480.4 µs | +8.0% |
| keyed-append/compose | 703.3 µs | 891.3 µs | -6.1% |
| keyed-append/memory/mounted | 2313 KiB | 2313 KiB | +0.0% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-append/plain | 1.18 ms | 1.55 ms | +5.1% |
| keyed-insert/compose | 2.68 ms | 3.12 ms | +97.3% |
| keyed-insert/memory/mounted | 2305 KiB | 2305 KiB | -0.0% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-insert/plain | 2.03 ms | 2.23 ms | +63.9% |
| keyed-prepend/compose | 2.50 ms | 2.99 ms | -28.8% |
| keyed-prepend/memory/mounted | 2313 KiB | 2313 KiB | +0.3% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-prepend/plain | 1.31 ms | 1.78 ms | -24.0% |
| keyed-remove/compose | 1.43 ms | 2.08 ms | -25.4% |
| keyed-remove/memory/mounted | 2317 KiB | 2317 KiB | +0.3% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-remove/plain | 1.12 ms | 1.34 ms | -19.6% |
| keyed-replace/compose | 33.04 ms | 40.34 ms | -15.9% |
| keyed-replace/memory/mounted | 2357 KiB | 2357 KiB | +0.0% |
| keyed-replace/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| keyed-replace/plain | 18.68 ms | 19.32 ms | -13.2% |
| keyed-reverse/compose | 3.06 ms | 3.20 ms | +123.1% |
| keyed-reverse/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-reverse/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| keyed-reverse/plain | 1.45 ms | 1.59 ms | +73.8% |
| keyed-rotate/compose | 1.51 ms | 1.63 ms | -1.3% |
| keyed-rotate/memory/mounted | 2317 KiB | 2317 KiB | +0.0% |
| keyed-rotate/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-rotate/plain | 985.2 µs | 1.10 ms | +0.2% |
| keyed-shuffle/compose | 2.89 ms | 3.06 ms | -0.1% |
| keyed-shuffle/memory/mounted | 2309 KiB | 2309 KiB | -0.7% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-shuffle/plain | 1.50 ms | 1.56 ms | +3.2% |
| mount-cycles/compose | 13.86 ms | 15.21 ms | -9.7% |
| mount-cycles/memory/mounted | 2 KiB | 2 KiB | +100.0% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | — |
| mount-cycles/plain | 10.87 ms | 16.19 ms | -19.3% |
| mount-dispose/compose | 4.72 ms | 9.10 ms | -35.8% |
| mount-dispose/memory/mounted | 9 KiB | 9 KiB | +800.0% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 5.14 ms | 6.25 ms | -26.2% |
| ordered-window-scroll/compose | 160.4 µs | 178.2 µs | -21.1% |
| ordered-window-scroll/memory/mounted | 1181 KiB | 1181 KiB | -0.1% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/compose | 11.27 ms | 11.82 ms | +1.4% |
| projection-keyed-append-500/memory/mounted | 3410 KiB | 3410 KiB | -0.2% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/plain | 2.54 ms | 4.30 ms | +17.5% |
| projection-observe-100/compose | 854.4 µs | 1.37 ms | -21.2% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +1.4% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 1.40 ms | 1.61 ms | +103.7% |
| projection-selection-500/memory/mounted | 4334 KiB | 4334 KiB | -0.2% |
| projection-selection-500/memory/teardown | 8 KiB | 8 KiB | — |
| projection-selection-500/plain | 181.9 µs | 194.5 µs | +78.1% |
| scene-2d.extreme/compose/burst | 27.25 ms | 41.13 ms | +101.8% |
| scene-2d.extreme/compose/cold | 10.52 ms | 20.13 ms | +82.7% |
| scene-2d.extreme/compose/counts | 224.14 ms | 224.14 ms | +105.0% |
| scene-2d.extreme/compose/settle | 1.7 µs | 1.9 µs | +91.0% |
| scene-2d.extreme/compose/steady | 93.01 ms | 101.24 ms | +99.4% |
| scene-2d.extreme/compose/teardown | 1.24 ms | 1.30 ms | +97.3% |
| scene-2d.extreme/memory/mounted | 10241 KiB | 10241 KiB | +0.0% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.extreme/plain/burst | 8.61 ms | 14.44 ms | +44.1% |
| scene-2d.extreme/plain/cold | 1.62 ms | 2.90 ms | +73.2% |
| scene-2d.extreme/plain/settle | 1.4 µs | 2.0 µs | +140.1% |
| scene-2d.extreme/plain/steady | 51.35 ms | 59.87 ms | +78.1% |
| scene-2d.extreme/plain/teardown | 602.3 µs | 778.5 µs | +110.7% |
| scene-2d.large/compose/burst | 16.01 ms | 23.62 ms | -27.9% |
| scene-2d.large/compose/cold | 4.85 ms | 6.74 ms | -22.0% |
| scene-2d.large/compose/counts | 129.66 ms | 129.66 ms | -25.6% |
| scene-2d.large/compose/settle | 1.0 µs | 1.2 µs | -39.5% |
| scene-2d.large/compose/steady | 55.38 ms | 62.90 ms | -26.1% |
| scene-2d.large/compose/teardown | 749.1 µs | 1.25 ms | -24.6% |
| scene-2d.large/memory/mounted | 4272 KiB | 4272 KiB | +0.0% |
| scene-2d.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.large/plain/burst | 5.39 ms | 8.81 ms | -27.4% |
| scene-2d.large/plain/cold | 949.1 µs | 2.36 ms | -30.6% |
| scene-2d.large/plain/settle | 1.1 µs | 1.1 µs | -24.0% |
| scene-2d.large/plain/steady | 33.56 ms | 37.19 ms | -23.5% |
| scene-2d.large/plain/teardown | 370.9 µs | 588.5 µs | -27.9% |
| scene-2d.medium/compose/burst | 22.04 ms | 27.89 ms | +130.2% |
| scene-2d.medium/compose/cold | 4.17 ms | 7.70 ms | +142.9% |
| scene-2d.medium/compose/counts | 149.69 ms | 149.69 ms | +119.4% |
| scene-2d.medium/compose/settle | 1.4 µs | 2.9 µs | +199.8% |
| scene-2d.medium/compose/steady | 68.08 ms | 72.13 ms | +104.4% |
| scene-2d.medium/compose/teardown | 995.0 µs | 1.40 ms | +151.2% |
| scene-2d.medium/memory/mounted | 2366 KiB | 2366 KiB | +0.3% |
| scene-2d.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| scene-2d.medium/plain/burst | 5.82 ms | 10.41 ms | +71.9% |
| scene-2d.medium/plain/cold | 2.35 ms | 3.70 ms | +215.6% |
| scene-2d.medium/plain/settle | 1.3 µs | 1.8 µs | +187.0% |
| scene-2d.medium/plain/steady | 41.27 ms | 42.00 ms | +93.1% |
| scene-2d.medium/plain/teardown | 496.0 µs | 713.7 µs | +124.8% |
| scene-3d/compose | 9.56 ms | 10.80 ms | +165.1% |
| scene-3d/memory/mounted | 1357 KiB | 1357 KiB | +0.6% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | — |
| scene-3d/plain | 3.93 ms | 5.65 ms | +140.4% |
| session-cycle.extreme/compose/burst | 125.29 ms | 174.05 ms | +16.7% |
| session-cycle.extreme/compose/cold | 3.9 µs | 8.0 µs | -1.2% |
| session-cycle.extreme/compose/counts | 293.95 ms | 293.95 ms | +23.2% |
| session-cycle.extreme/compose/settle | 1.9 µs | 2.4 µs | +13.0% |
| session-cycle.extreme/compose/steady | 184.67 ms | 276.15 ms | +53.4% |
| session-cycle.extreme/compose/teardown | 2.3 µs | 2.5 µs | +3.3% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.extreme/plain/burst | 111.79 ms | 180.73 ms | +46.6% |
| session-cycle.extreme/plain/cold | 4.2 µs | 9.5 µs | +6.9% |
| session-cycle.extreme/plain/settle | 1.8 µs | 2.2 µs | -1.1% |
| session-cycle.extreme/plain/steady | 212.93 ms | 241.59 ms | +51.9% |
| session-cycle.extreme/plain/teardown | 1.9 µs | 2.3 µs | -7.8% |
| session-cycle.large/compose/burst | 51.94 ms | 76.09 ms | +67.2% |
| session-cycle.large/compose/cold | 3.4 µs | 6.4 µs | -15.0% |
| session-cycle.large/compose/counts | 135.46 ms | 135.46 ms | +51.5% |
| session-cycle.large/compose/settle | 1.6 µs | 2.2 µs | +4.7% |
| session-cycle.large/compose/steady | 62.61 ms | 93.48 ms | +43.4% |
| session-cycle.large/compose/teardown | 1.8 µs | 2.4 µs | -5.2% |
| session-cycle.large/memory/mounted | 10 KiB | 10 KiB | +400.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 42.68 ms | 59.33 ms | +74.4% |
| session-cycle.large/plain/cold | 4.1 µs | 4.6 µs | +6.3% |
| session-cycle.large/plain/settle | 1.5 µs | 1.9 µs | +7.8% |
| session-cycle.large/plain/steady | 64.40 ms | 93.86 ms | +27.8% |
| session-cycle.large/plain/teardown | 1.8 µs | 2.1 µs | +12.9% |
| session-cycle.medium/compose/burst | 7.30 ms | 13.70 ms | -25.9% |
| session-cycle.medium/compose/cold | 2.0 µs | 2.7 µs | -27.1% |
| session-cycle.medium/compose/counts | 26.19 ms | 26.19 ms | -29.0% |
| session-cycle.medium/compose/settle | 0.8 µs | 0.9 µs | -28.3% |
| session-cycle.medium/compose/steady | 12.18 ms | 15.69 ms | -39.3% |
| session-cycle.medium/compose/teardown | 0.9 µs | 1.1 µs | -23.4% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/plain/burst | 6.27 ms | 11.21 ms | -46.1% |
| session-cycle.medium/plain/cold | 1.9 µs | 4.3 µs | -30.4% |
| session-cycle.medium/plain/settle | 0.9 µs | 1.0 µs | -19.2% |
| session-cycle.medium/plain/steady | 10.44 ms | 16.07 ms | -30.2% |
| session-cycle.medium/plain/teardown | 0.9 µs | 1.1 µs | -24.3% |
| spatial-scene.extreme/compose/burst | 94.11 ms | 109.33 ms | -12.0% |
| spatial-scene.extreme/compose/cold | 11.13 ms | 14.56 ms | +5.0% |
| spatial-scene.extreme/compose/counts | 161.22 ms | 161.22 ms | -10.0% |
| spatial-scene.extreme/compose/settle | 1.5 µs | 1.9 µs | -16.3% |
| spatial-scene.extreme/compose/steady | 41.87 ms | 50.57 ms | +8.4% |
| spatial-scene.extreme/compose/teardown | 4.01 ms | 5.43 ms | -2.7% |
| spatial-scene.extreme/memory/mounted | 7275 KiB | 7275 KiB | +7.1% |
| spatial-scene.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| spatial-scene.extreme/plain/burst | 43.80 ms | 53.99 ms | -4.1% |
| spatial-scene.extreme/plain/cold | 2.38 ms | 5.12 ms | +10.8% |
| spatial-scene.extreme/plain/settle | 1.6 µs | 2.0 µs | -17.6% |
| spatial-scene.extreme/plain/steady | 55.85 ms | 65.58 ms | -1.1% |
| spatial-scene.extreme/plain/teardown | 1.55 ms | 2.14 ms | -22.0% |
| spatial-scene.large/compose/burst | 22.18 ms | 24.62 ms | -29.6% |
| spatial-scene.large/compose/cold | 2.03 ms | 3.04 ms | -53.5% |
| spatial-scene.large/compose/counts | 45.23 ms | 45.23 ms | -32.0% |
| spatial-scene.large/compose/settle | 0.9 µs | 1.0 µs | -35.3% |
| spatial-scene.large/compose/steady | 13.25 ms | 13.85 ms | -24.0% |
| spatial-scene.large/compose/teardown | 582.8 µs | 688.3 µs | -29.8% |
| spatial-scene.large/memory/mounted | 1857 KiB | 1857 KiB | +0.1% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.large/plain/burst | 7.12 ms | 10.63 ms | -50.0% |
| spatial-scene.large/plain/cold | 673.9 µs | 1.43 ms | -30.9% |
| spatial-scene.large/plain/settle | 0.9 µs | 1.1 µs | -30.9% |
| spatial-scene.large/plain/steady | 16.84 ms | 18.32 ms | -20.5% |
| spatial-scene.large/plain/teardown | 206.5 µs | 516.2 µs | -31.5% |
| spatial-scene.medium/compose/burst | 14.47 ms | 19.74 ms | +66.5% |
| spatial-scene.medium/compose/cold | 1.42 ms | 5.16 ms | +57.4% |
| spatial-scene.medium/compose/counts | 35.94 ms | 35.94 ms | +66.9% |
| spatial-scene.medium/compose/settle | 1.2 µs | 2.2 µs | +21.8% |
| spatial-scene.medium/compose/steady | 10.40 ms | 12.75 ms | +87.7% |
| spatial-scene.medium/compose/teardown | 406.5 µs | 850.9 µs | +82.7% |
| spatial-scene.medium/memory/mounted | 741 KiB | 741 KiB | +1.1% |
| spatial-scene.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| spatial-scene.medium/plain/burst | 5.10 ms | 6.64 ms | +39.0% |
| spatial-scene.medium/plain/cold | 440.3 µs | 1.17 ms | +39.8% |
| spatial-scene.medium/plain/settle | 0.9 µs | 2.1 µs | +30.9% |
| spatial-scene.medium/plain/steady | 9.45 ms | 11.38 ms | +65.6% |
| spatial-scene.medium/plain/teardown | 117.3 µs | 163.1 µs | +30.1% |
| status-panel/compose | 349.9 µs | 395.0 µs | -5.8% |
| status-panel/memory/mounted | 59 KiB | 59 KiB | +0.0% |
| status-panel/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| status-panel/plain | 71.1 µs | 219.7 µs | +10.0% |
| unwind/compose | 4.85 ms | 7.20 ms | +145.2% |
| unwind/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| unwind/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| unwind/plain | 3.92 ms | 4.83 ms | +169.5% |
| update-batched/compose | 2.35 ms | 2.54 ms | +131.3% |
| update-batched/memory/mounted | 2008 KiB | 2008 KiB | -0.4% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-batched/plain | 1.01 ms | 1.10 ms | +127.6% |
| update-fanout/compose | 1.82 ms | 1.90 ms | -1.9% |
| update-fanout/memory/mounted | 1989 KiB | 1989 KiB | +0.0% |
| update-fanout/memory/teardown | 8 KiB | 8 KiB | — |
| update-fanout/plain | 1.02 ms | 1.06 ms | -1.8% |
| update-leaf/compose | 30.3 µs | 49.5 µs | -18.7% |
| update-leaf/memory/mounted | 3019 KiB | 3019 KiB | +0.0% |
| update-leaf/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| update-leaf/plain | 14.9 µs | 17.4 µs | -8.1% |
| update-repeated/compose | 259.5 µs | 278.2 µs | +84.1% |
| update-repeated/memory/mounted | 17 KiB | 17 KiB | +6.2% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | — |
| update-repeated/plain | 43.4 µs | 43.8 µs | +131.4% |
| virtual-filtered-list.extreme/compose/burst | 770.63 ms | 780.68 ms | -0.1% |
| virtual-filtered-list.extreme/compose/cold | 474.79 ms | 490.60 ms | +2.9% |
| virtual-filtered-list.extreme/compose/counts | 1284.08 ms | 1284.08 ms | +0.8% |
| virtual-filtered-list.extreme/compose/settle | 1.9 µs | 2.1 µs | +11.7% |
| virtual-filtered-list.extreme/compose/steady | 12.51 ms | 14.78 ms | -13.3% |
| virtual-filtered-list.extreme/compose/teardown | 644.0 µs | 681.5 µs | +4.6% |
| virtual-filtered-list.extreme/memory/mounted | 29092 KiB | 29092 KiB | -0.1% |
| virtual-filtered-list.extreme/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| virtual-filtered-list.extreme/plain/burst | 739.34 ms | 759.65 ms | +2.4% |
| virtual-filtered-list.extreme/plain/cold | 471.32 ms | 483.44 ms | +1.8% |
| virtual-filtered-list.extreme/plain/settle | 1.9 µs | 2.4 µs | +1.7% |
| virtual-filtered-list.extreme/plain/steady | 10.57 ms | 14.15 ms | -7.4% |
| virtual-filtered-list.extreme/plain/teardown | 183.1 µs | 251.1 µs | -4.2% |
| virtual-filtered-list.large/compose/burst | 86.46 ms | 90.21 ms | -27.6% |
| virtual-filtered-list.large/compose/cold | 50.50 ms | 56.07 ms | -29.6% |
| virtual-filtered-list.large/compose/counts | 151.65 ms | 151.65 ms | -29.9% |
| virtual-filtered-list.large/compose/settle | 1.7 µs | 2.3 µs | -1.1% |
| virtual-filtered-list.large/compose/steady | 8.01 ms | 11.95 ms | -39.4% |
| virtual-filtered-list.large/compose/teardown | 271.9 µs | 463.4 µs | -18.3% |
| virtual-filtered-list.large/memory/mounted | 6524 KiB | 6524 KiB | +0.0% |
| virtual-filtered-list.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| virtual-filtered-list.large/plain/burst | 75.51 ms | 76.66 ms | -31.8% |
| virtual-filtered-list.large/plain/cold | 47.52 ms | 50.72 ms | -32.0% |
| virtual-filtered-list.large/plain/settle | 1.6 µs | 1.9 µs | -7.0% |
| virtual-filtered-list.large/plain/steady | 5.11 ms | 7.62 ms | -18.2% |
| virtual-filtered-list.large/plain/teardown | 86.4 µs | 258.4 µs | -15.9% |
| virtual-filtered-list.medium/compose/burst | 16.58 ms | 18.17 ms | -22.2% |
| virtual-filtered-list.medium/compose/cold | 8.06 ms | 8.82 ms | -20.9% |
| virtual-filtered-list.medium/compose/counts | 38.30 ms | 38.30 ms | -23.0% |
| virtual-filtered-list.medium/compose/settle | 0.8 µs | 1.1 µs | -33.6% |
| virtual-filtered-list.medium/compose/steady | 6.32 ms | 10.23 ms | -27.7% |
| virtual-filtered-list.medium/compose/teardown | 160.6 µs | 187.1 µs | -15.7% |
| virtual-filtered-list.medium/memory/mounted | 1649 KiB | 1649 KiB | -0.5% |
| virtual-filtered-list.medium/memory/teardown | 0 KiB | 0 KiB | — |
| virtual-filtered-list.medium/plain/burst | 12.68 ms | 13.50 ms | -21.9% |
| virtual-filtered-list.medium/plain/cold | 7.33 ms | 7.85 ms | -21.7% |
| virtual-filtered-list.medium/plain/settle | 0.9 µs | 1.1 µs | -30.9% |
| virtual-filtered-list.medium/plain/steady | 3.85 ms | 4.57 ms | -24.2% |
| virtual-filtered-list.medium/plain/teardown | 42.5 µs | 75.9 µs | -25.5% |

## Trends over the last 6 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 6
    line [5309.1, 3930.7, 2825.2, 2889.8, 5398.3, 5340.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [3258.4, 4532.7, 4595.4, 4462.2, 6154.1, 4583.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [6300.8, 6879.1, 5534.5, 7403.3, 9660.9, 8303.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [39322.4, 39055.0, 40096.3, 42568.6, 58481.7, 42099.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.5, 0.9, 0.9, 0.7, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [12225.0, 13538.2, 13764.1, 13756.1, 20383.8, 14067.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1139.8, 1618.4, 1664.9, 1790.5, 2328.2, 1806.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [2531.8, 1775.5, 1773.1, 3204.3, 1765.5, 1761.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [3507.7, 3820.0, 4369.6, 5967.2, 3478.5, 3610.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [42614.6, 29082.1, 30741.2, 53890.6, 27973.1, 29279.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.6, 0.7, 0.8, 0.8, 0.5, 0.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [15652.8, 10726.8, 10772.6, 20843.1, 10657.6, 10766.2]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [907.6, 734.1, 840.2, 1241.4, 892.9, 759.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [855.0, 1082.2, 597.2, 599.4, 503.3, 1125.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [2012.2, 1484.5, 980.0, 1275.9, 1128.4, 1745.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [17411.7, 20674.8, 11676.3, 11807.6, 10119.4, 20374.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.0, 0.6, 0.5, 0.4, 0.3, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [5968.8, 7851.1, 4546.6, 4426.5, 3752.4, 7943.2]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [486.5, 349.8, 220.2, 217.4, 312.8, 420.7]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 6
    line [2500.0, 2445.7, 2552.2, 2584.1, 4410.4, 2442.2]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 6
    line [625.7, 593.2, 553.0, 541.3, 741.3, 552.9]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 6
    line [6577.0, 7311.7, 7794.2, 5376.9, 5041.7, 7658.2]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 6
    line [110736.8, 92567.8, 107819.9, 84935.0, 73265.0, 57387.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [741803.2, 833069.7, 646100.1, 544074.5, 609450.8, 913182.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [448922.9, 495198.1, 366116.4, 319854.6, 380590.7, 540140.9]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [1261835.8, 1380213.8, 1048610.2, 880494.6, 1098730.0, 1432804.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.4, 2.2, 3.1, 1.3, 2.4, 2.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [12042.9, 16924.0, 9783.0, 8745.2, 8969.9, 16735.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1297.7, 1490.0, 1240.3, 1151.5, 1389.2, 1690.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [107366.7, 90474.6, 91154.9, 141199.7, 94850.2, 91957.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [60597.7, 50873.8, 50626.4, 78694.9, 52600.9, 50924.4]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [187195.8, 155968.0, 159034.9, 245684.3, 163555.2, 155939.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.7, 1.2, 1.7, 1.9, 1.9, 1.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [9406.9, 7679.9, 9842.1, 16109.3, 8295.5, 7951.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [494.4, 467.0, 483.7, 648.6, 526.3, 489.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [37079.7, 42528.1, 41736.2, 43197.1, 59212.9, 44728.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [20437.5, 22692.4, 22261.8, 23207.3, 32563.6, 23058.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [67948.5, 86389.4, 83366.7, 86380.5, 117779.3, 87554.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.7, 1.2, 1.3, 1.7, 1.5, 1.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [6830.0, 9426.0, 8612.6, 9083.6, 10443.2, 8751.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [189.7, 227.9, 241.1, 261.6, 322.1, 251.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [15859.4, 11369.8, 11380.2, 10023.3, 13591.9, 15861.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [617.0, 395.0, 402.7, 337.7, 481.3, 529.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [19888.8, 17984.6, 15943.5, 16606.2, 21599.4, 22249.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.8, 0.7, 1.1, 0.8, 0.6, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [1031.3, 809.0, 611.3, 626.9, 1000.3, 1037.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [534.2, 427.7, 383.1, 382.9, 503.3, 532.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [5969.8, 4400.4, 4461.2, 8933.1, 5521.3, 5107.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [267.1, 244.0, 228.0, 361.3, 302.1, 226.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [11158.1, 7452.1, 8912.4, 14389.0, 9160.6, 8319.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.6, 0.9, 0.9, 0.9, 0.8, 0.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [832.7, 605.9, 629.7, 1003.8, 632.3, 619.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [214.7, 181.6, 184.6, 323.0, 213.7, 196.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [2465.9, 3169.8, 1842.2, 2099.2, 1900.7, 2866.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [205.7, 227.7, 167.8, 169.0, 155.6, 230.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [4367.6, 5450.8, 3653.4, 4617.8, 4004.6, 7072.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.6, 0.6, 1.0, 0.7, 0.4, 0.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [836.2, 1000.5, 638.5, 626.6, 527.0, 1020.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [102.9, 118.0, 89.7, 94.8, 76.9, 120.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [54152.9, 38892.5, 45185.3, 47142.3, 44867.9, 31397.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [36900.6, 31896.7, 31671.4, 40341.1, 25078.3, 18439.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [231825.1, 148883.4, 168242.3, 204527.4, 174981.4, 122423.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.6, 1.8, 1.6, 1.8, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [65539.5, 39402.9, 49010.2, 49698.6, 47417.8, 36267.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1840.1, 1039.8, 1397.4, 1330.3, 1197.5, 925.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [8829.0, 11203.0, 9607.5, 10546.9, 14139.4, 10773.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [7156.8, 6599.3, 7889.1, 7969.4, 10691.0, 8874.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [32372.8, 41535.4, 40845.1, 44895.3, 62387.0, 46987.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.8, 1.2, 1.1, 1.2, 1.1, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [8861.5, 12010.3, 11616.5, 12986.4, 17159.6, 13330.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [249.7, 298.8, 297.1, 322.5, 398.0, 312.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [6648.1, 8948.4, 5421.7, 4786.0, 6755.3, 8499.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4388.3, 7160.6, 5002.4, 3189.6, 3711.4, 5687.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [27526.7, 39401.4, 30670.0, 27233.4, 26786.3, 45576.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.1, 1.1, 1.0, 0.8, 1.6, 1.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [6512.3, 8710.6, 5612.2, 4949.7, 5137.2, 9536.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [186.7, 261.4, 188.8, 150.9, 191.4, 293.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [32152.0, 32352.8, 30723.8, 34186.0, 43302.2, 34715.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [18926.3, 18025.8, 18617.9, 20286.8, 31043.0, 23756.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [235510.7, 220474.6, 233726.3, 263457.0, 302463.8, 260502.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.7, 1.9, 1.4, 2.0, 1.6, 1.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [110593.1, 123523.4, 120306.0, 135736.9, 141865.3, 133452.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [840.0, 950.1, 941.4, 1010.6, 1164.9, 1037.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [19771.0, 13105.3, 15625.6, 18647.1, 14850.5, 10093.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [11531.2, 11559.5, 10430.0, 11043.5, 11084.3, 7482.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [138481.5, 95590.1, 110374.4, 118134.7, 106454.0, 77108.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.8, 2.0, 1.3, 1.3, 1.6, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [63489.7, 42617.3, 48311.1, 53591.3, 50617.4, 35360.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [598.3, 385.9, 475.5, 479.2, 436.2, 305.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [7274.4, 5968.9, 5774.0, 9975.6, 6488.2, 5928.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4498.9, 3389.8, 3180.7, 7014.3, 3477.8, 3294.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [47630.5, 43461.1, 42686.5, 71245.1, 50559.2, 48359.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 1.1, 1.0, 1.4, 1.1, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [19165.7, 17078.7, 16195.7, 24764.9, 16821.1, 16917.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [227.6, 185.0, 192.4, 323.1, 207.1, 192.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [47282.1, 39873.7, 41379.4, 55880.8, 44932.0, 41077.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [30851.5, 17725.6, 23982.8, 38074.2, 28499.3, 25924.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [217514.2, 163017.7, 181183.2, 254528.0, 190586.6, 167744.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.2, 1.5, 1.9, 1.7, 2.2, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [72057.9, 67266.9, 73735.7, 90642.7, 79375.2, 72383.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1221.8, 1013.4, 1116.9, 1484.1, 1312.3, 1086.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [14497.1, 15063.9, 12724.1, 10633.5, 10739.4, 17596.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [10648.3, 12250.2, 7900.3, 7148.0, 8213.0, 13118.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [82788.8, 102189.2, 68158.2, 69677.4, 64984.2, 104550.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.0, 1.8, 1.6, 1.1, 1.4, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [26448.7, 31174.5, 24215.6, 21323.6, 17910.0, 34109.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [413.7, 438.2, 354.6, 313.6, 266.8, 482.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [4432.0, 6096.5, 5293.2, 6583.9, 8528.7, 6546.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [3171.3, 3527.2, 3206.4, 3590.1, 5190.5, 3758.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [20153.5, 29228.1, 29605.3, 32019.2, 38802.6, 28663.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.8, 1.0, 1.0, 1.0, 1.0, 0.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [7376.7, 8990.8, 9108.4, 9358.4, 12963.4, 9426.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [130.3, 162.1, 174.1, 173.5, 222.6, 175.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [15580.6, 20270.6, 15467.3, 19165.8, 8471.7, 16199.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [92065.5, 96593.1, 115131.3, 105560.3, 74542.3, 113119.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [314246.7, 304359.4, 353318.6, 319106.2, 194686.2, 354101.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.0, 2.3, 1.7, 2.1, 1.3, 1.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [85114.5, 86145.4, 83442.4, 94815.6, 49461.7, 91811.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [57234.6, 57364.2, 50976.0, 62707.2, 35919.0, 51968.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [7439.6, 7781.5, 7894.2, 9254.7, 8970.8, 7855.9]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [33029.2, 29556.5, 30212.6, 42716.2, 31301.9, 28162.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [135531.8, 117804.6, 122729.5, 163778.0, 123227.4, 108135.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.5, 1.2, 1.3, 1.5, 1.7, 1.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [37117.6, 34009.4, 34700.5, 55052.8, 41657.6, 33780.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [13188.6, 11168.8, 11285.8, 16826.3, 15888.8, 11180.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [5859.2, 7296.3, 6313.2, 4939.8, 4089.3, 7812.0]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [17188.8, 17946.9, 13707.8, 14936.3, 11112.2, 20291.1]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [79142.3, 97523.6, 66630.0, 57667.6, 58025.5, 106518.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.6, 1.3, 1.8, 0.8, 1.4, 1.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [29631.9, 38628.0, 27959.1, 23687.4, 20137.8, 39301.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [7159.0, 7520.6, 6676.9, 5181.7, 5629.0, 8436.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [50373.1, 56168.2, 57526.7, 66727.8, 69085.1, 66585.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [20514.4, 18001.8, 19193.5, 23563.8, 25579.5, 19670.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [150804.7, 166373.4, 166312.3, 187719.1, 228405.5, 176733.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.7, 1.7, 2.1, 2.3, 1.7, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [27089.9, 42399.3, 38830.1, 46886.1, 50463.2, 37422.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [9680.6, 10738.5, 10642.6, 12567.8, 11561.9, 11354.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [17769.5, 20721.5, 20183.6, 22353.4, 27897.1, 22804.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [6322.1, 7554.1, 7115.6, 8742.3, 9900.9, 8157.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [46158.2, 72940.6, 74148.4, 57040.0, 79910.6, 59110.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.1, 1.4, 1.5, 1.3, 1.4, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [8837.0, 11942.8, 12587.5, 12290.6, 15139.3, 12525.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2067.3, 2443.3, 2359.5, 2481.6, 2791.3, 2579.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [14073.0, 11126.3, 13590.7, 13781.9, 11842.3, 8799.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [6365.9, 4274.1, 5561.2, 6735.2, 4634.0, 3117.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [43165.9, 27743.2, 37889.8, 36914.5, 35217.7, 24067.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.1, 1.0, 0.8, 1.4, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [8343.0, 6289.1, 7630.6, 8039.6, 7880.4, 5464.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1354.1, 1018.9, 1101.2, 1135.0, 1067.4, 802.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [172645.3, 110678.3, 133676.5, 133898.9, 133005.6, 87490.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [29472.4, 31457.8, 32170.1, 29102.3, 24601.6, 21981.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [436124.2, 329656.0, 369693.5, 372379.9, 360205.2, 262792.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.6, 2.1, 1.8, 1.8, 1.9, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [153499.9, 94572.1, 122687.3, 122361.2, 121512.8, 96804.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [15300.6, 11756.0, 13180.0, 12944.1, 13842.6, 10301.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [27012.3, 37780.6, 34417.8, 38416.6, 44700.9, 39482.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [6346.2, 7629.0, 7444.6, 7763.2, 10019.4, 7591.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [76461.3, 95000.5, 96401.6, 101752.9, 136800.4, 107366.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.4, 1.5, 1.5, 1.8, 1.7, 1.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [24619.0, 33180.5, 35598.7, 35746.8, 46683.0, 34323.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2513.6, 2848.3, 2749.4, 2850.3, 2967.5, 3142.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [19371.1, 21235.8, 19321.5, 20690.8, 11139.6, 21476.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4788.9, 4801.1, 5434.9, 4501.5, 3229.9, 5794.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [60064.8, 68514.5, 75731.2, 62459.5, 33088.4, 81553.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.8, 1.6, 1.2, 2.1, 0.6, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [16543.8, 19316.0, 21200.4, 17984.8, 10385.3, 20880.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1354.8, 1114.5, 1199.5, 1235.1, 663.8, 1323.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [24998.5, 21857.9, 22023.1, 34306.4, 26622.3, 22974.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [21655.9, 15455.1, 17076.8, 26338.4, 17532.4, 16650.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [91880.3, 75132.1, 77791.4, 113796.1, 83319.1, 81912.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.8, 1.5, 1.5, 1.8, 1.6, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [2635.3, 2111.4, 2184.9, 3429.3, 2606.9, 2371.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [11502.9, 9802.1, 10003.8, 14180.1, 11279.0, 10227.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [11400.3, 9328.7, 10035.4, 14058.0, 10630.0, 9791.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [8946.3, 7253.0, 7720.8, 13055.3, 7233.9, 7512.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [36052.9, 29772.9, 29928.4, 45693.8, 31462.3, 30594.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.9, 1.1, 1.3, 1.2, 1.2, 1.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [1350.8, 1077.0, 1158.7, 1589.3, 1250.8, 1142.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [3694.4, 3254.3, 3584.7, 4808.5, 3623.3, 3480.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [4961.9, 4190.0, 3395.0, 3904.5, 5168.4, 5283.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4691.8, 3205.8, 2808.0, 2838.9, 5171.8, 5078.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [15850.9, 14071.7, 12183.2, 14437.0, 21245.3, 21733.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.7, 0.7, 1.0, 0.8, 0.6, 0.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [766.9, 579.7, 486.5, 517.4, 753.2, 767.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1294.3, 1111.9, 1027.4, 1111.8, 1294.4, 1326.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [30156.0, 29602.0, 34049.5, 32478.5, 16138.3, 36963.7]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [26498.2, 25075.2, 29166.9, 23356.7, 16051.6, 30015.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [113983.9, 107944.6, 141142.8, 97621.7, 69509.1, 137994.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.0, 1.8, 1.6, 2.1, 0.8, 1.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [19961.2, 17398.3, 25421.0, 15878.0, 10624.5, 27318.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [12564.4, 13720.0, 13550.5, 13094.5, 7941.2, 14420.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [12993.8, 10954.3, 10755.2, 17126.1, 11310.6, 10747.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [11531.8, 8227.8, 8802.4, 14288.9, 9279.8, 7810.5]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [55953.0, 42679.6, 42929.6, 79484.1, 47563.5, 45922.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 1.2, 1.3, 1.8, 1.1, 1.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [8515.9, 6320.8, 6266.6, 13250.7, 6500.2, 6243.1]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [4406.1, 3670.3, 3698.0, 5718.8, 4040.8, 3748.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [5559.5, 4755.3, 5611.7, 4907.9, 3010.7, 6546.2]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4587.1, 4209.3, 5133.0, 3831.0, 2404.4, 5960.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [23151.0, 21534.7, 25536.3, 17586.5, 11426.5, 25108.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.3, 1.1, 0.7, 0.9, 0.4, 1.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [3863.7, 3730.1, 4877.6, 3268.7, 2299.6, 5158.8]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1452.2, 1423.7, 1499.5, 1334.9, 850.0, 1737.6]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 6
    line [7603.8, 8214.2, 8541.0, 9421.9, 10267.0, 8306.0]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [4239.5, 5652.2, 5401.4, 5568.3, 7243.3, 5880.9]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [12201.6, 12637.6, 12208.4, 13622.7, 20001.4, 11831.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [22665.0, 23928.6, 24130.6, 26528.1, 34816.8, 24168.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.8, 1.2, 1.2, 1.1, 1.3, 1.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [134.9, 156.6, 147.4, 150.4, 219.9, 171.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1523.0, 1981.0, 1839.2, 1954.4, 2499.2, 2269.8]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [4013.2, 3010.9, 3625.5, 3683.1, 2682.7, 2132.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [9183.5, 6611.0, 7545.9, 7161.2, 6873.3, 4754.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [17436.2, 14392.6, 16070.8, 19555.0, 18091.8, 13449.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.1, 0.8, 0.7, 0.6, 1.0, 0.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [256.6, 182.3, 191.4, 193.5, 174.2, 137.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1398.8, 959.0, 1053.2, 1079.4, 1094.3, 842.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [1351.8, 1028.8, 718.3, 745.1, 1315.9, 1361.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [2494.4, 1653.1, 1265.2, 1253.0, 2296.1, 2455.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [4643.4, 4488.3, 3579.6, 3657.6, 5822.8, 5856.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [0.6, 0.5, 0.6, 0.5, 0.5, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [186.2, 158.3, 120.6, 121.0, 187.4, 190.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [402.3, 341.1, 268.6, 274.4, 397.9, 399.0]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 6
    line [793.1, 714.6, 725.1, 1140.9, 748.7, 703.3]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 6
    line [2001.0, 2575.8, 1591.6, 1440.0, 1358.2, 2680.3]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 6
    line [2226.6, 2332.0, 2272.6, 2440.0, 3506.1, 2495.5]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 6
    line [2624.0, 1826.4, 2409.4, 2651.5, 1919.8, 1432.4]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 6
    line [45807.2, 32439.3, 33564.2, 55337.4, 39298.4, 33041.6]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 6
    line [2283.3, 2903.9, 1539.8, 1503.0, 1369.2, 3055.3]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 6
    line [2207.1, 1527.5, 1515.4, 2968.5, 1531.8, 1511.3]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 6
    line [2890.9, 2192.6, 1559.1, 1616.3, 2894.0, 2892.1]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 6
    line [17493.8, 14826.1, 15277.9, 22953.1, 15349.2, 13860.2]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 6
    line [10202.5, 6970.8, 8762.4, 9335.8, 7353.2, 4720.3]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 6
    line [251.6, 208.9, 250.4, 248.1, 203.2, 160.4]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 6
    line [11157.0, 6752.9, 6498.6, 5861.3, 11114.8, 11271.2]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 6
    line [1309.1, 1036.5, 1241.6, 1302.5, 1084.6, 854.4]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 6
    line [1184.8, 1151.2, 1364.1, 941.9, 688.5, 1402.4]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [23462.1, 27107.7, 27832.2, 26197.0, 13505.2, 27248.4]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [8646.0, 11268.1, 11998.9, 8193.3, 5755.6, 10516.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [173314.8, 189758.3, 217468.5, 161706.7, 109322.6, 224142.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.4, 2.4, 1.6, 2.4, 0.9, 1.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [70400.8, 72616.1, 88573.3, 64140.9, 46636.2, 93005.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1019.3, 1061.0, 1076.3, 1101.3, 628.0, 1238.8]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [27885.9, 24935.9, 27500.9, 29629.5, 22195.4, 16005.6]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [5491.5, 4515.3, 5313.5, 5883.8, 6219.0, 4848.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [203204.0, 165009.0, 196486.3, 196944.2, 174158.1, 129659.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.8, 1.3, 1.1, 1.4, 1.7, 1.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [94418.2, 69019.5, 90228.2, 90289.1, 74934.2, 55376.2]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [1245.3, 1021.0, 1158.7, 1284.0, 993.9, 749.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [17594.9, 19195.3, 21149.9, 15727.8, 9574.2, 22044.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [3358.0, 3454.0, 3719.1, 4971.1, 1715.6, 4167.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [121139.4, 123927.9, 148763.9, 111114.4, 68227.8, 149688.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.2, 1.9, 1.2, 1.5, 0.5, 1.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [51610.0, 54093.7, 67222.8, 45391.0, 33310.8, 68082.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [817.1, 816.7, 889.4, 892.7, 396.1, 995.0]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 6
    line [7420.4, 6352.0, 8443.6, 5227.1, 3605.3, 9556.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [120648.0, 106676.5, 93746.0, 152704.6, 107319.1, 125286.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4.5, 4.7, 3.9, 4.8, 4.0, 3.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [471065.8, 325182.0, 335080.1, 317619.4, 238640.1, 293954.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.4, 2.2, 2.1, 2.4, 1.7, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [173883.9, 198837.5, 197169.9, 176141.0, 120369.7, 184667.7]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2.4, 2.3, 2.2, 2.3, 2.2, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [47742.0, 44568.5, 56047.4, 51371.6, 31062.0, 51939.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [4.4, 4.2, 3.4, 5.0, 4.0, 3.4]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [133047.6, 117560.2, 118695.0, 114562.9, 89430.4, 135459.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.9, 1.5, 2.4, 1.5, 1.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [60508.7, 59375.2, 59684.9, 65271.0, 43670.5, 62612.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2.3, 2.1, 1.8, 2.7, 1.9, 1.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [13079.7, 12967.9, 15622.1, 10816.3, 9844.3, 7297.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [3.9, 3.3, 3.0, 3.3, 2.7, 2.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [41601.7, 34221.7, 41619.1, 37420.8, 36896.2, 26188.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.9, 1.4, 1.1, 1.1, 1.2, 0.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [25697.9, 14219.8, 18890.0, 23217.4, 20083.0, 12182.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2.1, 1.4, 1.1, 1.3, 1.2, 0.9]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [102628.5, 85180.6, 81629.4, 140739.4, 106886.3, 94110.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [9488.7, 6726.8, 10757.8, 12077.7, 10604.2, 11133.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [200550.8, 180814.3, 164834.8, 286106.9, 179156.6, 161218.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.5, 1.3, 1.5, 1.5, 1.8, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [44072.2, 36388.5, 40088.4, 57554.4, 38612.3, 41867.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [2878.1, 2756.5, 2964.0, 5051.2, 4118.4, 4008.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [39252.1, 26988.1, 35414.2, 39659.3, 31510.1, 22175.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [3473.1, 2596.8, 3258.6, 3516.4, 4370.5, 2032.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [80467.3, 57165.5, 73986.9, 74720.3, 66495.2, 45233.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.6, 1.1, 0.9, 1.3, 1.4, 0.9]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [20767.6, 13962.4, 19474.5, 19492.3, 17441.8, 13251.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [928.2, 680.1, 891.5, 1067.4, 830.0, 582.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [10647.5, 13235.2, 8908.7, 8081.1, 8692.2, 14471.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [1130.3, 1348.3, 898.2, 804.7, 899.4, 1415.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [27366.3, 36150.4, 25133.2, 23823.8, 21533.8, 35944.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.5, 1.1, 1.2, 0.8, 1.0, 1.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [7448.8, 10234.8, 6487.2, 6417.6, 5541.0, 10403.0]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [291.6, 322.2, 231.8, 212.3, 222.5, 406.5]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 6
    line [415.1, 350.4, 352.5, 597.7, 371.7, 349.9]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 6
    line [3620.9, 4338.4, 4640.8, 2656.9, 1976.9, 4848.1]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 6
    line [1686.4, 1638.8, 2317.7, 1299.2, 1015.4, 2348.3]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 6
    line [1803.6, 1229.0, 934.3, 972.0, 1856.8, 1820.7]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 6
    line [22.6, 30.2, 30.7, 29.4, 37.2, 30.3]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 6
    line [221.9, 228.0, 259.8, 179.1, 141.0, 259.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 6
    line [724842.7, 632002.3, 584169.5, 555454.3, 771090.6, 770625.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 6
    line [446844.8, 381898.4, 341546.6, 324406.5, 461319.6, 474785.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 6
    line [1192075.0, 1035528.5, 933528.3, 876601.4, 1274072.0, 1284084.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.0, 2.4, 3.4, 2.1, 1.7, 1.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 6
    line [12791.7, 9114.9, 8878.9, 9617.6, 14439.6, 12513.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [645.1, 534.3, 573.6, 479.2, 615.5, 644.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 6
    line [74141.3, 87476.1, 84161.5, 89554.3, 119433.3, 86457.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 6
    line [45256.4, 50046.8, 49322.3, 50108.7, 71688.0, 50499.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 6
    line [131246.7, 150494.7, 148912.6, 153193.6, 216462.7, 151653.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 6
    line [1.1, 1.7, 1.6, 1.7, 1.7, 1.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 6
    line [6298.8, 8037.8, 8243.5, 7799.5, 13207.4, 8005.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [212.0, 247.3, 265.7, 281.3, 333.0, 271.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 6
    line [28196.6, 22145.1, 24177.6, 24074.5, 21318.8, 16577.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 6
    line [13119.1, 10001.6, 12045.1, 12819.1, 10194.5, 8062.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 6
    line [62105.4, 44490.1, 53915.7, 58410.4, 49720.1, 38295.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 6
    line [2.0, 1.1, 0.7, 1.0, 1.3, 0.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 6
    line [12840.1, 8042.8, 11595.4, 11447.1, 8752.3, 6323.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 6
    line [286.6, 190.4, 223.4, 234.4, 190.6, 160.6]
```
