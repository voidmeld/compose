# Compose performance

Latest: `3d5d99c7dfa8f9d0664687c36689c2948cb935ea` on 2026-12-11T023143Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 5.17 ms | 5.22 ms | -22.1% |
| animate-many/memory/mounted | 2082 KiB | 2082 KiB | +0.0% |
| animate-many/memory/teardown | 1 KiB | 1 KiB | — |
| animate-many/plain | 1.30 ms | 1.36 ms | -23.5% |
| animated-navigation.extreme/compose/burst | 7.23 ms | 7.77 ms | +14.3% |
| animated-navigation.extreme/compose/cold | 11.32 ms | 15.63 ms | +11.0% |
| animated-navigation.extreme/compose/counts | 85.85 ms | 85.85 ms | +46.0% |
| animated-navigation.extreme/compose/settle | 1.1 µs | 1.5 µs | -28.3% |
| animated-navigation.extreme/compose/steady | 30.70 ms | 32.41 ms | +32.9% |
| animated-navigation.extreme/compose/teardown | 2.64 ms | 3.15 ms | +1.9% |
| animated-navigation.extreme/memory/mounted | 6509 KiB | 6509 KiB | +0.1% |
| animated-navigation.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.extreme/plain/burst | 1.42 ms | 1.45 ms | +39.0% |
| animated-navigation.extreme/plain/cold | 5.84 ms | 8.66 ms | +10.0% |
| animated-navigation.extreme/plain/settle | 1.1 µs | 1.9 µs | +5.8% |
| animated-navigation.extreme/plain/steady | 22.71 ms | 23.20 ms | +68.7% |
| animated-navigation.extreme/plain/teardown | 3.92 ms | 4.17 ms | +1.5% |
| animated-navigation.large/compose/burst | 3.03 ms | 3.39 ms | +48.7% |
| animated-navigation.large/compose/cold | 5.57 ms | 7.80 ms | +67.3% |
| animated-navigation.large/compose/counts | 46.45 ms | 46.45 ms | +47.8% |
| animated-navigation.large/compose/settle | 1.7 µs | 2.0 µs | +171.9% |
| animated-navigation.large/compose/steady | 19.75 ms | 20.41 ms | +48.3% |
| animated-navigation.large/compose/teardown | 1.49 ms | 1.75 ms | +101.6% |
| animated-navigation.large/memory/mounted | 3253 KiB | 3253 KiB | +0.0% |
| animated-navigation.large/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| animated-navigation.large/plain/burst | 519.7 µs | 625.4 µs | +36.0% |
| animated-navigation.large/plain/cold | 2.88 ms | 6.53 ms | +83.7% |
| animated-navigation.large/plain/settle | 1.3 µs | 2.5 µs | +164.7% |
| animated-navigation.large/plain/steady | 6.58 ms | 6.66 ms | +28.2% |
| animated-navigation.large/plain/teardown | 1.35 ms | 1.95 ms | +66.2% |
| animated-navigation.medium/compose/burst | 573.7 µs | 613.6 µs | -25.5% |
| animated-navigation.medium/compose/cold | 684.6 µs | 1.25 ms | -39.6% |
| animated-navigation.medium/compose/counts | 9.77 ms | 9.77 ms | -25.2% |
| animated-navigation.medium/compose/settle | 0.3 µs | 0.4 µs | -40.6% |
| animated-navigation.medium/compose/steady | 4.62 ms | 4.65 ms | -23.5% |
| animated-navigation.medium/compose/teardown | 155.8 µs | 214.1 µs | -33.7% |
| animated-navigation.medium/memory/mounted | 1067 KiB | 1067 KiB | -0.8% |
| animated-navigation.medium/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.medium/plain/burst | 125.6 µs | 160.9 µs | -23.7% |
| animated-navigation.medium/plain/cold | 443.7 µs | 786.8 µs | +6.0% |
| animated-navigation.medium/plain/settle | 0.2 µs | 0.3 µs | -39.7% |
| animated-navigation.medium/plain/steady | 1.50 ms | 1.54 ms | -24.1% |
| animated-navigation.medium/plain/teardown | 114.4 µs | 162.3 µs | -33.5% |
| branch-swap/compose | 4.77 ms | 5.98 ms | +14.5% |
| branch-swap/memory/mounted | 23 KiB | 23 KiB | +64.3% |
| branch-swap/memory/teardown | 1 KiB | 1 KiB | — |
| branch-swap/plain | 3.36 ms | 4.24 ms | +0.5% |
| cold-mount-100/compose | 841.0 µs | 1.02 ms | +1.4% |
| cold-mount-100/memory/mounted | 2455 KiB | 2455 KiB | +0.0% |
| cold-mount-100/memory/teardown | 1 KiB | 1 KiB | — |
| cold-mount-100/plain | 801.4 µs | 1.24 ms | +23.4% |
| cold-mount-1000/compose | 6.89 ms | 8.86 ms | +46.1% |
| cold-mount-1000/memory/mounted | 24052 KiB | 24052 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 9 KiB | 9 KiB | — |
| cold-mount-1000/plain | 4.66 ms | 6.91 ms | +48.0% |
| cold-mount-10000/compose | 84.38 ms | 91.05 ms | +35.3% |
| cold-mount-10000/memory/mounted | 245537 KiB | 245537 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 1 KiB | 1 KiB | — |
| cold-mount-10000/plain | 47.72 ms | 61.65 ms | -7.1% |
| data-grid.extreme/compose/burst | 493.81 ms | 560.83 ms | -17.1% |
| data-grid.extreme/compose/cold | 288.59 ms | 317.19 ms | -19.4% |
| data-grid.extreme/compose/counts | 844.45 ms | 844.45 ms | -12.7% |
| data-grid.extreme/compose/settle | 2.4 µs | 3.2 µs | +5.1% |
| data-grid.extreme/compose/steady | 8.01 ms | 9.73 ms | -22.3% |
| data-grid.extreme/compose/teardown | 949.5 µs | 1.48 ms | -27.7% |
| data-grid.extreme/memory/mounted | 30375 KiB | 30375 KiB | +0.0% |
| data-grid.extreme/memory/teardown | 16 KiB | 16 KiB | +100.0% |
| data-grid.extreme/plain/burst | 474.41 ms | 528.85 ms | -12.9% |
| data-grid.extreme/plain/cold | 281.36 ms | 406.61 ms | -17.5% |
| data-grid.extreme/plain/settle | 2.5 µs | 3.1 µs | +6.8% |
| data-grid.extreme/plain/steady | 10.53 ms | 21.87 ms | -23.8% |
| data-grid.extreme/plain/teardown | 434.2 µs | 908.7 µs | -25.2% |
| data-grid.large/compose/burst | 133.44 ms | 152.30 ms | +48.7% |
| data-grid.large/compose/cold | 73.02 ms | 87.52 ms | +51.1% |
| data-grid.large/compose/counts | 231.32 ms | 231.32 ms | +51.9% |
| data-grid.large/compose/settle | 2.7 µs | 3.4 µs | +133.9% |
| data-grid.large/compose/steady | 11.52 ms | 18.23 ms | +57.9% |
| data-grid.large/compose/teardown | 642.1 µs | 1.25 ms | +56.4% |
| data-grid.large/memory/mounted | 7053 KiB | 7053 KiB | +0.0% |
| data-grid.large/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.large/plain/burst | 108.26 ms | 110.91 ms | +41.2% |
| data-grid.large/plain/cold | 65.45 ms | 75.50 ms | +38.4% |
| data-grid.large/plain/settle | 2.9 µs | 3.7 µs | +134.4% |
| data-grid.large/plain/steady | 8.67 ms | 12.04 ms | +29.9% |
| data-grid.large/plain/teardown | 229.3 µs | 308.4 µs | +85.0% |
| data-grid.medium/compose/burst | 65.55 ms | 71.05 ms | +12.2% |
| data-grid.medium/compose/cold | 34.32 ms | 37.45 ms | +9.1% |
| data-grid.medium/compose/counts | 122.18 ms | 122.18 ms | +9.7% |
| data-grid.medium/compose/settle | 1.9 µs | 2.4 µs | -20.0% |
| data-grid.medium/compose/steady | 13.94 ms | 16.79 ms | +10.5% |
| data-grid.medium/compose/teardown | 412.1 µs | 605.2 µs | +28.6% |
| data-grid.medium/memory/mounted | 3676 KiB | 3676 KiB | +0.2% |
| data-grid.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| data-grid.medium/plain/burst | 52.97 ms | 55.81 ms | +6.8% |
| data-grid.medium/plain/cold | 32.23 ms | 37.45 ms | +9.1% |
| data-grid.medium/plain/settle | 2.0 µs | 11.5 µs | -27.3% |
| data-grid.medium/plain/steady | 7.52 ms | 9.75 ms | +15.3% |
| data-grid.medium/plain/teardown | 106.2 µs | 246.5 µs | -12.0% |
| dense-dashboard.extreme/compose/burst | 14.35 ms | 17.68 ms | -23.5% |
| dense-dashboard.extreme/compose/cold | 480.0 µs | 1.04 ms | -18.3% |
| dense-dashboard.extreme/compose/counts | 20.18 ms | 20.18 ms | -26.4% |
| dense-dashboard.extreme/compose/settle | 1.2 µs | 1.9 µs | -14.9% |
| dense-dashboard.extreme/compose/steady | 844.8 µs | 870.7 µs | -19.6% |
| dense-dashboard.extreme/compose/teardown | 488.4 µs | 939.8 µs | -24.9% |
| dense-dashboard.extreme/memory/mounted | 1315 KiB | 1315 KiB | +0.1% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 6.03 ms | 8.73 ms | -20.7% |
| dense-dashboard.extreme/plain/cold | 346.1 µs | 409.5 µs | +30.6% |
| dense-dashboard.extreme/plain/settle | 0.8 µs | 1.6 µs | -36.9% |
| dense-dashboard.extreme/plain/steady | 113.3 µs | 123.6 µs | -20.2% |
| dense-dashboard.extreme/plain/teardown | 189.9 µs | 280.9 µs | -21.4% |
| dense-dashboard.large/compose/burst | 6.88 ms | 10.53 ms | +33.3% |
| dense-dashboard.large/compose/cold | 325.4 µs | 1.12 ms | +38.3% |
| dense-dashboard.large/compose/counts | 10.38 ms | 10.38 ms | +3.1% |
| dense-dashboard.large/compose/settle | 1.7 µs | 2.2 µs | +76.7% |
| dense-dashboard.large/compose/steady | 862.1 µs | 920.8 µs | +37.0% |
| dense-dashboard.large/compose/teardown | 295.7 µs | 500.0 µs | +61.6% |
| dense-dashboard.large/memory/mounted | 699 KiB | 699 KiB | +1.2% |
| dense-dashboard.large/memory/teardown | 9 KiB | 9 KiB | — |
| dense-dashboard.large/plain/burst | 3.45 ms | 5.72 ms | +56.1% |
| dense-dashboard.large/plain/cold | 140.6 µs | 663.2 µs | +66.6% |
| dense-dashboard.large/plain/settle | 1.0 µs | 2.2 µs | +9.5% |
| dense-dashboard.large/plain/steady | 116.3 µs | 124.5 µs | +25.8% |
| dense-dashboard.large/plain/teardown | 108.7 µs | 175.6 µs | +41.2% |
| dense-dashboard.medium/compose/burst | 1.54 ms | 2.39 ms | -24.4% |
| dense-dashboard.medium/compose/cold | 103.3 µs | 214.7 µs | -41.8% |
| dense-dashboard.medium/compose/counts | 2.75 ms | 2.75 ms | -46.9% |
| dense-dashboard.medium/compose/settle | 0.5 µs | 0.6 µs | -45.5% |
| dense-dashboard.medium/compose/steady | 566.0 µs | 584.6 µs | -19.2% |
| dense-dashboard.medium/compose/teardown | 65.2 µs | 82.2 µs | -38.2% |
| dense-dashboard.medium/memory/mounted | 337 KiB | 337 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 481.1 µs | 1.23 ms | -52.6% |
| dense-dashboard.medium/plain/cold | 44.4 µs | 131.6 µs | -47.2% |
| dense-dashboard.medium/plain/settle | 0.4 µs | 0.5 µs | -31.8% |
| dense-dashboard.medium/plain/steady | 81.8 µs | 91.3 µs | -16.7% |
| dense-dashboard.medium/plain/teardown | 26.4 µs | 40.1 µs | -27.6% |
| entities-identity-churn-10.extreme/compose/burst | 38.83 ms | 44.93 ms | +28.4% |
| entities-identity-churn-10.extreme/compose/cold | 23.42 ms | 33.95 ms | +38.4% |
| entities-identity-churn-10.extreme/compose/counts | 159.63 ms | 159.63 ms | +46.1% |
| entities-identity-churn-10.extreme/compose/settle | 1.4 µs | 3.2 µs | +26.2% |
| entities-identity-churn-10.extreme/compose/steady | 42.46 ms | 47.80 ms | +15.9% |
| entities-identity-churn-10.extreme/compose/teardown | 1.03 ms | 1.79 ms | +20.7% |
| entities-identity-churn-10.extreme/memory/mounted | 4493 KiB | 4493 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.extreme/plain/burst | 13.79 ms | 20.43 ms | +32.8% |
| entities-identity-churn-10.extreme/plain/cold | 6.72 ms | 11.05 ms | +9.5% |
| entities-identity-churn-10.extreme/plain/settle | 1.4 µs | 1.7 µs | +24.5% |
| entities-identity-churn-10.extreme/plain/steady | 28.04 ms | 32.31 ms | +14.1% |
| entities-identity-churn-10.extreme/plain/teardown | 342.6 µs | 837.7 µs | +15.1% |
| entities-identity-churn-10.large/compose/burst | 14.47 ms | 25.75 ms | -5.4% |
| entities-identity-churn-10.large/compose/cold | 11.07 ms | 22.18 ms | -9.7% |
| entities-identity-churn-10.large/compose/counts | 67.20 ms | 67.20 ms | +8.5% |
| entities-identity-churn-10.large/compose/settle | 1.4 µs | 2.2 µs | -31.2% |
| entities-identity-churn-10.large/compose/steady | 18.48 ms | 20.66 ms | +5.3% |
| entities-identity-churn-10.large/compose/teardown | 433.6 µs | 774.4 µs | +4.3% |
| entities-identity-churn-10.large/memory/mounted | 1833 KiB | 1833 KiB | +0.4% |
| entities-identity-churn-10.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.large/plain/burst | 4.73 ms | 8.66 ms | -3.5% |
| entities-identity-churn-10.large/plain/cold | 4.02 ms | 7.02 ms | +2.2% |
| entities-identity-churn-10.large/plain/settle | 1.1 µs | 1.8 µs | -18.5% |
| entities-identity-churn-10.large/plain/steady | 10.73 ms | 11.65 ms | +16.0% |
| entities-identity-churn-10.large/plain/teardown | 120.2 µs | 349.0 µs | -10.5% |
| entities-identity-churn-10.medium/compose/burst | 3.63 ms | 5.45 ms | -34.5% |
| entities-identity-churn-10.medium/compose/cold | 3.51 ms | 4.54 ms | -18.8% |
| entities-identity-churn-10.medium/compose/counts | 18.72 ms | 18.72 ms | -32.3% |
| entities-identity-churn-10.medium/compose/settle | 0.5 µs | 0.7 µs | -49.3% |
| entities-identity-churn-10.medium/compose/steady | 4.00 ms | 5.39 ms | -30.7% |
| entities-identity-churn-10.medium/compose/teardown | 110.5 µs | 120.5 µs | -37.2% |
| entities-identity-churn-10.medium/memory/mounted | 967 KiB | 967 KiB | +0.1% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 1.25 ms | 1.99 ms | -17.6% |
| entities-identity-churn-10.medium/plain/cold | 715.6 µs | 1.34 ms | -49.3% |
| entities-identity-churn-10.medium/plain/settle | 0.4 µs | 0.5 µs | -51.4% |
| entities-identity-churn-10.medium/plain/steady | 2.64 ms | 3.00 ms | -27.3% |
| entities-identity-churn-10.medium/plain/teardown | 32.7 µs | 52.0 µs | -27.5% |
| entities-identity-churn-50.extreme/compose/burst | 55.01 ms | 74.38 ms | +16.8% |
| entities-identity-churn-50.extreme/compose/cold | 28.92 ms | 46.11 ms | +13.1% |
| entities-identity-churn-50.extreme/compose/counts | 360.14 ms | 360.14 ms | +1.4% |
| entities-identity-churn-50.extreme/compose/settle | 2.1 µs | 2.6 µs | -21.7% |
| entities-identity-churn-50.extreme/compose/steady | 160.54 ms | 193.69 ms | -7.8% |
| entities-identity-churn-50.extreme/compose/teardown | 1.31 ms | 2.29 ms | +1.6% |
| entities-identity-churn-50.extreme/memory/mounted | 4505 KiB | 4505 KiB | +0.2% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.extreme/plain/burst | 16.22 ms | 36.91 ms | -9.9% |
| entities-identity-churn-50.extreme/plain/cold | 7.97 ms | 18.80 ms | +11.4% |
| entities-identity-churn-50.extreme/plain/settle | 2.2 µs | 2.5 µs | -18.8% |
| entities-identity-churn-50.extreme/plain/steady | 64.63 ms | 83.28 ms | -15.4% |
| entities-identity-churn-50.extreme/plain/teardown | 365.6 µs | 476.7 µs | -35.0% |
| entities-identity-churn-50.large/compose/burst | 15.08 ms | 21.56 ms | +52.6% |
| entities-identity-churn-50.large/compose/cold | 8.28 ms | 14.79 ms | +27.4% |
| entities-identity-churn-50.large/compose/counts | 90.77 ms | 90.77 ms | +27.6% |
| entities-identity-churn-50.large/compose/settle | 1.3 µs | 2.9 µs | +39.3% |
| entities-identity-churn-50.large/compose/steady | 44.86 ms | 52.47 ms | +23.6% |
| entities-identity-churn-50.large/compose/teardown | 359.0 µs | 443.7 µs | +20.1% |
| entities-identity-churn-50.large/memory/mounted | 1923 KiB | 1923 KiB | -0.4% |
| entities-identity-churn-50.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-50.large/plain/burst | 5.79 ms | 7.59 ms | +63.4% |
| entities-identity-churn-50.large/plain/cold | 2.13 ms | 4.02 ms | +30.5% |
| entities-identity-churn-50.large/plain/settle | 1.1 µs | 1.3 µs | +6.6% |
| entities-identity-churn-50.large/plain/steady | 18.34 ms | 23.38 ms | +27.5% |
| entities-identity-churn-50.large/plain/teardown | 103.6 µs | 133.4 µs | +18.7% |
| entities-identity-churn-50.medium/compose/burst | 9.76 ms | 16.12 ms | +74.5% |
| entities-identity-churn-50.medium/compose/cold | 4.81 ms | 7.37 ms | +51.8% |
| entities-identity-churn-50.medium/compose/counts | 60.67 ms | 60.67 ms | +59.6% |
| entities-identity-churn-50.medium/compose/settle | 2.1 µs | 2.8 µs | +102.1% |
| entities-identity-churn-50.medium/compose/steady | 21.84 ms | 34.45 ms | +37.7% |
| entities-identity-churn-50.medium/compose/teardown | 303.3 µs | 372.4 µs | +76.6% |
| entities-identity-churn-50.medium/memory/mounted | 1077 KiB | 1077 KiB | +0.1% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 3.11 ms | 4.52 ms | +45.9% |
| entities-identity-churn-50.medium/plain/cold | 1.50 ms | 5.17 ms | +86.4% |
| entities-identity-churn-50.medium/plain/settle | 2.3 µs | 3.6 µs | +123.8% |
| entities-identity-churn-50.medium/plain/steady | 10.13 ms | 12.99 ms | +63.3% |
| entities-identity-churn-50.medium/plain/teardown | 86.1 µs | 114.7 µs | +72.7% |
| entities-identity-churn.extreme/compose/burst | 71.16 ms | 102.75 ms | +106.1% |
| entities-identity-churn.extreme/compose/cold | 26.81 ms | 54.36 ms | +30.2% |
| entities-identity-churn.extreme/compose/counts | 321.78 ms | 321.78 ms | +119.1% |
| entities-identity-churn.extreme/compose/settle | 3.3 µs | 3.7 µs | +168.3% |
| entities-identity-churn.extreme/compose/steady | 150.49 ms | 167.75 ms | +133.1% |
| entities-identity-churn.extreme/compose/teardown | 2.32 ms | 3.45 ms | +128.0% |
| entities-identity-churn.extreme/memory/mounted | 4862 KiB | 4862 KiB | +0.6% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.extreme/plain/burst | 22.78 ms | 32.98 ms | +86.1% |
| entities-identity-churn.extreme/plain/cold | 8.31 ms | 18.19 ms | +54.9% |
| entities-identity-churn.extreme/plain/settle | 3.0 µs | 3.6 µs | +167.7% |
| entities-identity-churn.extreme/plain/steady | 49.72 ms | 73.34 ms | +35.5% |
| entities-identity-churn.extreme/plain/teardown | 720.9 µs | 1.19 ms | +109.8% |
| entities-identity-churn.large/compose/burst | 10.56 ms | 14.59 ms | -2.9% |
| entities-identity-churn.large/compose/cold | 6.64 ms | 14.14 ms | -28.5% |
| entities-identity-churn.large/compose/counts | 55.81 ms | 55.81 ms | -22.0% |
| entities-identity-churn.large/compose/settle | 1.2 µs | 2.5 µs | +9.7% |
| entities-identity-churn.large/compose/steady | 17.46 ms | 20.64 ms | -20.8% |
| entities-identity-churn.large/compose/teardown | 272.3 µs | 303.8 µs | -12.6% |
| entities-identity-churn.large/memory/mounted | 1816 KiB | 1816 KiB | +0.4% |
| entities-identity-churn.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.large/plain/burst | 3.48 ms | 8.16 ms | -10.5% |
| entities-identity-churn.large/plain/cold | 2.44 ms | 3.87 ms | -3.4% |
| entities-identity-churn.large/plain/settle | 0.6 µs | 1.1 µs | -43.4% |
| entities-identity-churn.large/plain/steady | 7.93 ms | 10.34 ms | -31.6% |
| entities-identity-churn.large/plain/teardown | 70.6 µs | 131.2 µs | -16.3% |
| entities-identity-churn.medium/compose/burst | 10.83 ms | 14.53 ms | +15.0% |
| entities-identity-churn.medium/compose/cold | 5.54 ms | 13.99 ms | +11.4% |
| entities-identity-churn.medium/compose/counts | 44.58 ms | 44.58 ms | +18.5% |
| entities-identity-churn.medium/compose/settle | 2.0 µs | 5.6 µs | +30.3% |
| entities-identity-churn.medium/compose/steady | 15.64 ms | 29.83 ms | +8.8% |
| entities-identity-churn.medium/compose/teardown | 264.4 µs | 413.6 µs | +6.9% |
| entities-identity-churn.medium/memory/mounted | 1034 KiB | 1034 KiB | +0.0% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.medium/plain/burst | 2.86 ms | 4.94 ms | -8.8% |
| entities-identity-churn.medium/plain/cold | 1.34 ms | 2.79 ms | +7.6% |
| entities-identity-churn.medium/plain/settle | 0.8 µs | 0.9 µs | -32.0% |
| entities-identity-churn.medium/plain/steady | 7.61 ms | 11.48 ms | +14.2% |
| entities-identity-churn.medium/plain/teardown | 63.0 µs | 88.9 µs | -9.6% |
| entities-integrated.extreme/compose/burst | 14.82 ms | 30.84 ms | -20.3% |
| entities-integrated.extreme/compose/cold | 95.06 ms | 126.05 ms | +18.5% |
| entities-integrated.extreme/compose/counts | 320.84 ms | 320.84 ms | +40.9% |
| entities-integrated.extreme/compose/settle | 1.9 µs | 11.3 µs | +10.9% |
| entities-integrated.extreme/compose/steady | 79.54 ms | 118.83 ms | +10.8% |
| entities-integrated.extreme/compose/teardown | 53.16 ms | 64.77 ms | +15.6% |
| entities-integrated.extreme/memory/mounted | 45021 KiB | 45021 KiB | -0.7% |
| entities-integrated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.extreme/plain/burst | 5.22 ms | 6.45 ms | -3.0% |
| entities-integrated.extreme/plain/cold | 30.89 ms | 42.46 ms | +67.6% |
| entities-integrated.extreme/plain/settle | 1.9 µs | 2.9 µs | +26.6% |
| entities-integrated.extreme/plain/steady | 22.18 ms | 34.54 ms | +14.0% |
| entities-integrated.extreme/plain/teardown | 24.16 ms | 29.11 ms | +27.4% |
| entities-integrated.large/compose/burst | 9.50 ms | 20.39 ms | +31.6% |
| entities-integrated.large/compose/cold | 46.04 ms | 60.93 ms | +79.6% |
| entities-integrated.large/compose/counts | 172.43 ms | 172.43 ms | +71.9% |
| entities-integrated.large/compose/settle | 2.6 µs | 3.3 µs | +169.2% |
| entities-integrated.large/compose/steady | 60.38 ms | 74.69 ms | +93.0% |
| entities-integrated.large/compose/teardown | 23.16 ms | 25.05 ms | +137.0% |
| entities-integrated.large/memory/mounted | 18701 KiB | 18701 KiB | -0.1% |
| entities-integrated.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-integrated.large/plain/burst | 3.11 ms | 6.70 ms | +59.8% |
| entities-integrated.large/plain/cold | 11.22 ms | 27.19 ms | +65.7% |
| entities-integrated.large/plain/settle | 2.3 µs | 3.1 µs | +113.3% |
| entities-integrated.large/plain/steady | 15.13 ms | 20.82 ms | +68.0% |
| entities-integrated.large/plain/teardown | 8.02 ms | 8.78 ms | +102.0% |
| entities-integrated.medium/compose/burst | 4.03 ms | 7.32 ms | -24.7% |
| entities-integrated.medium/compose/cold | 10.95 ms | 18.72 ms | -27.9% |
| entities-integrated.medium/compose/counts | 48.48 ms | 48.48 ms | -22.2% |
| entities-integrated.medium/compose/settle | 1.1 µs | 3.4 µs | +19.1% |
| entities-integrated.medium/compose/steady | 20.11 ms | 27.03 ms | -20.0% |
| entities-integrated.medium/compose/teardown | 4.71 ms | 6.38 ms | -3.1% |
| entities-integrated.medium/memory/mounted | 10113 KiB | 10113 KiB | -0.1% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.medium/plain/burst | 1.19 ms | 2.76 ms | -27.4% |
| entities-integrated.medium/plain/cold | 4.78 ms | 6.84 ms | +18.1% |
| entities-integrated.medium/plain/settle | 0.6 µs | 0.9 µs | -35.7% |
| entities-integrated.medium/plain/steady | 5.62 ms | 7.80 ms | -22.7% |
| entities-integrated.medium/plain/teardown | 1.32 ms | 2.03 ms | -24.5% |
| entities-relevance-saturated.extreme/compose/burst | 90.14 ms | 108.68 ms | +5.0% |
| entities-relevance-saturated.extreme/compose/cold | 33.89 ms | 67.30 ms | +37.9% |
| entities-relevance-saturated.extreme/compose/counts | 252.43 ms | 252.43 ms | +4.6% |
| entities-relevance-saturated.extreme/compose/settle | 2.3 µs | 2.6 µs | -18.0% |
| entities-relevance-saturated.extreme/compose/steady | 48.66 ms | 76.29 ms | -17.5% |
| entities-relevance-saturated.extreme/compose/teardown | 13.99 ms | 15.93 ms | -12.2% |
| entities-relevance-saturated.extreme/memory/mounted | 13637 KiB | 13637 KiB | +0.1% |
| entities-relevance-saturated.extreme/memory/teardown | 16 KiB | 16 KiB | +1500.0% |
| entities-relevance-saturated.extreme/plain/burst | 20.07 ms | 31.59 ms | +4.1% |
| entities-relevance-saturated.extreme/plain/cold | 9.84 ms | 25.33 ms | +1.6% |
| entities-relevance-saturated.extreme/plain/settle | 2.3 µs | 2.7 µs | -27.0% |
| entities-relevance-saturated.extreme/plain/steady | 94.31 ms | 107.13 ms | -4.7% |
| entities-relevance-saturated.extreme/plain/teardown | 3.39 ms | 3.97 ms | +15.7% |
| entities-relevance-saturated.large/compose/burst | 36.00 ms | 47.11 ms | +22.9% |
| entities-relevance-saturated.large/compose/cold | 12.18 ms | 18.27 ms | +16.3% |
| entities-relevance-saturated.large/compose/counts | 94.13 ms | 94.13 ms | +12.6% |
| entities-relevance-saturated.large/compose/settle | 2.1 µs | 2.4 µs | -18.6% |
| entities-relevance-saturated.large/compose/steady | 20.99 ms | 29.39 ms | +18.5% |
| entities-relevance-saturated.large/compose/teardown | 3.72 ms | 4.40 ms | +10.9% |
| entities-relevance-saturated.large/memory/mounted | 5418 KiB | 5418 KiB | -0.1% |
| entities-relevance-saturated.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.large/plain/burst | 7.34 ms | 10.82 ms | +13.8% |
| entities-relevance-saturated.large/plain/cold | 4.98 ms | 10.04 ms | +14.7% |
| entities-relevance-saturated.large/plain/settle | 1.9 µs | 2.7 µs | -10.5% |
| entities-relevance-saturated.large/plain/steady | 37.04 ms | 44.95 ms | +23.5% |
| entities-relevance-saturated.large/plain/teardown | 1.23 ms | 1.44 ms | -9.0% |
| entities-relevance-saturated.medium/compose/burst | 9.68 ms | 13.81 ms | +4.7% |
| entities-relevance-saturated.medium/compose/cold | 4.12 ms | 7.63 ms | +30.8% |
| entities-relevance-saturated.medium/compose/counts | 26.81 ms | 26.81 ms | +4.9% |
| entities-relevance-saturated.medium/compose/settle | 1.1 µs | 1.2 µs | -5.5% |
| entities-relevance-saturated.medium/compose/steady | 6.60 ms | 10.17 ms | +17.1% |
| entities-relevance-saturated.medium/compose/teardown | 910.8 µs | 939.9 µs | +14.9% |
| entities-relevance-saturated.medium/memory/mounted | 2708 KiB | 2708 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-saturated.medium/plain/burst | 2.02 ms | 3.88 ms | +21.8% |
| entities-relevance-saturated.medium/plain/cold | 1.72 ms | 4.06 ms | +77.6% |
| entities-relevance-saturated.medium/plain/settle | 1.0 µs | 12.9 µs | +0.1% |
| entities-relevance-saturated.medium/plain/steady | 11.34 ms | 14.05 ms | +7.6% |
| entities-relevance-saturated.medium/plain/teardown | 282.8 µs | 426.3 µs | +13.5% |
| entities-relevance-sweep.extreme/compose/burst | 103.33 ms | 118.55 ms | +23.3% |
| entities-relevance-sweep.extreme/compose/cold | 22.61 ms | 53.80 ms | +26.5% |
| entities-relevance-sweep.extreme/compose/counts | 319.31 ms | 319.31 ms | +29.6% |
| entities-relevance-sweep.extreme/compose/settle | 2.2 µs | 2.7 µs | +56.8% |
| entities-relevance-sweep.extreme/compose/steady | 112.30 ms | 134.30 ms | +19.2% |
| entities-relevance-sweep.extreme/compose/teardown | 12.01 ms | 13.82 ms | +23.8% |
| entities-relevance-sweep.extreme/memory/mounted | 13777 KiB | 13777 KiB | -0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entities-relevance-sweep.extreme/plain/burst | 28.63 ms | 42.61 ms | +24.9% |
| entities-relevance-sweep.extreme/plain/cold | 6.73 ms | 20.63 ms | +21.9% |
| entities-relevance-sweep.extreme/plain/settle | 1.6 µs | 1.8 µs | +20.0% |
| entities-relevance-sweep.extreme/plain/steady | 22.30 ms | 35.30 ms | -1.2% |
| entities-relevance-sweep.extreme/plain/teardown | 2.47 ms | 3.27 ms | +52.9% |
| entities-relevance-sweep.large/compose/burst | 48.39 ms | 58.02 ms | -11.6% |
| entities-relevance-sweep.large/compose/cold | 13.42 ms | 24.03 ms | +29.8% |
| entities-relevance-sweep.large/compose/counts | 144.36 ms | 144.36 ms | -2.7% |
| entities-relevance-sweep.large/compose/settle | 2.0 µs | 2.2 µs | -7.3% |
| entities-relevance-sweep.large/compose/steady | 45.83 ms | 70.64 ms | -6.2% |
| entities-relevance-sweep.large/compose/teardown | 3.54 ms | 3.80 ms | -5.1% |
| entities-relevance-sweep.large/memory/mounted | 5523 KiB | 5523 KiB | -0.2% |
| entities-relevance-sweep.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.large/plain/burst | 12.12 ms | 21.59 ms | +4.2% |
| entities-relevance-sweep.large/plain/cold | 3.68 ms | 11.41 ms | +12.4% |
| entities-relevance-sweep.large/plain/settle | 1.5 µs | 2.0 µs | -12.1% |
| entities-relevance-sweep.large/plain/steady | 10.86 ms | 14.37 ms | -16.5% |
| entities-relevance-sweep.large/plain/teardown | 1.34 ms | 1.39 ms | +25.5% |
| entities-relevance-sweep.medium/compose/burst | 19.67 ms | 25.43 ms | +26.1% |
| entities-relevance-sweep.medium/compose/cold | 4.63 ms | 9.63 ms | +19.3% |
| entities-relevance-sweep.medium/compose/counts | 56.74 ms | 56.74 ms | +5.5% |
| entities-relevance-sweep.medium/compose/settle | 1.7 µs | 2.2 µs | +40.7% |
| entities-relevance-sweep.medium/compose/steady | 18.04 ms | 21.05 ms | +24.0% |
| entities-relevance-sweep.medium/compose/teardown | 1.30 ms | 1.61 ms | +47.1% |
| entities-relevance-sweep.medium/memory/mounted | 2765 KiB | 2765 KiB | +0.0% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.medium/plain/burst | 3.99 ms | 8.55 ms | +27.3% |
| entities-relevance-sweep.medium/plain/cold | 2.23 ms | 7.16 ms | +115.6% |
| entities-relevance-sweep.medium/plain/settle | 1.1 µs | 1.5 µs | -4.2% |
| entities-relevance-sweep.medium/plain/steady | 4.41 ms | 6.52 ms | +44.4% |
| entities-relevance-sweep.medium/plain/teardown | 466.2 µs | 629.2 µs | +65.1% |
| entity-labels-sparse.extreme/compose/burst | 55.44 ms | 66.24 ms | +160.5% |
| entity-labels-sparse.extreme/compose/cold | 25.94 ms | 37.97 ms | +85.0% |
| entity-labels-sparse.extreme/compose/counts | 139.12 ms | 139.12 ms | +100.6% |
| entity-labels-sparse.extreme/compose/settle | 3.5 µs | 4.4 µs | +168.5% |
| entity-labels-sparse.extreme/compose/steady | 5.64 ms | 6.10 ms | +133.0% |
| entity-labels-sparse.extreme/compose/teardown | 16.98 ms | 17.33 ms | +80.5% |
| entity-labels-sparse.extreme/memory/mounted | 12708 KiB | 12708 KiB | -0.1% |
| entity-labels-sparse.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| entity-labels-sparse.extreme/plain/burst | 9.71 ms | 22.03 ms | +66.1% |
| entity-labels-sparse.extreme/plain/cold | 10.83 ms | 19.06 ms | +99.2% |
| entity-labels-sparse.extreme/plain/settle | 2.8 µs | 4.0 µs | +136.2% |
| entity-labels-sparse.extreme/plain/steady | 1.16 ms | 1.32 ms | +62.6% |
| entity-labels-sparse.extreme/plain/teardown | 7.66 ms | 8.00 ms | +58.2% |
| entity-labels-sparse.large/compose/burst | 15.32 ms | 19.55 ms | +50.4% |
| entity-labels-sparse.large/compose/cold | 13.77 ms | 18.31 ms | +96.9% |
| entity-labels-sparse.large/compose/counts | 48.46 ms | 48.46 ms | +60.7% |
| entity-labels-sparse.large/compose/settle | 2.3 µs | 2.7 µs | +87.7% |
| entity-labels-sparse.large/compose/steady | 2.21 ms | 3.16 ms | +69.1% |
| entity-labels-sparse.large/compose/teardown | 5.13 ms | 6.02 ms | +55.3% |
| entity-labels-sparse.large/memory/mounted | 6594 KiB | 6594 KiB | +0.1% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.large/plain/burst | 3.87 ms | 7.10 ms | +43.7% |
| entity-labels-sparse.large/plain/cold | 5.35 ms | 10.21 ms | +92.8% |
| entity-labels-sparse.large/plain/settle | 2.1 µs | 2.5 µs | +88.5% |
| entity-labels-sparse.large/plain/steady | 487.4 µs | 588.7 µs | +42.2% |
| entity-labels-sparse.large/plain/teardown | 2.31 ms | 3.56 ms | +39.0% |
| entity-labels-sparse.medium/compose/burst | 4.72 ms | 6.38 ms | -25.7% |
| entity-labels-sparse.medium/compose/cold | 3.51 ms | 8.20 ms | -32.3% |
| entity-labels-sparse.medium/compose/counts | 15.83 ms | 15.83 ms | -41.3% |
| entity-labels-sparse.medium/compose/settle | 0.8 µs | 11.0 µs | -40.3% |
| entity-labels-sparse.medium/compose/steady | 719.7 µs | 902.2 µs | -26.4% |
| entity-labels-sparse.medium/compose/teardown | 1.18 ms | 1.32 ms | -24.1% |
| entity-labels-sparse.medium/memory/mounted | 2913 KiB | 2913 KiB | +0.0% |
| entity-labels-sparse.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.medium/plain/burst | 1.10 ms | 2.54 ms | -29.6% |
| entity-labels-sparse.medium/plain/cold | 1.11 ms | 2.77 ms | -54.2% |
| entity-labels-sparse.medium/plain/settle | 0.6 µs | 0.7 µs | -24.4% |
| entity-labels-sparse.medium/plain/steady | 173.0 µs | 191.8 µs | -24.1% |
| entity-labels-sparse.medium/plain/teardown | 428.3 µs | 557.3 µs | -18.0% |
| entity-labels.extreme/compose/burst | 26.70 ms | 32.96 ms | -4.5% |
| entity-labels.extreme/compose/cold | 25.18 ms | 30.37 ms | +28.1% |
| entity-labels.extreme/compose/counts | 107.14 ms | 107.14 ms | +23.7% |
| entity-labels.extreme/compose/settle | 1.5 µs | 1.9 µs | -13.9% |
| entity-labels.extreme/compose/steady | 18.49 ms | 22.68 ms | +27.7% |
| entity-labels.extreme/compose/teardown | 11.76 ms | 14.27 ms | +2.3% |
| entity-labels.extreme/memory/mounted | 13420 KiB | 13420 KiB | -0.1% |
| entity-labels.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entity-labels.extreme/plain/burst | 6.96 ms | 10.42 ms | +14.9% |
| entity-labels.extreme/plain/cold | 8.38 ms | 14.98 ms | +50.8% |
| entity-labels.extreme/plain/settle | 0.8 µs | 1.4 µs | -29.2% |
| entity-labels.extreme/plain/steady | 671.4 µs | 965.2 µs | -13.3% |
| entity-labels.extreme/plain/teardown | 5.10 ms | 5.48 ms | +1.6% |
| entity-labels.large/compose/burst | 17.93 ms | 25.04 ms | +65.6% |
| entity-labels.large/compose/cold | 12.61 ms | 19.19 ms | +33.6% |
| entity-labels.large/compose/counts | 72.68 ms | 72.68 ms | +73.3% |
| entity-labels.large/compose/settle | 2.4 µs | 5.1 µs | +105.6% |
| entity-labels.large/compose/steady | 11.54 ms | 12.61 ms | +72.4% |
| entity-labels.large/compose/teardown | 6.14 ms | 8.78 ms | +68.1% |
| entity-labels.large/memory/mounted | 6968 KiB | 6968 KiB | +0.1% |
| entity-labels.large/memory/teardown | 8 KiB | 8 KiB | — |
| entity-labels.large/plain/burst | 4.44 ms | 10.58 ms | +42.6% |
| entity-labels.large/plain/cold | 3.83 ms | 7.73 ms | +42.6% |
| entity-labels.large/plain/settle | 2.0 µs | 3.0 µs | +91.6% |
| entity-labels.large/plain/steady | 480.3 µs | 528.2 µs | +40.9% |
| entity-labels.large/plain/teardown | 2.25 ms | 3.02 ms | +31.5% |
| entity-labels.medium/compose/burst | 5.72 ms | 7.95 ms | +45.8% |
| entity-labels.medium/compose/cold | 4.75 ms | 7.04 ms | +33.2% |
| entity-labels.medium/compose/counts | 18.84 ms | 18.84 ms | +16.6% |
| entity-labels.medium/compose/settle | 1.0 µs | 2.0 µs | -3.2% |
| entity-labels.medium/compose/steady | 4.00 ms | 4.44 ms | +19.4% |
| entity-labels.medium/compose/teardown | 1.49 ms | 2.70 ms | +23.4% |
| entity-labels.medium/memory/mounted | 3088 KiB | 3088 KiB | -0.3% |
| entity-labels.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entity-labels.medium/plain/burst | 1.23 ms | 3.73 ms | +23.6% |
| entity-labels.medium/plain/cold | 1.44 ms | 2.65 ms | +22.3% |
| entity-labels.medium/plain/settle | 0.7 µs | 0.9 µs | -33.4% |
| entity-labels.medium/plain/steady | 179.5 µs | 204.8 µs | +11.4% |
| entity-labels.medium/plain/teardown | 450.4 µs | 543.8 µs | +10.0% |
| events/compose | 13.24 ms | 21.47 ms | +5.0% |
| events/memory/mounted | 0 KiB | 0 KiB | — |
| events/memory/teardown | 1 KiB | 1 KiB | — |
| events/plain | 11.10 ms | 13.10 ms | -4.4% |
| inspector.extreme/compose/burst | 9.54 ms | 11.48 ms | +17.1% |
| inspector.extreme/compose/cold | 22.25 ms | 29.97 ms | +12.4% |
| inspector.extreme/compose/counts | 42.26 ms | 42.26 ms | +15.7% |
| inspector.extreme/compose/settle | 1.8 µs | 2.4 µs | -15.7% |
| inspector.extreme/compose/steady | 256.2 µs | 340.4 µs | +3.9% |
| inspector.extreme/compose/teardown | 3.17 ms | 4.40 ms | +9.3% |
| inspector.extreme/memory/mounted | 18663 KiB | 18663 KiB | +0.0% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.extreme/plain/burst | 1.79 ms | 2.22 ms | +23.6% |
| inspector.extreme/plain/cold | 8.54 ms | 11.13 ms | -4.4% |
| inspector.extreme/plain/settle | 0.8 µs | 2.8 µs | -23.4% |
| inspector.extreme/plain/steady | 76.3 µs | 115.6 µs | -20.3% |
| inspector.extreme/plain/teardown | 5.94 ms | 6.61 ms | -3.6% |
| inspector.large/compose/burst | 2.62 ms | 3.11 ms | +9.3% |
| inspector.large/compose/cold | 5.63 ms | 9.12 ms | +19.3% |
| inspector.large/compose/counts | 15.24 ms | 15.24 ms | +37.4% |
| inspector.large/compose/settle | 1.1 µs | 1.3 µs | +3.6% |
| inspector.large/compose/steady | 155.0 µs | 175.0 µs | +9.4% |
| inspector.large/compose/teardown | 897.1 µs | 1.51 ms | +8.2% |
| inspector.large/memory/mounted | 6660 KiB | 6660 KiB | -0.0% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 500.3 µs | 603.8 µs | +7.8% |
| inspector.large/plain/cold | 2.46 ms | 3.37 ms | +9.9% |
| inspector.large/plain/settle | 0.5 µs | 0.5 µs | -6.2% |
| inspector.large/plain/steady | 54.8 µs | 63.9 µs | +5.8% |
| inspector.large/plain/teardown | 1.39 ms | 1.60 ms | +5.4% |
| inspector.medium/compose/burst | 1.18 ms | 1.27 ms | -23.3% |
| inspector.medium/compose/cold | 1.86 ms | 2.57 ms | -17.6% |
| inspector.medium/compose/counts | 3.92 ms | 3.92 ms | -18.6% |
| inspector.medium/compose/settle | 0.5 µs | 0.7 µs | -22.5% |
| inspector.medium/compose/steady | 161.9 µs | 197.5 µs | -23.4% |
| inspector.medium/compose/teardown | 322.9 µs | 396.3 µs | -30.5% |
| inspector.medium/memory/mounted | 1923 KiB | 1923 KiB | -0.1% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 182.5 µs | 224.0 µs | -25.9% |
| inspector.medium/plain/cold | 1.09 ms | 1.82 ms | +17.9% |
| inspector.medium/plain/settle | 0.3 µs | 0.5 µs | -30.7% |
| inspector.medium/plain/steady | 46.9 µs | 51.2 µs | -23.1% |
| inspector.medium/plain/teardown | 300.2 µs | 359.0 µs | -9.1% |
| keyed-append/compose | 931.1 µs | 2.25 ms | +27.3% |
| keyed-append/memory/mounted | 2313 KiB | 2313 KiB | -0.3% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-append/plain | 1.39 ms | 1.58 ms | +14.1% |
| keyed-insert/compose | 1.28 ms | 1.57 ms | -28.5% |
| keyed-insert/memory/mounted | 2313 KiB | 2313 KiB | +0.0% |
| keyed-insert/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-insert/plain | 952.3 µs | 1.19 ms | -34.3% |
| keyed-prepend/compose | 4.75 ms | 4.87 ms | +37.5% |
| keyed-prepend/memory/mounted | 2313 KiB | 2313 KiB | -0.3% |
| keyed-prepend/memory/teardown | 8 KiB | 8 KiB | — |
| keyed-prepend/plain | 1.90 ms | 2.04 ms | +5.2% |
| keyed-remove/compose | 1.66 ms | 2.05 ms | +10.2% |
| keyed-remove/memory/mounted | 2309 KiB | 2309 KiB | -0.3% |
| keyed-remove/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-remove/plain | 1.22 ms | 1.39 ms | +8.7% |
| keyed-replace/compose | 59.26 ms | 66.43 ms | +83.5% |
| keyed-replace/memory/mounted | 2380 KiB | 2380 KiB | -0.0% |
| keyed-replace/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| keyed-replace/plain | 32.53 ms | 34.99 ms | +77.7% |
| keyed-reverse/compose | 1.68 ms | 1.74 ms | -15.2% |
| keyed-reverse/memory/mounted | 2317 KiB | 2317 KiB | -0.3% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 839.3 µs | 906.9 µs | -22.9% |
| keyed-rotate/compose | 2.83 ms | 3.24 ms | +53.0% |
| keyed-rotate/memory/mounted | 2332 KiB | 2332 KiB | +0.3% |
| keyed-rotate/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-rotate/plain | 1.07 ms | 1.19 ms | +10.1% |
| keyed-shuffle/compose | 2.80 ms | 2.93 ms | -20.7% |
| keyed-shuffle/memory/mounted | 2324 KiB | 2324 KiB | -0.0% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.16 ms | 1.23 ms | -24.2% |
| mount-cycles/compose | 23.93 ms | 27.76 ms | +63.1% |
| mount-cycles/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| mount-cycles/plain | 15.53 ms | 25.27 ms | +43.8% |
| mount-dispose/compose | 6.59 ms | 7.57 ms | -1.1% |
| mount-dispose/memory/mounted | 0 KiB | 0 KiB | — |
| mount-dispose/memory/teardown | 1 KiB | 1 KiB | — |
| mount-dispose/plain | 5.76 ms | 8.24 ms | +8.0% |
| ordered-window-scroll/compose | 180.5 µs | 190.1 µs | +9.5% |
| ordered-window-scroll/memory/mounted | 1189 KiB | 1189 KiB | +0.0% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/compose | 7.15 ms | 8.52 ms | -40.0% |
| projection-keyed-append-500/memory/mounted | 3418 KiB | 3418 KiB | +0.2% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/plain | 1.86 ms | 2.79 ms | -20.3% |
| projection-observe-100/compose | 962.9 µs | 1.35 ms | +11.2% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 1.28 ms | 1.38 ms | +42.9% |
| projection-selection-500/memory/mounted | 4397 KiB | 4397 KiB | +0.0% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-selection-500/plain | 145.4 µs | 161.9 µs | +15.7% |
| scene-2d.extreme/compose/burst | 23.63 ms | 31.99 ms | +31.0% |
| scene-2d.extreme/compose/cold | 10.48 ms | 14.70 ms | +3.9% |
| scene-2d.extreme/compose/counts | 176.23 ms | 176.23 ms | +12.1% |
| scene-2d.extreme/compose/settle | 2.1 µs | 2.8 µs | +22.6% |
| scene-2d.extreme/compose/steady | 76.05 ms | 87.99 ms | +26.8% |
| scene-2d.extreme/compose/teardown | 1.16 ms | 1.67 ms | +21.0% |
| scene-2d.extreme/memory/mounted | 10271 KiB | 10271 KiB | +0.1% |
| scene-2d.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| scene-2d.extreme/plain/burst | 7.17 ms | 18.76 ms | +24.3% |
| scene-2d.extreme/plain/cold | 1.37 ms | 6.26 ms | +16.2% |
| scene-2d.extreme/plain/settle | 1.9 µs | 2.7 µs | +20.0% |
| scene-2d.extreme/plain/steady | 41.60 ms | 47.01 ms | +25.9% |
| scene-2d.extreme/plain/teardown | 544.6 µs | 686.3 µs | +10.3% |
| scene-2d.large/compose/burst | 23.73 ms | 28.40 ms | +46.8% |
| scene-2d.large/compose/cold | 4.13 ms | 6.80 ms | +4.2% |
| scene-2d.large/compose/counts | 143.99 ms | 143.99 ms | +18.5% |
| scene-2d.large/compose/settle | 1.4 µs | 2.0 µs | +27.6% |
| scene-2d.large/compose/steady | 67.82 ms | 72.16 ms | +13.1% |
| scene-2d.large/compose/teardown | 857.1 µs | 976.6 µs | +29.0% |
| scene-2d.large/memory/mounted | 4286 KiB | 4286 KiB | -0.2% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.large/plain/burst | 6.91 ms | 10.16 ms | +20.7% |
| scene-2d.large/plain/cold | 1.23 ms | 3.99 ms | +38.1% |
| scene-2d.large/plain/settle | 1.3 µs | 1.5 µs | +10.7% |
| scene-2d.large/plain/steady | 37.50 ms | 39.20 ms | +10.3% |
| scene-2d.large/plain/teardown | 466.6 µs | 662.1 µs | +41.5% |
| scene-2d.medium/compose/burst | 18.25 ms | 26.61 ms | +5.9% |
| scene-2d.medium/compose/cold | 3.04 ms | 4.84 ms | +18.2% |
| scene-2d.medium/compose/counts | 126.01 ms | 126.01 ms | +26.2% |
| scene-2d.medium/compose/settle | 1.3 µs | 2.4 µs | -18.3% |
| scene-2d.medium/compose/steady | 55.32 ms | 58.88 ms | +29.0% |
| scene-2d.medium/compose/teardown | 778.2 µs | 1.45 ms | +10.9% |
| scene-2d.medium/memory/mounted | 2364 KiB | 2364 KiB | +0.0% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 4.66 ms | 6.64 ms | +7.0% |
| scene-2d.medium/plain/cold | 1.87 ms | 2.32 ms | +19.4% |
| scene-2d.medium/plain/settle | 1.3 µs | 1.7 µs | -2.2% |
| scene-2d.medium/plain/steady | 32.52 ms | 36.46 ms | +24.5% |
| scene-2d.medium/plain/teardown | 377.1 µs | 512.2 µs | -5.4% |
| scene-3d/compose | 8.65 ms | 9.67 ms | +54.4% |
| scene-3d/memory/mounted | 1357 KiB | 1357 KiB | -0.1% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-3d/plain | 3.37 ms | 5.29 ms | +40.3% |
| session-cycle.extreme/compose/burst | 111.29 ms | 156.70 ms | +12.8% |
| session-cycle.extreme/compose/cold | 4.1 µs | 7.1 µs | +23.5% |
| session-cycle.extreme/compose/counts | 298.27 ms | 298.27 ms | +4.4% |
| session-cycle.extreme/compose/settle | 2.2 µs | 2.7 µs | +15.9% |
| session-cycle.extreme/compose/steady | 181.38 ms | 242.12 ms | +44.0% |
| session-cycle.extreme/compose/teardown | 2.3 µs | 7.1 µs | +35.5% |
| session-cycle.extreme/memory/mounted | 10 KiB | 10 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| session-cycle.extreme/plain/burst | 129.28 ms | 164.28 ms | +29.1% |
| session-cycle.extreme/plain/cold | 4.6 µs | 6.8 µs | +20.8% |
| session-cycle.extreme/plain/settle | 2.8 µs | 3.4 µs | +41.2% |
| session-cycle.extreme/plain/steady | 193.90 ms | 240.09 ms | +26.8% |
| session-cycle.extreme/plain/teardown | 2.4 µs | 3.0 µs | +12.9% |
| session-cycle.large/compose/burst | 35.37 ms | 76.44 ms | +24.1% |
| session-cycle.large/compose/cold | 4.1 µs | 9.5 µs | +53.4% |
| session-cycle.large/compose/counts | 108.50 ms | 108.50 ms | +23.9% |
| session-cycle.large/compose/settle | 1.8 µs | 2.7 µs | +30.1% |
| session-cycle.large/compose/steady | 69.08 ms | 125.55 ms | +36.7% |
| session-cycle.large/compose/teardown | 1.8 µs | 3.0 µs | +46.2% |
| session-cycle.large/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 39.41 ms | 46.73 ms | +26.4% |
| session-cycle.large/plain/cold | 4.6 µs | 5.6 µs | +68.6% |
| session-cycle.large/plain/settle | 2.6 µs | 3.0 µs | +87.9% |
| session-cycle.large/plain/steady | 58.11 ms | 79.00 ms | +13.1% |
| session-cycle.large/plain/teardown | 2.3 µs | 2.7 µs | +68.3% |
| session-cycle.medium/compose/burst | 11.10 ms | 13.66 ms | +14.7% |
| session-cycle.medium/compose/cold | 2.2 µs | 3.0 µs | +13.5% |
| session-cycle.medium/compose/counts | 35.39 ms | 35.39 ms | +39.8% |
| session-cycle.medium/compose/settle | 1.0 µs | 1.7 µs | +2.6% |
| session-cycle.medium/compose/steady | 14.26 ms | 23.18 ms | +24.3% |
| session-cycle.medium/compose/teardown | 1.0 µs | 1.5 µs | +4.1% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.medium/plain/burst | 8.62 ms | 10.29 ms | +32.0% |
| session-cycle.medium/plain/cold | 2.1 µs | 3.4 µs | +9.2% |
| session-cycle.medium/plain/settle | 1.0 µs | 1.2 µs | -11.6% |
| session-cycle.medium/plain/steady | 10.51 ms | 17.75 ms | -9.9% |
| session-cycle.medium/plain/teardown | 0.9 µs | 1.0 µs | +0.3% |
| spatial-scene.extreme/compose/burst | 153.03 ms | 167.80 ms | +105.5% |
| spatial-scene.extreme/compose/cold | 11.52 ms | 26.66 ms | +86.8% |
| spatial-scene.extreme/compose/counts | 246.32 ms | 246.32 ms | +79.0% |
| spatial-scene.extreme/compose/settle | 2.8 µs | 5.0 µs | +150.6% |
| spatial-scene.extreme/compose/steady | 47.62 ms | 53.27 ms | +32.4% |
| spatial-scene.extreme/compose/teardown | 6.13 ms | 7.97 ms | +133.7% |
| spatial-scene.extreme/memory/mounted | 5860 KiB | 5860 KiB | -13.9% |
| spatial-scene.extreme/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| spatial-scene.extreme/plain/burst | 67.50 ms | 74.62 ms | +113.0% |
| spatial-scene.extreme/plain/cold | 3.34 ms | 9.06 ms | +78.3% |
| spatial-scene.extreme/plain/settle | 3.5 µs | 4.2 µs | +175.9% |
| spatial-scene.extreme/plain/steady | 66.60 ms | 78.39 ms | +20.2% |
| spatial-scene.extreme/plain/teardown | 2.46 ms | 2.73 ms | +129.8% |
| spatial-scene.large/compose/burst | 27.22 ms | 30.31 ms | +26.2% |
| spatial-scene.large/compose/cold | 3.47 ms | 4.01 ms | +21.0% |
| spatial-scene.large/compose/counts | 51.81 ms | 51.81 ms | +14.4% |
| spatial-scene.large/compose/settle | 1.1 µs | 1.3 µs | +6.5% |
| spatial-scene.large/compose/steady | 14.83 ms | 15.32 ms | +12.0% |
| spatial-scene.large/compose/teardown | 684.3 µs | 841.5 µs | +11.7% |
| spatial-scene.large/memory/mounted | 1858 KiB | 1858 KiB | +0.1% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | — |
| spatial-scene.large/plain/burst | 9.41 ms | 11.71 ms | +4.9% |
| spatial-scene.large/plain/cold | 1.31 ms | 1.46 ms | +100.0% |
| spatial-scene.large/plain/settle | 1.2 µs | 1.2 µs | +3.3% |
| spatial-scene.large/plain/steady | 18.88 ms | 19.53 ms | +14.6% |
| spatial-scene.large/plain/teardown | 244.8 µs | 346.9 µs | +11.0% |
| spatial-scene.medium/compose/burst | 5.72 ms | 7.44 ms | -33.1% |
| spatial-scene.medium/compose/cold | 627.6 µs | 1.26 ms | -31.4% |
| spatial-scene.medium/compose/counts | 19.88 ms | 19.88 ms | -16.6% |
| spatial-scene.medium/compose/settle | 0.5 µs | 0.7 µs | -43.6% |
| spatial-scene.medium/compose/steady | 5.12 ms | 6.01 ms | -27.5% |
| spatial-scene.medium/compose/teardown | 157.6 µs | 203.7 µs | -31.1% |
| spatial-scene.medium/memory/mounted | 742 KiB | 742 KiB | -0.1% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.medium/plain/burst | 2.25 ms | 3.98 ms | -30.0% |
| spatial-scene.medium/plain/cold | 203.6 µs | 463.1 µs | -29.9% |
| spatial-scene.medium/plain/settle | 0.5 µs | 0.6 µs | -56.8% |
| spatial-scene.medium/plain/steady | 5.91 ms | 8.32 ms | -20.8% |
| spatial-scene.medium/plain/teardown | 56.2 µs | 67.5 µs | -34.0% |
| status-panel/compose | 451.9 µs | 462.2 µs | +77.0% |
| status-panel/memory/mounted | 50 KiB | 50 KiB | +19.0% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 85.8 µs | 249.9 µs | -33.4% |
| unwind/compose | 3.77 ms | 4.95 ms | +7.1% |
| unwind/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| unwind/memory/teardown | 0 KiB | 0 KiB | — |
| unwind/plain | 2.84 ms | 3.89 ms | +51.8% |
| update-batched/compose | 2.57 ms | 2.62 ms | +37.7% |
| update-batched/memory/mounted | 2061 KiB | 2061 KiB | +0.3% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 666.8 µs | 684.2 µs | +13.1% |
| update-fanout/compose | 1.34 ms | 1.36 ms | -28.9% |
| update-fanout/memory/mounted | 1966 KiB | 1966 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 689.1 µs | 705.6 µs | -32.5% |
| update-leaf/compose | 43.4 µs | 48.5 µs | +3.8% |
| update-leaf/memory/mounted | 3026 KiB | 3026 KiB | +0.0% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | — |
| update-leaf/plain | 17.4 µs | 18.9 µs | -8.1% |
| update-repeated/compose | 210.2 µs | 222.8 µs | +24.4% |
| update-repeated/memory/mounted | 9 KiB | 9 KiB | -43.8% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | — |
| update-repeated/plain | 32.9 µs | 41.5 µs | +15.9% |
| virtual-filtered-list.extreme/compose/burst | 706.62 ms | 762.80 ms | -10.6% |
| virtual-filtered-list.extreme/compose/cold | 428.29 ms | 449.78 ms | -11.8% |
| virtual-filtered-list.extreme/compose/counts | 1259.40 ms | 1259.40 ms | +0.8% |
| virtual-filtered-list.extreme/compose/settle | 2.6 µs | 2.9 µs | +14.3% |
| virtual-filtered-list.extreme/compose/steady | 9.29 ms | 17.87 ms | -30.7% |
| virtual-filtered-list.extreme/compose/teardown | 510.6 µs | 568.1 µs | -17.7% |
| virtual-filtered-list.extreme/memory/mounted | 29084 KiB | 29084 KiB | -0.4% |
| virtual-filtered-list.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| virtual-filtered-list.extreme/plain/burst | 676.08 ms | 748.62 ms | -6.6% |
| virtual-filtered-list.extreme/plain/cold | 413.00 ms | 453.79 ms | -9.9% |
| virtual-filtered-list.extreme/plain/settle | 2.8 µs | 3.3 µs | +23.7% |
| virtual-filtered-list.extreme/plain/steady | 7.99 ms | 12.73 ms | -20.2% |
| virtual-filtered-list.extreme/plain/teardown | 152.8 µs | 246.2 µs | -13.4% |
| virtual-filtered-list.large/compose/burst | 125.85 ms | 130.46 ms | +7.9% |
| virtual-filtered-list.large/compose/cold | 73.64 ms | 80.01 ms | +9.9% |
| virtual-filtered-list.large/compose/counts | 224.52 ms | 224.52 ms | +12.5% |
| virtual-filtered-list.large/compose/settle | 2.3 µs | 2.9 µs | -25.3% |
| virtual-filtered-list.large/compose/steady | 12.27 ms | 17.57 ms | +13.5% |
| virtual-filtered-list.large/compose/teardown | 396.3 µs | 466.2 µs | +7.7% |
| virtual-filtered-list.large/memory/mounted | 6532 KiB | 6532 KiB | +0.1% |
| virtual-filtered-list.large/memory/teardown | 9 KiB | 9 KiB | — |
| virtual-filtered-list.large/plain/burst | 111.98 ms | 115.91 ms | +6.7% |
| virtual-filtered-list.large/plain/cold | 69.39 ms | 75.15 ms | +6.2% |
| virtual-filtered-list.large/plain/settle | 2.3 µs | 3.0 µs | -20.6% |
| virtual-filtered-list.large/plain/steady | 7.02 ms | 9.56 ms | -5.3% |
| virtual-filtered-list.large/plain/teardown | 104.7 µs | 229.0 µs | -0.5% |
| virtual-filtered-list.medium/compose/burst | 18.72 ms | 21.42 ms | +11.4% |
| virtual-filtered-list.medium/compose/cold | 8.87 ms | 10.37 ms | +9.7% |
| virtual-filtered-list.medium/compose/counts | 42.24 ms | 42.24 ms | +15.5% |
| virtual-filtered-list.medium/compose/settle | 1.1 µs | 1.2 µs | +15.0% |
| virtual-filtered-list.medium/compose/steady | 7.73 ms | 11.31 ms | +6.6% |
| virtual-filtered-list.medium/compose/teardown | 171.2 µs | 191.7 µs | +11.7% |
| virtual-filtered-list.medium/memory/mounted | 1657 KiB | 1657 KiB | +0.0% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| virtual-filtered-list.medium/plain/burst | 14.02 ms | 15.04 ms | +8.7% |
| virtual-filtered-list.medium/plain/cold | 8.36 ms | 8.54 ms | +15.2% |
| virtual-filtered-list.medium/plain/settle | 1.2 µs | 1.7 µs | +8.1% |
| virtual-filtered-list.medium/plain/steady | 4.58 ms | 5.18 ms | +32.3% |
| virtual-filtered-list.medium/plain/teardown | 53.8 µs | 65.0 µs | +25.6% |

## Trends over the last 21 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 21
    line [7066.0, 5543.7, 7237.4, 5686.9, 7152.5, 3484.8, 3623.8, 7288.6, 7312.5, 3405.7, 4879.3, 3030.2, 4520.9, 4818.0, 4909.4, 6441.8, 3580.1, 4832.3, 6451.9, 6632.8, 5170.0]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [7973.4, 4469.2, 6372.6, 8329.1, 6486.0, 7140.4, 6879.3, 8330.4, 6229.4, 6159.7, 7299.4, 6932.4, 5603.2, 4757.5, 5652.4, 7316.7, 6950.9, 7078.3, 5857.2, 6326.7, 7232.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [10165.4, 9216.8, 9665.2, 9978.1, 9734.6, 9109.4, 10469.8, 10980.6, 7642.6, 9638.2, 10086.9, 10948.7, 9266.0, 7405.4, 8228.4, 11214.5, 11618.6, 10698.1, 9567.1, 10197.8, 11315.5]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [82802.3, 50581.5, 69828.4, 88769.8, 70657.9, 64308.9, 79705.4, 78322.2, 54706.9, 59019.2, 76029.7, 76426.4, 59193.3, 43164.3, 59333.4, 77160.2, 71811.6, 72932.4, 61667.8, 58790.7, 85851.5]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.0, 1.4, 0.9, 1.2, 1.1, 1.3, 1.6, 1.6, 0.9, 1.5, 1.1, 1.1, 0.9, 0.8, 1.0, 1.3, 0.9, 1.3, 1.2, 1.5, 1.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [35005.4, 18632.4, 27080.2, 35193.8, 27318.4, 24105.6, 28744.7, 31755.8, 20169.2, 21301.7, 29529.4, 29696.7, 22711.6, 15787.1, 22445.8, 30102.1, 29048.4, 28875.8, 23370.7, 23108.6, 30701.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [2433.2, 2448.0, 2047.5, 2462.7, 2150.5, 2393.6, 2758.1, 2739.7, 1760.2, 3042.2, 2831.8, 2898.6, 2376.3, 1699.6, 2059.7, 2899.2, 2511.1, 2824.1, 2485.5, 2590.5, 2640.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [3977.2, 3224.9, 4140.0, 3890.5, 2308.2, 2269.8, 4187.7, 2265.4, 2026.8, 3371.0, 3083.3, 3511.6, 3373.3, 1799.4, 1634.8, 1637.4, 2029.6, 2831.8, 3594.0, 2036.2, 3027.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [5290.3, 4827.2, 5663.1, 4686.6, 3446.3, 3731.8, 6016.0, 3428.9, 4091.0, 5475.6, 4533.6, 5401.1, 5838.4, 4345.4, 3851.2, 2810.0, 4481.2, 4843.3, 6117.2, 3326.8, 5566.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [67246.0, 49519.1, 68492.1, 64174.5, 36431.4, 35580.6, 68019.4, 35376.9, 34327.6, 55568.9, 46489.8, 56869.6, 53797.4, 28888.2, 26536.9, 26568.8, 31930.0, 44724.1, 53978.5, 31421.7, 46449.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.2, 1.5, 1.3, 0.9, 0.7, 0.7, 1.3, 0.7, 1.1, 0.8, 1.3, 0.9, 0.8, 0.8, 0.6, 0.4, 0.9, 0.9, 1.2, 0.6, 1.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [27760.5, 21861.1, 28776.1, 27735.8, 14259.9, 14446.6, 28754.7, 14089.8, 13998.7, 23383.4, 18807.2, 23550.4, 23443.5, 11555.1, 10613.3, 10580.7, 13244.5, 18413.0, 23878.0, 13316.2, 19754.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1322.6, 1369.8, 1473.6, 1235.4, 817.3, 866.7, 1479.5, 816.2, 1057.9, 1306.4, 1343.5, 1258.7, 1327.0, 915.6, 724.4, 513.9, 884.9, 1254.9, 1310.8, 740.4, 1492.9]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [1323.9, 1003.8, 1015.7, 1393.3, 1350.3, 663.5, 1496.1, 1304.8, 583.7, 912.8, 692.9, 1180.8, 954.6, 918.7, 923.9, 1205.8, 937.5, 1079.8, 1274.0, 769.8, 573.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [1476.2, 1252.8, 1534.1, 2020.1, 1494.5, 1206.9, 2420.5, 2074.1, 886.5, 1377.3, 1260.3, 1548.4, 1310.3, 1559.3, 1452.6, 2042.1, 1186.8, 1582.9, 1847.6, 1134.1, 684.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [23867.1, 19387.9, 19009.4, 26417.7, 23918.7, 12748.6, 26916.9, 24160.5, 10928.9, 16150.7, 12673.4, 21336.0, 17285.9, 17084.4, 16780.7, 21531.8, 16831.9, 18561.1, 21570.6, 13060.6, 9773.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [0.6, 0.5, 0.7, 0.6, 0.6, 1.0, 1.3, 0.6, 0.3, 0.4, 0.5, 0.6, 0.5, 0.5, 0.5, 1.1, 0.4, 1.2, 1.1, 0.5, 0.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [10761.6, 7884.6, 7858.6, 11580.8, 10732.4, 5078.4, 11322.6, 10123.0, 4625.6, 7114.1, 5468.8, 9185.9, 7404.2, 6769.3, 7067.3, 9199.8, 7000.5, 7908.3, 9371.3, 6048.8, 4624.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [324.9, 265.1, 360.2, 330.2, 364.1, 396.5, 534.4, 350.3, 158.1, 292.6, 249.7, 402.4, 293.9, 383.4, 297.3, 472.8, 270.3, 509.4, 449.1, 235.0, 155.8]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 21
    line [4364.7, 4110.5, 2967.2, 3933.9, 3387.8, 3169.4, 4238.1, 4218.3, 2927.1, 4575.1, 3870.4, 4406.4, 2975.3, 2717.4, 3633.7, 6116.9, 4914.2, 4227.6, 4132.3, 4164.5, 4766.5]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 21
    line [711.2, 800.6, 607.6, 477.6, 634.0, 457.8, 621.1, 811.6, 497.8, 941.4, 525.1, 737.6, 749.7, 478.6, 636.1, 878.1, 1046.3, 756.2, 757.7, 829.4, 841.0]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 21
    line [7902.9, 7477.1, 6241.6, 4790.8, 8023.0, 6598.3, 9040.4, 7437.3, 4953.3, 6517.2, 4541.1, 6945.9, 5399.9, 3821.7, 7246.8, 6893.3, 4284.0, 6860.6, 6386.0, 4718.0, 6893.3]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 21
    line [78609.4, 92594.9, 68205.5, 61162.9, 102717.0, 87404.5, 91485.7, 91059.4, 131095.9, 74715.1, 85980.0, 102604.8, 80084.9, 87715.2, 82946.7, 94781.9, 64478.4, 75623.4, 87001.7, 62379.2, 84379.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [1000995.4, 649605.7, 827609.5, 817730.1, 850748.3, 730330.8, 1006206.3, 863790.3, 496669.0, 664190.3, 585446.5, 801677.1, 664231.5, 709020.2, 795990.7, 1095690.5, 741054.3, 810888.5, 971627.2, 595876.5, 493805.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [577895.2, 378612.6, 488248.8, 479347.6, 508048.6, 418796.0, 600244.5, 498627.7, 287286.3, 388384.7, 346331.7, 474944.2, 382170.7, 429271.3, 450851.2, 627432.7, 423091.7, 471417.6, 572848.9, 357844.5, 288588.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [1654603.7, 1079198.6, 1175097.4, 1250668.3, 1290869.1, 1104561.5, 1623849.3, 1385645.8, 752095.0, 1054811.5, 949367.2, 1474817.8, 1087619.7, 1144375.4, 1284696.9, 1860565.1, 1180348.4, 1404689.7, 1597440.2, 966894.5, 844449.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.4, 2.3, 2.1, 2.5, 2.7, 3.0, 3.0, 2.5, 2.7, 2.6, 2.7, 2.2, 2.5, 2.6, 2.8, 3.3, 2.6, 3.0, 2.6, 2.2, 2.4]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [15779.8, 10502.8, 11138.1, 14441.3, 14435.6, 10156.8, 16873.6, 12384.1, 7534.5, 10284.8, 9683.8, 15798.5, 10986.2, 12573.5, 11819.9, 15541.9, 11124.2, 13712.4, 18964.8, 10300.8, 8006.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1548.2, 1027.8, 1454.5, 1218.9, 1300.6, 1440.2, 1619.3, 1460.3, 1087.3, 1260.3, 1406.6, 1341.9, 1168.2, 1397.5, 1281.5, 2286.4, 1263.8, 1383.1, 1752.2, 1313.9, 949.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [154890.4, 128444.6, 160634.8, 131127.1, 92747.6, 91644.8, 150861.9, 91641.3, 84596.1, 144030.1, 136576.3, 136945.2, 138381.3, 101050.3, 76538.1, 78423.9, 94080.6, 107263.5, 137462.1, 89760.1, 133440.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [85427.7, 67633.1, 88323.0, 75304.4, 50982.4, 50983.5, 83011.5, 49678.4, 47062.6, 80143.0, 74900.2, 74234.8, 74816.6, 55716.9, 42455.4, 43252.7, 52462.6, 58418.8, 75640.7, 48318.2, 73015.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [239021.5, 215132.1, 252864.3, 233980.3, 154574.8, 158490.5, 250197.2, 158639.7, 150780.2, 257030.4, 223840.8, 247812.7, 233823.0, 162848.5, 129558.1, 130390.0, 162455.5, 190895.4, 233821.9, 152309.5, 231315.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.3, 2.6, 2.3, 2.1, 1.4, 1.6, 2.7, 1.7, 2.4, 2.0, 2.2, 1.8, 2.3, 2.6, 0.9, 1.5, 2.2, 2.1, 1.9, 1.2, 2.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [12579.7, 10061.1, 11578.2, 12301.5, 7189.3, 7072.1, 13078.8, 7286.1, 8542.8, 14898.8, 10792.1, 10659.8, 13209.3, 8143.1, 5972.7, 6254.4, 8957.9, 11005.2, 13092.5, 7296.7, 11519.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [645.5, 560.0, 667.9, 524.8, 426.5, 419.8, 613.6, 410.5, 464.3, 845.2, 630.6, 632.8, 613.9, 623.2, 336.1, 350.5, 520.5, 493.1, 623.8, 410.7, 642.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [60973.5, 38031.4, 52376.8, 60401.2, 49832.6, 51735.6, 51377.2, 64480.3, 47159.2, 59648.2, 63684.6, 61769.4, 50365.3, 43601.4, 49068.8, 65437.9, 61096.0, 62638.0, 55305.8, 58439.5, 65547.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [34661.7, 22286.8, 27784.8, 34773.5, 27032.4, 29645.8, 28088.5, 35243.5, 26727.3, 31523.0, 36306.9, 34267.7, 26608.2, 23599.5, 27932.4, 35447.6, 34111.1, 35738.8, 27606.7, 31447.5, 34323.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [118514.1, 79511.4, 99478.7, 120244.3, 95518.8, 104134.2, 99447.2, 122512.0, 91866.3, 112032.9, 124678.4, 122370.3, 96140.5, 84381.9, 97453.7, 128460.3, 116039.2, 123950.4, 98486.6, 111341.9, 122176.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.2, 1.7, 2.0, 1.8, 1.8, 1.5, 2.1, 2.5, 1.5, 2.6, 1.8, 2.0, 1.5, 1.6, 1.9, 2.3, 1.0, 2.2, 2.3, 2.4, 1.9]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [11085.7, 7253.2, 10012.1, 11555.7, 9325.5, 10390.8, 7993.0, 9654.1, 7561.5, 11748.5, 11103.9, 12967.1, 8595.3, 8018.2, 10425.3, 14074.3, 12224.5, 13016.5, 10052.6, 12614.3, 13940.9]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [321.2, 197.5, 272.8, 300.0, 260.6, 266.7, 269.6, 338.1, 239.2, 339.3, 373.9, 357.6, 296.1, 266.1, 278.9, 372.8, 350.3, 365.0, 329.3, 320.6, 412.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [14803.3, 14614.1, 16726.1, 12786.5, 14954.0, 7729.6, 9887.6, 18166.3, 13927.8, 10033.3, 10825.9, 8050.7, 12938.5, 12930.8, 13696.2, 18255.4, 9434.0, 12632.7, 16091.5, 18753.6, 14350.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [494.7, 460.2, 556.3, 438.8, 498.1, 270.4, 358.7, 599.3, 465.1, 365.3, 382.7, 263.7, 475.7, 468.2, 450.8, 614.0, 366.1, 478.4, 551.9, 587.9, 480.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [24076.5, 20102.2, 26337.7, 16857.9, 22473.3, 10541.9, 16705.9, 26453.9, 22277.5, 15187.6, 17648.6, 11872.8, 21169.9, 20103.7, 19664.1, 22438.8, 14865.1, 24196.0, 24826.7, 27434.9, 20183.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [0.9, 1.4, 1.4, 1.0, 1.0, 0.5, 1.1, 2.0, 0.8, 1.0, 0.8, 0.5, 1.1, 1.2, 0.8, 1.7, 1.0, 1.2, 1.6, 1.4, 1.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [898.5, 738.2, 915.4, 728.4, 913.1, 480.5, 561.5, 918.3, 903.7, 622.2, 809.9, 557.0, 831.3, 872.3, 916.6, 1124.5, 620.7, 803.6, 993.4, 1050.2, 844.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [505.0, 483.9, 570.6, 456.2, 552.6, 282.2, 430.2, 689.1, 504.1, 384.3, 435.5, 309.0, 509.8, 501.0, 456.4, 639.2, 370.2, 477.1, 626.5, 650.0, 488.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [9267.5, 7649.3, 8819.0, 7527.5, 4153.5, 4646.2, 8819.3, 4449.4, 5125.5, 8344.3, 8160.4, 7413.4, 8494.8, 7373.8, 4049.4, 3563.8, 5257.5, 6705.8, 8762.5, 5158.7, 6876.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [364.9, 363.0, 352.1, 354.9, 214.0, 213.7, 463.7, 214.8, 204.9, 375.1, 341.3, 301.7, 357.5, 495.0, 170.9, 165.0, 225.2, 291.5, 352.9, 235.2, 325.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [17186.9, 15138.1, 17133.4, 18196.5, 9183.4, 8959.1, 18698.1, 9484.5, 9605.1, 18197.7, 15231.8, 15898.0, 18411.6, 12142.9, 8088.8, 6930.9, 13340.9, 13125.6, 13991.3, 10059.0, 10375.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.2, 1.3, 1.0, 1.0, 1.0, 1.0, 1.0, 1.1, 0.8, 0.9, 1.1, 0.7, 1.0, 0.8, 0.5, 0.5, 1.0, 1.0, 1.3, 0.9, 1.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [900.6, 740.9, 960.9, 914.2, 562.5, 560.3, 953.2, 549.6, 511.2, 1026.9, 863.3, 1032.2, 1011.7, 650.0, 556.9, 579.1, 614.7, 806.0, 990.3, 629.2, 862.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [293.1, 268.3, 300.4, 261.4, 176.8, 178.7, 300.8, 175.6, 196.1, 329.3, 274.1, 264.6, 296.3, 222.0, 144.4, 139.9, 203.4, 230.6, 301.6, 183.0, 295.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [2903.0, 2205.0, 2099.8, 2974.5, 2556.9, 1658.6, 3736.2, 2465.6, 1573.8, 1954.7, 2010.4, 3177.4, 2152.7, 2544.1, 2703.1, 4038.0, 2469.1, 2377.2, 3273.8, 2032.6, 1537.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [235.7, 151.9, 177.1, 197.7, 205.0, 161.7, 260.0, 199.7, 97.2, 160.6, 169.6, 252.6, 161.6, 163.8, 170.4, 248.5, 154.3, 190.7, 249.2, 177.7, 103.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [6235.9, 4301.7, 4056.7, 5171.3, 5243.2, 2979.6, 5620.8, 6002.6, 3193.8, 4484.5, 3947.0, 7370.0, 5255.0, 5539.8, 5620.0, 8343.9, 5272.7, 5698.2, 8262.7, 5178.3, 2749.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [0.7, 0.5, 0.6, 0.7, 0.8, 0.5, 0.9, 0.7, 0.5, 0.5, 0.7, 0.7, 0.5, 0.6, 0.5, 1.0, 0.5, 0.7, 1.1, 0.9, 0.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [900.7, 721.7, 726.3, 893.6, 900.0, 463.0, 903.8, 937.7, 469.5, 812.5, 621.7, 1006.6, 800.3, 845.0, 888.7, 1150.1, 789.5, 808.0, 969.6, 700.9, 566.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [129.6, 93.9, 92.8, 117.3, 114.1, 81.1, 163.4, 118.4, 60.4, 101.2, 92.6, 132.1, 100.3, 99.8, 97.0, 148.9, 93.8, 106.5, 148.9, 105.5, 65.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [43944.8, 49652.7, 47988.8, 29698.3, 43176.2, 39512.9, 43997.0, 40736.7, 52102.7, 43236.5, 42269.6, 47028.7, 33872.6, 39939.0, 48026.4, 43551.1, 40888.2, 39813.6, 39885.9, 30229.6, 38829.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [24318.3, 29383.2, 27673.1, 16670.2, 31766.8, 21022.8, 25186.4, 24984.2, 24871.8, 26055.2, 23893.3, 27106.3, 17664.0, 26698.0, 31440.7, 31154.3, 26083.8, 31243.8, 25577.1, 16924.3, 23420.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [171957.2, 186039.1, 167310.6, 123295.7, 165354.6, 153649.9, 147582.3, 158412.5, 180983.9, 160375.5, 148061.6, 176215.1, 113596.0, 141345.5, 192050.5, 164930.0, 140245.5, 149008.9, 145954.5, 109283.4, 159630.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.5, 2.4, 1.9, 1.4, 2.6, 2.2, 2.5, 1.8, 2.3, 1.8, 1.8, 2.0, 2.0, 1.8, 2.0, 2.1, 1.8, 2.3, 2.0, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [55777.6, 53577.7, 50133.5, 39276.8, 46710.4, 50198.8, 47802.9, 48699.4, 50319.1, 48597.0, 41628.9, 52303.1, 27972.2, 37887.9, 48167.1, 50396.5, 38470.9, 42443.8, 40011.0, 36625.3, 42462.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1166.2, 1250.5, 1210.7, 852.8, 1125.1, 1019.6, 1138.0, 1138.2, 1131.1, 1231.5, 1105.1, 1218.1, 787.9, 1030.1, 1247.2, 1149.4, 1052.7, 1129.5, 1087.8, 856.9, 1033.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [14223.9, 10112.5, 12562.1, 14156.6, 12318.3, 11792.5, 14027.7, 13374.1, 11767.1, 16887.1, 15566.9, 14241.6, 14183.1, 9824.4, 11509.7, 17131.3, 15700.7, 13971.0, 12606.4, 15299.8, 14471.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [10085.2, 8093.3, 10786.3, 9774.7, 8187.3, 11459.7, 11118.6, 9351.2, 6715.6, 12402.8, 9845.9, 13229.9, 8893.6, 6659.0, 11026.2, 13567.1, 11946.0, 13076.8, 10491.5, 12259.0, 11069.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [61324.7, 43273.8, 49318.3, 59239.5, 50342.9, 54154.3, 60392.3, 65824.2, 45935.0, 67232.2, 65092.6, 64725.0, 58020.4, 42086.2, 53601.4, 79120.0, 69827.2, 64543.8, 54825.8, 61932.5, 67202.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.3, 2.3, 1.3, 1.4, 1.4, 1.4, 2.2, 2.1, 1.2, 2.7, 1.2, 1.5, 1.7, 1.1, 1.3, 2.4, 1.7, 1.3, 1.6, 2.0, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [17757.5, 11250.2, 13808.3, 16812.4, 14226.7, 16035.4, 16162.0, 20158.6, 13120.7, 18334.9, 16648.2, 18288.5, 14651.0, 11948.1, 14248.8, 20300.6, 17956.1, 17864.3, 14401.4, 17553.2, 18482.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [402.0, 334.5, 342.0, 409.0, 328.1, 361.3, 413.7, 405.6, 291.0, 490.5, 444.3, 460.8, 409.7, 294.8, 343.3, 534.3, 463.8, 436.7, 383.7, 415.9, 433.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [6598.0, 5759.0, 5832.8, 7397.0, 8031.5, 4888.1, 10275.9, 7079.7, 3893.0, 5691.7, 5423.3, 8706.1, 6625.3, 6463.3, 7107.6, 7932.2, 7462.0, 7097.8, 8603.6, 5538.0, 3627.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [5533.0, 4973.6, 4379.8, 5367.7, 5532.3, 4337.6, 7073.1, 5709.6, 2896.6, 4010.6, 3727.4, 5702.1, 5051.3, 4791.6, 5566.5, 6541.0, 4934.1, 5904.2, 6246.1, 4319.3, 3508.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [36821.5, 27186.0, 29297.7, 36840.3, 37324.1, 24323.2, 47497.9, 34576.7, 18345.5, 31060.3, 26583.5, 37381.5, 27709.9, 28580.9, 29133.2, 38045.0, 28218.9, 36162.9, 44128.4, 27661.2, 18718.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.0, 0.8, 1.0, 1.0, 0.9, 1.7, 2.4, 1.0, 0.5, 0.7, 1.0, 1.3, 0.7, 0.8, 0.9, 2.0, 1.0, 1.4, 1.8, 1.0, 0.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [8122.5, 6013.4, 6587.9, 8257.8, 8611.3, 5074.6, 11068.0, 7643.2, 4003.4, 6129.4, 5178.7, 8781.4, 6200.7, 6176.3, 6455.1, 9035.9, 6982.1, 7498.8, 9351.3, 5772.3, 3999.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [209.9, 162.9, 178.2, 203.1, 223.5, 169.3, 298.3, 200.7, 99.5, 185.6, 161.4, 255.5, 196.3, 182.7, 189.4, 258.3, 201.3, 214.6, 267.5, 175.8, 110.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [43856.4, 30819.5, 39620.1, 46195.7, 34050.9, 38977.4, 38233.7, 40704.4, 41151.4, 47097.0, 45840.9, 51763.0, 42063.7, 35588.3, 38721.6, 50693.0, 48087.8, 47576.3, 41356.4, 47101.8, 55013.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [35272.0, 22316.5, 25958.4, 25272.5, 22521.0, 26364.9, 23086.6, 26567.1, 19472.6, 26812.3, 30581.6, 27068.3, 32168.6, 25957.5, 26775.7, 40535.3, 35587.9, 29379.9, 25316.8, 25559.1, 28918.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [299395.8, 224918.6, 354874.5, 344164.7, 305465.2, 304375.3, 331953.4, 377292.5, 284243.8, 358087.1, 334401.4, 374515.7, 298414.8, 269196.7, 290525.0, 381088.6, 407807.8, 340251.7, 324316.5, 355253.2, 360139.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.0, 2.3, 2.2, 2.1, 2.1, 2.4, 2.2, 2.8, 2.2, 2.7, 2.0, 2.1, 2.1, 2.4, 2.2, 2.5, 2.2, 1.9, 2.5, 2.6, 2.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [138828.9, 114442.8, 130389.3, 149022.8, 141442.9, 150773.2, 150513.6, 192995.1, 138343.3, 169624.7, 150466.1, 169840.1, 132517.8, 126814.1, 130696.9, 187707.3, 152107.7, 143562.9, 143184.3, 174061.7, 160543.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1113.1, 1008.7, 1135.0, 1142.7, 938.4, 1127.0, 1018.7, 1216.4, 891.6, 1409.1, 1320.5, 1689.1, 1329.1, 1071.0, 1087.4, 1523.2, 1589.3, 1166.3, 1209.4, 1290.6, 1311.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [14799.5, 16107.6, 15068.8, 9562.3, 14103.5, 14209.8, 12356.8, 13313.9, 16204.9, 14238.8, 13774.0, 17691.5, 9531.5, 13003.6, 18400.2, 14708.5, 14169.9, 14513.1, 15095.3, 9881.1, 15076.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [9959.0, 11012.2, 12054.0, 5995.1, 10893.4, 8360.6, 10336.5, 10281.2, 8882.6, 8976.1, 8870.4, 10838.1, 6769.6, 9895.9, 11040.7, 9913.7, 8797.3, 9576.9, 10598.4, 6499.6, 8281.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [108575.7, 122392.3, 109901.4, 70803.8, 95278.8, 95619.2, 95390.3, 103590.3, 110674.7, 96575.7, 92676.6, 106823.8, 69206.1, 93221.0, 115534.8, 102914.2, 87802.9, 100633.2, 96669.0, 71141.1, 90769.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.4, 2.3, 1.7, 1.2, 2.3, 1.5, 1.8, 1.7, 2.1, 1.6, 1.8, 2.3, 1.3, 1.3, 1.5, 1.7, 1.3, 1.9, 1.6, 1.0, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [54663.7, 53686.1, 49520.9, 35601.7, 50620.8, 46289.8, 42648.2, 49556.5, 46703.9, 49946.9, 42950.6, 53969.4, 31300.1, 46715.7, 52660.8, 52645.0, 43713.8, 44067.5, 42968.0, 36301.4, 44864.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [426.8, 468.9, 421.4, 301.8, 417.1, 381.3, 355.2, 379.0, 401.7, 427.5, 407.9, 457.7, 271.5, 381.5, 463.7, 413.5, 378.9, 411.6, 384.5, 299.0, 359.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [9587.3, 8032.4, 8990.0, 8246.6, 6141.7, 5962.4, 10479.1, 5192.2, 6595.1, 8604.6, 8503.3, 8647.1, 10065.3, 6837.0, 5750.4, 5220.8, 6603.6, 7497.1, 9641.6, 5593.7, 9760.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [7363.0, 4577.9, 5476.0, 5199.7, 2955.3, 3418.1, 7079.2, 3002.7, 4709.2, 5588.1, 5794.4, 6896.4, 5442.3, 3969.8, 3484.3, 3297.8, 4304.8, 4549.6, 5368.4, 3170.8, 4812.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [66811.1, 53620.8, 58818.8, 56716.4, 42587.3, 44764.8, 60362.0, 40651.4, 43778.2, 58326.3, 55640.5, 57662.6, 62530.8, 36659.7, 36427.9, 29242.9, 45347.3, 48818.2, 61482.8, 38006.6, 60666.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.0, 2.4, 1.9, 1.3, 1.2, 1.2, 2.2, 1.3, 2.1, 1.4, 1.6, 1.1, 1.6, 1.2, 1.6, 0.7, 1.5, 1.7, 1.8, 1.0, 2.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [30611.6, 24331.2, 26350.4, 25439.1, 16851.3, 18430.0, 28016.3, 18548.7, 15411.4, 25734.4, 25447.2, 25330.3, 26470.6, 16682.8, 14391.2, 14145.8, 20748.1, 21842.6, 27762.7, 15856.8, 21838.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [343.8, 275.0, 275.3, 250.5, 178.5, 186.4, 302.4, 173.4, 215.0, 288.0, 274.7, 285.6, 307.4, 182.3, 176.2, 142.7, 210.1, 243.5, 301.1, 171.8, 303.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [56918.5, 57816.9, 64861.9, 57298.0, 41668.2, 43647.0, 58372.8, 38308.2, 34902.4, 61847.7, 52425.4, 56759.7, 53672.9, 40961.7, 29716.0, 33943.5, 40319.3, 46050.7, 58917.9, 34521.8, 71163.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [37585.3, 33439.3, 26639.5, 26370.2, 17709.3, 17537.1, 39720.6, 18403.4, 21718.4, 26974.7, 23563.8, 31531.4, 38928.4, 21628.3, 22591.7, 22654.8, 22833.9, 24084.3, 27471.4, 20584.3, 26808.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [299971.8, 290261.6, 275882.9, 246923.8, 188701.7, 180908.2, 281101.6, 166395.8, 190626.1, 300229.8, 219122.4, 232794.4, 249806.7, 193089.3, 140105.8, 152484.2, 182368.5, 226469.7, 261661.7, 146840.8, 321775.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.2, 2.5, 2.6, 2.4, 2.2, 1.9, 2.6, 1.9, 2.4, 2.1, 2.1, 2.2, 2.1, 2.4, 1.8, 2.0, 2.0, 2.0, 2.1, 1.2, 3.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [111100.1, 98602.0, 108843.3, 96709.2, 80918.4, 76932.9, 121187.0, 77110.3, 73711.4, 104451.9, 92624.0, 88629.9, 93417.9, 65589.4, 47984.2, 54840.1, 73930.6, 79711.7, 93579.5, 64554.8, 150486.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1695.6, 1492.8, 1554.0, 1321.7, 1121.2, 1058.9, 1614.5, 1034.6, 1007.5, 1842.1, 1453.4, 1539.8, 1525.7, 1243.8, 823.5, 904.5, 1144.8, 1296.0, 1468.2, 1016.8, 2318.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [14579.0, 10613.4, 14545.8, 14630.5, 14294.8, 12525.8, 16686.4, 14681.1, 9392.4, 12472.8, 11582.7, 17062.7, 11398.2, 12111.1, 13481.2, 17646.6, 14473.0, 15455.0, 17839.2, 10877.4, 10560.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [11822.7, 8962.3, 10446.4, 10920.2, 12397.9, 9905.6, 12839.3, 10122.7, 7904.3, 10643.6, 7640.1, 11262.3, 10141.2, 8928.6, 11853.9, 12222.0, 10289.8, 12567.0, 13951.0, 9290.1, 6643.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [106981.6, 68152.6, 84031.0, 81943.8, 92461.0, 68658.9, 110621.0, 85672.5, 44815.9, 68213.2, 71795.1, 97386.5, 74829.3, 82869.3, 83821.2, 97591.8, 81357.9, 111042.5, 120387.3, 71551.5, 55810.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.1, 1.5, 2.0, 1.2, 1.4, 2.6, 2.0, 1.3, 1.0, 1.3, 1.1, 1.3, 1.3, 1.6, 2.1, 2.3, 1.6, 2.3, 2.1, 1.1, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [32130.3, 24615.2, 26060.1, 29804.4, 29026.2, 24983.5, 32204.8, 30284.8, 16199.6, 23782.0, 22474.5, 30925.6, 24818.7, 23654.2, 27731.5, 33242.0, 25883.9, 29745.2, 40183.3, 22038.1, 17463.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [444.3, 312.1, 398.7, 366.4, 398.2, 319.4, 436.1, 383.9, 229.5, 379.3, 309.4, 490.1, 360.5, 346.0, 378.3, 494.5, 362.5, 454.2, 617.7, 311.6, 272.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [7886.3, 5951.2, 5651.3, 7005.2, 5975.9, 7062.1, 8617.7, 8532.2, 5649.5, 9220.7, 8144.7, 8719.9, 7374.3, 5474.9, 7751.4, 9689.1, 8403.7, 8561.5, 7216.2, 9415.5, 10828.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [4741.2, 4034.3, 4349.6, 4621.4, 4139.0, 4123.5, 4313.2, 4414.6, 3662.6, 4871.7, 5321.1, 6402.5, 4076.9, 3303.9, 4624.6, 5817.9, 5144.9, 5326.1, 4565.4, 4971.9, 5540.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [39739.3, 28322.1, 30443.5, 40006.1, 31482.7, 34012.1, 37625.7, 40180.3, 27666.7, 41402.7, 38477.1, 43716.4, 34237.0, 28980.0, 37348.2, 47195.2, 41747.3, 44417.9, 39446.5, 37628.1, 44576.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [0.9, 1.8, 0.9, 1.2, 1.2, 1.5, 1.6, 2.2, 1.1, 2.0, 1.1, 1.4, 1.2, 1.0, 2.0, 2.0, 1.2, 1.3, 1.5, 1.5, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [13505.6, 10554.5, 10764.4, 14004.6, 11660.6, 11870.2, 11718.5, 15554.4, 9439.5, 13958.5, 13717.7, 15883.1, 11045.5, 9886.6, 12278.6, 16476.9, 14995.7, 14998.1, 11907.8, 14368.7, 15639.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [219.7, 209.5, 176.3, 239.2, 181.0, 215.9, 201.7, 251.4, 170.0, 299.4, 251.6, 266.7, 222.8, 173.3, 241.1, 312.8, 243.4, 258.6, 214.8, 247.2, 264.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [21545.6, 16593.9, 19732.0, 18223.0, 20240.0, 20247.5, 22924.0, 16355.8, 11471.5, 16160.7, 18018.9, 20955.6, 9034.9, 18131.8, 20051.4, 17771.3, 13916.5, 20494.4, 18072.2, 18596.9, 14824.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [108357.4, 97604.6, 94554.7, 68774.7, 105463.9, 93079.9, 141371.4, 97070.6, 75809.8, 115760.7, 107853.3, 121265.1, 69025.8, 82278.6, 98890.3, 126797.3, 91487.7, 113669.9, 136213.1, 80238.9, 95057.2]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [380852.7, 318600.3, 305469.4, 235747.9, 326134.3, 306238.3, 459689.5, 320772.5, 266276.8, 353356.5, 276792.8, 394821.5, 202264.6, 294264.5, 339275.2, 358523.6, 277033.4, 340031.5, 353865.6, 227768.5, 320843.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.1, 1.6, 2.6, 2.0, 2.1, 2.4, 2.5, 1.9, 1.9, 1.7, 1.8, 2.0, 1.8, 2.1, 1.9, 2.0, 1.5, 1.9, 2.0, 1.7, 1.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [108117.0, 86268.3, 85563.0, 67830.7, 94100.7, 86092.0, 120225.9, 89686.3, 64820.2, 91815.4, 73302.6, 107924.6, 55704.7, 80754.3, 93960.2, 105528.9, 68939.4, 95491.5, 97320.1, 71770.5, 79537.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [58095.6, 47581.7, 53524.2, 41865.2, 55282.8, 53515.4, 75270.1, 49666.0, 45375.3, 52014.4, 45045.0, 61751.4, 40266.8, 53380.6, 52151.3, 60111.9, 47242.5, 52587.1, 58953.2, 45987.4, 53164.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [12272.4, 8336.9, 9602.7, 10258.2, 8653.9, 8406.2, 9680.7, 8090.7, 5761.9, 9963.8, 10071.1, 9296.3, 9715.7, 5756.8, 5091.6, 4918.2, 8239.4, 7768.9, 9473.2, 7222.4, 9501.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [44369.0, 37505.6, 42657.7, 45583.5, 28770.4, 28986.5, 42367.0, 24956.9, 31209.7, 46001.9, 37802.5, 46100.7, 37247.6, 34786.4, 22427.3, 27963.5, 29945.1, 35300.9, 45343.2, 25639.7, 46037.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [167975.4, 156757.3, 178778.4, 177748.5, 126893.5, 113424.6, 181162.3, 112911.8, 122126.8, 188638.3, 159800.2, 143493.8, 175710.3, 116731.6, 88514.7, 96380.6, 120294.6, 148229.8, 178430.1, 100277.4, 172426.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.9, 2.2, 2.1, 2.1, 1.7, 1.9, 1.8, 1.2, 1.8, 1.9, 1.7, 1.5, 1.9, 1.7, 1.3, 1.5, 1.3, 1.8, 1.4, 1.0, 2.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [59586.7, 47559.2, 52936.9, 56323.7, 38112.9, 36462.2, 50783.5, 35120.0, 32081.9, 58868.5, 52506.1, 45159.3, 53278.4, 32650.1, 28825.1, 27395.4, 36639.8, 41512.0, 52168.6, 31283.6, 60381.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [20125.3, 18784.0, 18141.3, 18008.7, 11747.8, 12361.6, 18395.5, 10396.7, 14547.8, 19587.7, 16355.0, 15170.9, 17396.8, 13384.2, 10403.2, 10286.0, 13366.6, 16251.4, 16796.7, 9770.7, 23156.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [7716.5, 5306.9, 5607.2, 6834.3, 6801.6, 4963.2, 7021.8, 6749.8, 3845.0, 5654.3, 5139.3, 7294.1, 5651.5, 5631.3, 6259.0, 7681.9, 5913.1, 7052.5, 7464.6, 5354.2, 4031.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [21813.3, 15408.9, 18680.9, 19246.9, 18054.5, 15531.7, 18377.6, 18232.3, 15250.9, 14932.8, 13213.5, 18638.2, 16491.1, 16375.2, 17851.1, 22790.1, 18529.9, 18945.2, 24441.7, 15189.7, 10950.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [115027.8, 65603.9, 79817.6, 84277.7, 93806.3, 63815.9, 103914.5, 82789.6, 43874.7, 74106.6, 59215.0, 95769.8, 76215.3, 76742.2, 98070.4, 105788.9, 76144.0, 87836.9, 122545.6, 62315.3, 48478.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.9, 1.1, 1.8, 1.3, 1.5, 2.1, 1.6, 1.4, 1.0, 1.2, 0.9, 1.5, 1.3, 1.2, 1.8, 2.0, 1.6, 2.2, 1.9, 0.9, 1.1]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [43725.5, 23670.9, 26073.3, 34292.7, 37507.0, 24831.7, 39093.7, 29794.7, 18041.3, 26790.4, 24712.0, 38924.6, 26831.9, 26724.6, 32632.9, 38028.5, 27345.8, 32048.6, 40953.4, 25135.5, 20114.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [8434.1, 5180.9, 6439.8, 5700.6, 6849.4, 7715.0, 7453.5, 6378.6, 3900.0, 5782.3, 4716.0, 7205.2, 6229.6, 6317.9, 9153.4, 9569.8, 6500.2, 9268.5, 9193.7, 4864.8, 4712.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [68538.4, 64651.8, 71363.8, 67582.7, 73434.2, 71380.0, 78379.9, 82609.6, 51871.2, 90405.2, 78166.1, 88953.5, 69753.1, 64690.8, 69195.5, 92030.2, 89818.4, 93403.2, 93096.2, 85850.6, 90142.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [30533.7, 18067.7, 24857.5, 26173.7, 23390.4, 24799.6, 23235.8, 29010.1, 23223.9, 29647.6, 25674.1, 30198.1, 23055.7, 20139.7, 23565.1, 32146.3, 31420.2, 29850.7, 29265.7, 24571.1, 33885.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [214046.5, 183672.4, 194654.5, 212861.2, 192775.5, 192873.3, 214554.9, 231410.3, 249974.2, 240448.2, 221847.8, 252116.1, 213635.6, 155511.0, 206705.9, 243297.8, 247877.8, 206880.1, 229438.4, 241350.6, 252428.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.7, 2.8, 2.5, 2.4, 2.2, 2.2, 2.3, 2.4, 1.8, 2.7, 2.2, 2.3, 2.3, 2.1, 2.3, 2.3, 2.3, 2.6, 2.7, 2.7, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [40959.9, 41895.2, 45104.4, 49642.6, 41875.3, 51074.1, 48188.6, 60751.3, 47473.4, 53103.6, 42381.6, 48702.6, 41549.5, 41680.9, 42558.9, 51786.2, 47568.6, 51445.4, 51430.1, 58963.6, 48663.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [12574.4, 12110.7, 12281.4, 13947.6, 11981.9, 12860.5, 12920.1, 13117.6, 10565.7, 15035.1, 13830.5, 13986.0, 12487.9, 10847.0, 12314.2, 14138.6, 13627.5, 14072.7, 13923.4, 15923.9, 13988.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [25138.0, 29117.1, 26084.3, 27208.0, 22278.1, 23787.1, 29808.1, 29138.5, 20303.2, 30544.9, 29101.1, 29474.1, 23470.2, 21213.2, 25015.6, 35196.7, 33417.8, 29178.6, 30452.4, 29300.0, 36004.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [11042.2, 9049.6, 9356.3, 9991.6, 9867.0, 9457.4, 9871.4, 9456.0, 7316.8, 11920.1, 10244.4, 11459.0, 9027.8, 7708.1, 9669.0, 12375.8, 12671.4, 12755.5, 11263.3, 10471.7, 12181.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [93732.8, 86681.3, 82697.6, 91767.0, 79084.2, 79450.3, 97874.2, 89225.0, 69967.0, 90800.6, 95794.7, 101898.9, 78382.5, 68831.9, 83780.2, 105361.3, 106170.2, 102987.2, 72587.7, 83602.8, 94131.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.4, 2.9, 2.0, 1.6, 1.6, 1.4, 2.6, 2.1, 1.3, 2.5, 1.6, 1.8, 1.7, 1.5, 1.7, 2.2, 2.1, 1.2, 1.8, 2.6, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [15319.7, 16098.0, 14467.8, 15851.3, 15552.1, 14989.2, 17287.3, 17698.1, 14813.4, 17442.7, 16552.8, 16737.0, 13491.1, 12705.1, 14587.2, 19766.6, 16947.0, 16506.6, 17513.9, 17705.5, 20987.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [2935.6, 4085.6, 3071.7, 3324.2, 3016.4, 2848.0, 3351.2, 3012.8, 2416.4, 3406.1, 3359.8, 3320.7, 2896.0, 2446.6, 3244.2, 3930.7, 3422.5, 2945.1, 3147.8, 3354.1, 3720.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [11385.0, 12950.9, 11111.7, 7729.0, 12240.9, 9202.2, 10284.2, 10200.8, 10755.1, 10649.1, 11205.8, 12366.1, 6837.0, 9620.7, 13855.0, 12786.5, 10644.9, 11895.7, 9940.1, 9237.0, 9675.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [4668.4, 5256.4, 5871.1, 3177.0, 5191.4, 4624.1, 4375.2, 4411.2, 5474.7, 5439.3, 5049.2, 5231.7, 2688.3, 5482.3, 6068.9, 4900.3, 4569.1, 5218.0, 4054.4, 3149.7, 4119.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [35454.1, 40535.5, 35093.2, 22790.3, 37201.8, 28456.2, 30374.3, 34479.6, 32765.0, 31899.8, 32015.9, 34047.0, 19983.6, 27766.1, 37489.0, 33872.3, 28109.7, 33318.2, 29789.8, 25566.9, 26812.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.8, 1.7, 1.2, 1.1, 2.1, 1.3, 1.0, 1.3, 1.9, 1.3, 1.2, 1.5, 0.8, 1.0, 1.1, 1.3, 1.1, 1.4, 1.0, 1.1, 1.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [7724.8, 9185.6, 7616.8, 6113.4, 6830.1, 7611.3, 5970.1, 7807.9, 6430.3, 7391.9, 7155.3, 8493.9, 4593.1, 7082.0, 8817.9, 7532.3, 6700.6, 6320.1, 6725.1, 5635.7, 6598.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1145.7, 1272.3, 1097.5, 826.3, 1385.0, 936.7, 905.0, 1040.6, 1335.5, 1078.9, 1094.2, 1088.1, 638.1, 944.9, 1074.0, 1029.9, 990.2, 1147.6, 925.0, 792.5, 910.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [140397.7, 148326.6, 131611.6, 81796.9, 128068.8, 110792.4, 120091.7, 115033.2, 142741.4, 107475.3, 126781.3, 127542.3, 67687.8, 117843.6, 141914.1, 118648.1, 110186.4, 122537.9, 119759.7, 83820.4, 103330.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [25019.6, 33925.3, 31218.3, 16487.5, 30058.6, 27014.9, 22800.0, 28111.5, 43040.7, 28028.8, 37148.4, 29545.2, 23450.8, 23809.3, 29387.0, 30249.3, 27116.2, 23044.4, 23055.1, 17869.9, 22613.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [373375.2, 386115.4, 369867.2, 235835.5, 339320.5, 315774.3, 298972.9, 337474.9, 367409.2, 344523.3, 325173.9, 368292.4, 217630.9, 303288.8, 429924.5, 351128.3, 304094.4, 311615.0, 309024.2, 246433.1, 319313.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.6, 2.7, 2.1, 1.5, 2.7, 2.6, 2.3, 2.1, 2.7, 2.7, 2.2, 2.6, 2.1, 2.0, 2.1, 2.5, 2.0, 1.9, 2.1, 1.4, 2.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [121050.5, 127031.9, 128855.2, 88021.1, 107979.0, 113656.2, 98214.6, 120167.1, 114000.5, 138452.2, 105803.5, 141469.2, 75805.7, 90831.6, 132346.7, 133450.3, 100708.2, 99910.5, 95022.0, 94224.6, 112295.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [15043.8, 16492.8, 13210.1, 9857.1, 13678.4, 12997.9, 12325.1, 12015.8, 14647.4, 13239.2, 12908.0, 14219.8, 10005.8, 11897.1, 13177.9, 13859.9, 11722.7, 12682.2, 12268.2, 9699.4, 12009.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [41078.1, 34277.5, 38519.9, 43347.7, 37716.2, 39812.9, 41452.1, 45530.7, 33196.8, 43821.0, 38666.4, 50598.2, 43443.3, 37789.0, 36319.7, 57842.3, 49987.4, 46531.9, 46298.8, 54728.1, 48390.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [10292.0, 7577.0, 8738.7, 10809.0, 10632.3, 9326.3, 10324.1, 9315.7, 9188.3, 10901.9, 12656.1, 11824.9, 10572.7, 10166.2, 12685.6, 12248.3, 12937.7, 11459.5, 10369.0, 10335.9, 13415.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [127397.4, 84635.3, 108901.3, 131714.8, 109539.2, 116443.4, 129151.3, 139512.7, 96738.0, 146064.6, 130913.8, 156394.5, 119142.3, 103247.3, 111609.2, 162406.5, 152612.5, 145758.0, 125678.7, 148383.4, 144356.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.6, 2.2, 1.8, 1.8, 1.8, 1.6, 2.3, 2.2, 1.5, 2.5, 1.7, 2.0, 2.1, 2.0, 1.9, 2.3, 2.2, 2.0, 2.2, 2.2, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [43098.3, 26645.0, 36343.2, 42235.9, 34420.2, 41924.3, 37163.7, 46684.6, 39516.0, 50558.7, 45067.5, 48583.8, 38938.1, 36097.0, 36329.7, 52325.3, 48494.0, 49741.9, 40647.0, 48829.9, 45825.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [3211.8, 2923.8, 3086.8, 3432.1, 3239.7, 3070.4, 3396.0, 3266.0, 2629.4, 3796.2, 3445.6, 3673.6, 3255.3, 2976.9, 3075.1, 3712.4, 3796.0, 3347.7, 3378.1, 3732.9, 3541.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [22636.1, 18106.0, 18715.3, 16105.4, 20259.8, 20051.6, 21434.9, 17635.1, 13678.0, 21459.6, 18006.1, 24796.9, 12210.0, 17164.5, 21953.8, 24416.9, 16781.3, 21038.8, 23733.4, 15606.8, 19672.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [6971.5, 6940.3, 6135.0, 3581.2, 5214.3, 4816.9, 6128.6, 5270.6, 3739.0, 5327.0, 4150.2, 5987.2, 3235.7, 5111.8, 5318.7, 6101.5, 4224.6, 7585.2, 6110.9, 3877.3, 4626.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [70724.6, 62309.9, 61495.9, 50995.3, 70898.9, 62593.0, 68509.7, 63756.5, 51563.1, 72718.4, 60915.3, 87015.0, 41650.4, 56121.9, 73175.2, 104202.0, 57344.0, 74968.9, 79286.3, 53783.9, 56738.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.9, 1.0, 1.6, 1.3, 1.7, 1.7, 1.5, 1.4, 1.9, 1.2, 1.3, 2.0, 1.2, 1.6, 2.2, 1.9, 1.3, 1.9, 1.3, 1.2, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [21462.4, 18406.4, 17783.9, 14098.3, 19390.3, 20519.7, 19530.1, 18885.9, 14689.2, 20179.0, 17245.7, 23803.5, 11602.3, 16032.3, 21411.3, 24457.8, 15240.5, 22289.0, 23783.6, 14545.2, 18037.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1468.9, 1088.2, 1098.0, 998.7, 1246.2, 1300.2, 1339.7, 1240.5, 1239.9, 1161.3, 1021.8, 1526.1, 916.1, 1074.4, 1237.2, 1541.6, 1095.4, 1223.2, 1464.7, 883.7, 1299.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [35492.8, 38602.6, 34853.2, 34503.4, 24137.3, 23042.5, 41104.5, 21301.8, 19847.4, 27501.8, 30423.8, 31261.5, 29133.6, 21213.7, 18447.6, 17253.7, 24094.3, 28647.7, 33397.1, 21281.9, 55442.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [25381.9, 25373.2, 24411.1, 26921.3, 16595.1, 16327.5, 28367.4, 14089.4, 20322.1, 30565.9, 23117.6, 24388.5, 28174.5, 18515.6, 15247.1, 12691.5, 19260.7, 21896.5, 27168.8, 14019.6, 25941.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [109609.2, 119787.4, 107055.1, 109314.0, 70902.7, 70865.9, 118788.3, 78227.1, 76268.7, 101697.1, 88154.3, 91386.4, 104180.7, 78267.4, 54525.1, 53583.6, 81622.0, 101188.1, 108889.0, 69355.1, 139121.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.2, 3.1, 2.5, 1.8, 1.5, 1.4, 2.9, 1.4, 2.2, 2.1, 2.1, 1.7, 1.8, 1.9, 1.4, 1.4, 1.8, 2.0, 1.9, 1.3, 3.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [4326.5, 4520.8, 4564.6, 4269.4, 2805.8, 2646.1, 4991.6, 2473.0, 2756.9, 4132.6, 4119.7, 3863.1, 4025.9, 2590.7, 2201.7, 1885.8, 2670.5, 3253.7, 3817.5, 2420.4, 5638.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [14348.5, 15324.6, 15509.0, 13026.3, 10207.1, 10376.6, 17694.5, 9521.0, 10654.3, 13280.4, 12328.7, 13210.3, 12916.8, 9985.2, 7828.8, 8379.6, 10619.3, 11905.5, 13187.9, 9409.7, 16981.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [14055.7, 10898.0, 14228.7, 13100.6, 10595.1, 9615.4, 16129.6, 9109.6, 9748.9, 16280.8, 12783.4, 13019.4, 13817.7, 9350.6, 7123.6, 7629.7, 10978.3, 12074.5, 15107.4, 10186.2, 15317.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [9940.6, 12355.7, 14006.6, 13761.2, 7721.3, 7356.6, 12926.3, 6728.1, 10086.0, 14427.3, 10362.9, 12266.6, 10002.1, 8129.2, 7165.9, 6118.2, 8473.0, 11133.0, 10426.9, 6993.7, 13772.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [47881.0, 46492.0, 47396.1, 44780.0, 29172.0, 30652.3, 58713.1, 29973.7, 32889.5, 45544.1, 40426.8, 42684.6, 40794.7, 29589.6, 27168.8, 22046.4, 32455.1, 41360.2, 47586.7, 30155.2, 48455.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.8, 1.7, 1.6, 1.3, 1.3, 1.3, 2.3, 1.2, 1.7, 1.8, 1.6, 1.2, 1.4, 1.2, 0.6, 0.6, 1.4, 1.9, 1.4, 1.2, 2.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [2208.7, 1616.4, 2008.0, 1870.3, 1496.1, 1364.1, 2247.1, 1331.7, 1527.9, 2441.8, 2056.9, 2003.1, 1988.9, 1140.6, 973.5, 978.9, 1488.7, 1614.6, 1975.2, 1307.6, 2211.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [4892.3, 4018.5, 4929.6, 4478.3, 3532.1, 3350.4, 5681.5, 3282.0, 3813.0, 4977.8, 4236.1, 4510.6, 4579.1, 3358.9, 2512.6, 2543.4, 3796.4, 4285.5, 4671.8, 3305.7, 5134.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [5473.9, 4110.7, 5427.5, 4373.5, 5080.1, 2794.1, 3971.5, 5411.9, 5539.8, 3390.0, 4517.4, 3029.1, 4183.2, 4560.0, 4830.6, 5805.3, 4243.6, 4386.4, 5908.2, 6355.6, 4720.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [4287.2, 4624.6, 4364.6, 3852.2, 4096.7, 2347.0, 3052.0, 5305.3, 3855.4, 3142.6, 3423.9, 2181.2, 4499.1, 3443.2, 4775.4, 6030.1, 3189.8, 4821.0, 5246.4, 5178.4, 3506.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [19123.3, 18176.0, 18997.5, 15044.3, 18674.9, 10296.6, 11828.3, 25871.3, 16023.7, 11350.0, 17812.0, 8460.8, 15760.3, 15069.7, 17482.8, 18938.6, 13158.0, 15738.3, 27059.5, 26979.5, 15828.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [0.9, 1.2, 1.3, 0.7, 0.9, 0.6, 1.0, 1.6, 0.8, 1.0, 0.6, 0.6, 1.1, 0.7, 0.9, 1.1, 1.0, 0.8, 1.2, 1.3, 0.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [863.8, 726.5, 899.3, 732.0, 872.4, 451.8, 601.4, 930.9, 897.9, 621.4, 761.2, 519.5, 825.6, 716.3, 758.5, 969.5, 600.0, 708.7, 1009.1, 978.4, 719.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1391.5, 1238.5, 1467.3, 1201.7, 1425.7, 756.6, 1029.0, 1600.8, 1324.2, 1035.4, 1105.0, 805.2, 1297.4, 1165.8, 1323.6, 1501.3, 1064.1, 1220.6, 1609.0, 1552.7, 1178.4]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [35946.3, 27146.4, 29329.0, 24353.0, 34556.2, 32586.3, 33747.3, 32011.2, 20886.4, 30871.4, 27754.4, 35528.2, 17307.4, 26937.9, 34833.7, 42693.8, 27654.7, 33154.2, 34593.9, 27958.8, 26697.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [28235.2, 27816.7, 22586.1, 16003.2, 22804.4, 22148.9, 28127.8, 25633.8, 17335.6, 24441.7, 20406.7, 28340.2, 17835.3, 21675.9, 29880.2, 35445.6, 21897.1, 27401.4, 28916.5, 19656.8, 25181.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [154106.7, 124071.9, 108745.5, 95561.3, 141698.7, 121327.6, 130563.8, 130880.1, 92110.6, 135238.7, 100221.0, 154633.5, 77622.0, 90275.1, 134453.1, 158801.1, 104392.7, 123410.2, 138639.1, 86589.3, 107142.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.4, 1.6, 1.9, 1.6, 1.9, 2.4, 2.3, 1.7, 1.8, 1.8, 1.5, 2.1, 1.7, 2.2, 2.3, 2.4, 1.7, 1.9, 1.8, 1.8, 1.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [34056.0, 30224.5, 21788.0, 18348.1, 31071.1, 23273.5, 30383.3, 32338.2, 16582.1, 34078.2, 21216.8, 34444.3, 15051.1, 15268.2, 21699.0, 29714.9, 19216.3, 20611.2, 26331.6, 14474.4, 18488.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [14673.6, 12207.9, 13021.1, 10238.6, 13451.5, 13453.2, 14106.0, 12808.8, 9885.0, 14057.4, 12238.7, 15076.0, 8977.2, 12029.6, 13795.6, 17171.6, 11960.2, 12971.6, 13895.8, 11504.9, 11764.7]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [17732.3, 15097.1, 15259.6, 16394.6, 10029.1, 10659.1, 17995.6, 10055.5, 9079.7, 15332.3, 15252.1, 14277.2, 15819.8, 11308.3, 9755.7, 8635.4, 11365.3, 13459.8, 15712.5, 10831.2, 17931.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [16897.1, 13038.8, 15023.8, 14164.7, 7750.0, 9261.3, 15435.3, 7812.5, 10411.6, 12426.9, 11724.4, 13722.0, 13332.3, 9987.6, 8034.4, 7814.8, 10874.0, 12916.8, 15343.2, 9434.9, 12605.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [71479.3, 68708.5, 64235.0, 74282.3, 43773.9, 46093.9, 75700.0, 43117.2, 42662.9, 70169.0, 58439.8, 60134.6, 65642.0, 48274.3, 37086.4, 33793.6, 46721.2, 53042.8, 63277.8, 41946.6, 72678.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.2, 2.4, 1.8, 1.9, 1.3, 1.4, 2.6, 1.4, 1.6, 1.5, 1.9, 1.4, 1.1, 1.8, 1.4, 0.8, 1.4, 2.0, 1.7, 1.1, 2.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [18561.6, 12725.0, 14855.1, 17039.3, 7377.7, 7528.4, 16405.0, 7597.7, 7226.8, 16786.6, 12072.6, 13929.6, 16207.2, 6583.9, 6026.1, 5488.9, 6817.1, 8817.1, 14202.5, 6690.0, 11535.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [5599.3, 5261.8, 5232.4, 5032.5, 3577.1, 3634.9, 5979.0, 3558.5, 3631.7, 5233.0, 4934.1, 5066.5, 4663.7, 4220.3, 3377.5, 2821.2, 4019.0, 4726.9, 5420.0, 3649.4, 6135.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [5689.1, 5080.1, 4394.3, 3609.1, 5867.0, 4192.7, 5202.2, 5758.3, 3541.0, 5417.6, 4248.7, 6527.3, 3438.5, 3902.7, 5674.1, 6181.4, 4723.2, 5673.6, 6132.9, 3922.9, 5718.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [5193.7, 4689.2, 4341.1, 3796.9, 4646.5, 4812.1, 5277.3, 4951.3, 3532.3, 4693.7, 3708.9, 5981.5, 3179.4, 3819.7, 4973.5, 7089.9, 4250.7, 5190.5, 5597.4, 3566.0, 4748.9]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [26376.9, 24044.1, 20707.4, 16214.0, 24178.2, 19091.1, 22931.7, 25612.6, 20879.9, 25447.9, 19708.5, 29924.9, 13588.5, 17122.0, 23959.4, 29637.1, 19847.4, 23349.8, 25164.9, 16155.1, 18836.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.2, 0.8, 1.2, 1.1, 1.1, 1.4, 1.0, 1.0, 0.8, 0.7, 1.1, 1.4, 0.8, 1.0, 1.8, 1.5, 0.8, 1.5, 1.0, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [6834.0, 6284.3, 4505.0, 3461.8, 6410.6, 4320.5, 5518.6, 6885.5, 3442.8, 7090.6, 4439.2, 7279.4, 3315.5, 3130.4, 4597.6, 5488.6, 4064.4, 4371.2, 5383.5, 3347.1, 3995.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1516.4, 1367.4, 1346.2, 1065.7, 1469.7, 1322.9, 1476.4, 1526.6, 1087.5, 1474.1, 1340.7, 1750.7, 1131.9, 1229.0, 1674.7, 1809.4, 1333.1, 1601.9, 1662.2, 1207.8, 1490.6]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 21
    line [12197.4, 14827.2, 11431.8, 11755.4, 10694.2, 9409.2, 12911.1, 12230.3, 9484.8, 12908.9, 13011.6, 12879.7, 11603.1, 8984.8, 11555.1, 14476.2, 12369.6, 14011.4, 10803.0, 12606.7, 13242.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [8488.5, 5878.7, 7025.5, 8978.6, 7100.4, 7491.7, 8692.7, 8773.8, 6314.5, 7825.5, 8557.9, 8145.8, 7023.3, 5637.3, 6957.6, 9002.2, 8077.3, 8050.8, 7234.6, 8150.5, 9544.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [19992.7, 17445.9, 18918.7, 20856.9, 16661.2, 16224.7, 19953.6, 20314.6, 16771.4, 20497.8, 20134.6, 21650.7, 16744.3, 12857.5, 17598.4, 23199.8, 20919.5, 17297.2, 19871.6, 19788.9, 22248.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [33878.1, 35074.4, 30162.2, 36223.4, 31923.4, 30405.2, 40319.2, 36442.9, 26475.8, 35574.1, 37136.8, 36240.6, 31904.3, 25695.8, 28738.4, 40533.1, 36091.8, 38416.6, 33345.6, 36523.9, 42258.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [0.9, 1.9, 1.0, 1.2, 1.0, 1.4, 2.6, 2.5, 1.3, 2.2, 1.4, 1.3, 1.4, 1.3, 1.3, 2.0, 0.9, 1.0, 1.7, 2.1, 1.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [217.2, 231.3, 192.3, 232.7, 187.9, 203.0, 278.5, 260.0, 168.0, 248.6, 243.2, 234.9, 205.0, 171.7, 237.5, 309.9, 220.9, 215.4, 234.1, 246.6, 256.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [2387.5, 2847.7, 2186.6, 2630.9, 2126.2, 2564.0, 3529.4, 2851.9, 2047.2, 3050.4, 2849.6, 2830.3, 2520.5, 2072.6, 2225.1, 3397.0, 2498.7, 2535.4, 2643.3, 2900.8, 3170.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [3280.9, 4437.2, 4088.1, 2196.9, 3941.0, 2700.9, 3426.7, 3708.3, 3603.9, 2918.6, 3185.9, 2987.4, 2024.0, 3198.5, 3871.4, 2951.4, 3232.1, 3250.1, 3272.9, 2393.4, 2616.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [7897.4, 8389.0, 8199.7, 4577.1, 7277.8, 5385.1, 7190.2, 6307.6, 6791.3, 7033.9, 6302.9, 6836.3, 3870.2, 7170.7, 8053.0, 6737.7, 5916.8, 5945.0, 6089.6, 4719.0, 5629.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [15822.8, 17748.2, 17092.5, 12308.3, 15882.3, 14572.6, 14975.1, 15250.9, 14559.8, 14141.4, 14064.1, 14749.5, 7987.0, 13281.9, 16638.4, 14286.2, 13620.0, 14106.6, 13602.2, 11089.0, 15237.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.4, 1.0, 0.7, 1.2, 1.7, 1.1, 0.8, 1.1, 0.9, 1.0, 0.7, 1.1, 0.5, 0.7, 0.7, 1.2, 0.7, 0.8, 0.7, 1.0, 1.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [189.5, 217.6, 195.6, 129.9, 247.9, 152.7, 175.9, 182.1, 187.0, 186.0, 178.5, 184.9, 108.6, 190.9, 212.5, 193.0, 168.4, 169.5, 164.6, 141.7, 155.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1237.9, 1247.6, 1095.5, 832.6, 1525.5, 994.3, 966.8, 1149.9, 1145.5, 1009.4, 939.5, 1117.7, 567.4, 942.6, 1098.2, 1078.4, 1012.6, 985.8, 1027.5, 829.0, 897.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [1527.7, 1183.3, 1470.7, 1150.7, 1461.5, 698.4, 776.7, 1633.6, 1447.4, 791.0, 1120.9, 762.2, 1090.0, 1152.3, 1125.4, 1527.0, 798.7, 1191.7, 1445.5, 1541.3, 1181.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [2017.3, 1670.7, 2283.9, 2199.8, 1775.2, 891.8, 1518.6, 2503.4, 1989.1, 1707.8, 1842.5, 1104.1, 2325.0, 2039.5, 1543.7, 2644.4, 1333.5, 2105.6, 2228.0, 2253.4, 1856.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [5005.1, 3727.9, 4751.2, 4012.8, 4772.8, 2439.8, 3036.5, 6770.2, 5148.2, 3793.8, 3800.4, 2537.0, 5349.9, 3897.7, 3932.3, 5042.5, 3153.9, 4507.0, 4801.1, 4810.1, 3916.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [0.6, 0.5, 0.7, 0.6, 0.6, 0.4, 0.6, 0.8, 0.6, 0.5, 0.5, 0.4, 0.7, 0.5, 0.5, 0.6, 0.6, 0.7, 0.6, 0.6, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [192.2, 151.9, 195.4, 169.3, 193.7, 101.2, 118.4, 208.1, 186.1, 135.7, 164.9, 109.5, 173.1, 168.0, 172.9, 223.0, 126.2, 166.8, 192.5, 211.4, 161.9]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [405.5, 357.7, 409.6, 379.3, 410.0, 212.0, 253.8, 490.2, 396.4, 279.2, 326.6, 247.6, 418.2, 335.0, 324.1, 447.6, 271.5, 416.1, 408.9, 464.7, 322.9]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 21
    line [1388.4, 1121.1, 1165.5, 1246.5, 744.6, 738.8, 1188.8, 733.7, 622.5, 1248.9, 1048.0, 1124.5, 1239.2, 677.4, 538.2, 534.1, 729.0, 851.7, 1108.4, 731.7, 931.1]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 21
    line [2947.2, 2067.9, 2230.9, 2757.4, 2776.5, 1481.1, 3074.2, 2607.8, 1226.7, 2050.5, 1537.5, 2687.3, 2098.4, 1971.5, 2098.7, 2696.9, 2315.3, 2225.8, 2880.0, 1788.0, 1278.4]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 21
    line [4310.0, 2715.8, 3384.8, 4196.1, 3253.8, 3135.6, 3399.0, 3640.3, 2697.1, 3350.1, 4219.5, 4339.6, 3213.0, 2462.6, 3513.0, 4577.8, 4253.7, 4337.8, 3543.1, 3451.8, 4746.6]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 21
    line [2195.4, 2629.4, 2645.7, 1597.5, 2154.0, 1854.7, 2026.9, 2219.4, 2301.7, 1904.9, 1937.3, 1987.5, 1167.4, 1933.2, 2658.5, 1919.4, 2001.0, 1983.6, 1931.1, 1507.0, 1661.0]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 21
    line [62427.3, 55411.9, 59007.2, 55268.0, 37452.3, 32142.3, 62668.7, 33768.6, 40673.4, 53718.6, 49254.3, 50698.3, 57166.2, 40944.0, 30376.1, 31827.8, 40936.2, 48601.8, 56269.6, 32297.4, 59262.6]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 21
    line [3260.2, 2310.3, 2308.4, 2998.5, 3130.1, 1485.3, 3235.9, 2932.9, 1326.6, 2500.6, 1667.2, 3081.3, 2439.8, 2560.0, 2704.7, 3627.9, 2595.9, 2938.7, 3378.7, 1979.2, 1678.9]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 21
    line [3123.4, 2426.1, 3070.7, 3075.5, 1510.8, 1573.2, 3147.9, 1525.8, 1482.9, 3237.4, 2569.8, 3246.1, 3382.2, 1642.1, 1568.7, 1488.6, 1812.1, 2658.6, 3368.7, 1847.5, 2827.0]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 21
    line [3153.5, 2368.2, 3156.9, 2493.3, 3173.9, 1400.1, 1649.3, 3199.9, 3188.1, 1757.5, 2546.2, 1518.9, 2230.3, 2515.9, 2713.0, 3497.7, 1817.6, 2610.1, 3408.5, 3529.0, 2799.6]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 21
    line [23507.6, 25502.7, 24268.1, 23925.0, 13826.7, 14572.5, 25590.7, 14248.0, 15811.2, 24995.5, 22500.8, 20603.8, 23840.1, 17486.9, 14508.9, 14002.9, 17860.3, 21760.6, 26233.4, 14674.8, 23934.2]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 21
    line [8589.5, 10063.8, 8321.7, 5755.2, 9096.4, 7092.4, 7164.7, 8993.5, 7799.8, 8077.9, 7556.4, 8286.8, 4814.2, 6707.1, 8605.3, 7696.7, 7498.2, 6969.3, 7284.8, 6662.1, 6588.8]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 21
    line [210.1, 255.9, 233.8, 154.5, 199.1, 177.5, 201.3, 216.7, 204.0, 205.8, 200.2, 217.4, 128.7, 212.7, 256.8, 240.4, 209.8, 205.4, 207.5, 164.8, 180.5]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 21
    line [12737.8, 7972.3, 14040.4, 8399.4, 13018.7, 5247.9, 6383.3, 13633.2, 13616.4, 6602.1, 7977.1, 5466.2, 8471.5, 7364.5, 7420.7, 12250.0, 6137.0, 7049.2, 11063.9, 11909.5, 7149.1]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 21
    line [1114.2, 1418.0, 1237.9, 833.8, 1092.2, 1052.3, 1089.5, 1148.0, 1098.7, 1094.7, 1139.8, 1128.0, 678.2, 1265.3, 1240.7, 1675.1, 1052.1, 1074.7, 1039.8, 866.2, 962.9]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 21
    line [1383.2, 1315.4, 1053.7, 814.1, 1357.6, 1058.8, 1418.8, 1356.6, 820.1, 1318.4, 1068.8, 1470.2, 741.1, 911.5, 1511.8, 1609.1, 1163.7, 1248.1, 1350.8, 894.1, 1277.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [30587.6, 27153.8, 21618.8, 17819.1, 28569.3, 24469.7, 28649.9, 26806.0, 19824.0, 26574.6, 23116.6, 25049.0, 16494.8, 20739.4, 26918.2, 32473.4, 19300.5, 25499.3, 29988.3, 18047.8, 23634.6]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [10856.9, 10168.8, 11266.7, 7203.0, 9615.5, 9452.7, 11996.0, 11139.8, 7911.9, 13135.6, 7484.4, 13272.9, 5652.1, 7200.1, 10163.2, 9767.2, 10284.3, 11762.4, 11512.1, 10088.9, 10484.4]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [220548.6, 195202.9, 178735.2, 150158.9, 213045.7, 183380.8, 222317.7, 218259.9, 137429.5, 217825.9, 177059.1, 221727.0, 117010.5, 161605.0, 218242.9, 239456.0, 173367.6, 209165.3, 223990.7, 157244.3, 176227.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.1, 1.5, 2.3, 1.5, 1.8, 2.2, 2.5, 1.8, 1.9, 1.6, 1.1, 2.1, 1.4, 2.1, 2.2, 2.4, 1.5, 2.3, 2.0, 1.7, 2.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [95344.4, 86399.7, 78517.3, 57748.3, 88680.4, 76654.9, 96394.3, 89174.8, 56957.7, 89987.2, 72099.1, 92183.7, 49146.8, 63558.8, 89835.9, 97497.3, 71394.6, 88620.1, 93621.9, 59990.9, 76054.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1440.2, 1108.3, 1017.0, 945.1, 1329.3, 1011.4, 1375.3, 1277.9, 925.9, 1163.8, 886.3, 1310.4, 712.8, 978.6, 1164.9, 1312.6, 983.5, 1166.1, 1231.9, 958.5, 1159.6]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [28331.7, 29194.4, 23898.9, 15283.2, 21304.2, 27141.7, 20660.3, 27129.4, 26377.9, 25169.3, 24522.5, 27464.6, 17941.9, 25933.3, 25543.3, 25796.2, 21813.2, 22299.7, 25907.3, 16171.6, 23734.1]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [5033.3, 5556.1, 7082.4, 4225.2, 5750.3, 4326.7, 5916.9, 4726.0, 5097.7, 4866.7, 4605.0, 4990.0, 3209.7, 5575.2, 7047.2, 5832.9, 4252.7, 5264.3, 4763.6, 3965.9, 4133.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [164944.4, 199293.7, 189399.8, 118589.2, 158304.3, 150997.5, 164263.5, 183755.3, 164704.1, 166424.4, 160106.6, 167240.8, 99984.0, 161543.2, 198721.2, 177067.9, 156917.0, 159479.7, 158337.5, 121485.9, 143992.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.3, 2.2, 1.5, 1.3, 2.2, 1.9, 2.0, 1.8, 2.3, 1.9, 1.7, 1.9, 1.4, 1.3, 1.3, 2.2, 1.6, 1.5, 1.8, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [78144.2, 91648.4, 90392.9, 57216.1, 74792.3, 67475.3, 75554.7, 88334.2, 74124.9, 74004.7, 73302.7, 73786.0, 47677.4, 73816.5, 95795.4, 80556.1, 72484.5, 72964.7, 74042.8, 59967.6, 67824.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1131.9, 1340.4, 1154.4, 679.0, 1138.3, 947.0, 1037.0, 1072.9, 1369.2, 1073.2, 1028.8, 1070.9, 700.9, 959.0, 1066.2, 1052.7, 925.6, 993.4, 1021.1, 664.7, 857.1]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [23453.3, 21799.1, 18220.6, 12056.4, 18087.1, 17677.8, 21557.9, 21229.7, 14161.7, 21613.4, 17514.3, 21683.4, 15000.2, 16442.0, 21516.3, 24817.6, 16932.8, 20903.2, 23921.3, 17244.8, 18254.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [3916.3, 3552.1, 3471.8, 3619.8, 5195.7, 4532.1, 4205.6, 3559.9, 2645.5, 3776.2, 2825.3, 4271.2, 2341.8, 2645.0, 3859.8, 3876.3, 2980.3, 3458.3, 3910.7, 2574.1, 3043.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [157341.3, 144619.5, 120989.0, 101507.4, 150427.7, 121616.2, 159568.7, 150116.0, 96330.6, 149562.3, 123789.5, 156912.5, 82767.4, 103855.6, 146674.1, 158557.4, 119559.3, 142304.7, 155572.1, 99878.9, 126014.8]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.6, 1.1, 1.6, 1.3, 1.5, 1.9, 1.7, 1.2, 1.2, 1.1, 1.1, 1.9, 1.3, 1.7, 1.9, 1.7, 1.3, 1.8, 1.6, 1.6, 1.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [68137.6, 66827.8, 52448.9, 42684.5, 69240.1, 53603.3, 69214.3, 66777.2, 43704.8, 67379.3, 50185.5, 70342.5, 36338.4, 42733.2, 65402.8, 71539.7, 53831.0, 64449.4, 69322.7, 42891.5, 55322.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1127.7, 851.7, 786.2, 667.7, 1018.8, 850.2, 1105.7, 917.5, 635.0, 931.6, 695.8, 1098.1, 731.3, 808.0, 916.7, 1032.3, 751.4, 938.4, 1016.0, 701.9, 778.2]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 21
    line [9311.5, 7812.6, 5289.2, 4995.3, 8422.7, 5446.8, 7863.9, 8126.7, 5398.0, 8347.6, 6500.6, 9923.6, 4590.2, 4964.7, 7978.2, 9621.5, 7333.2, 7836.9, 8176.6, 5603.5, 8653.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [150273.0, 112911.0, 121416.5, 93176.6, 92457.5, 109726.5, 123348.4, 115901.9, 103908.8, 132788.1, 142111.2, 122558.5, 71863.7, 127667.7, 118340.2, 112726.1, 132016.2, 115872.3, 119133.1, 98690.7, 111295.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [4.7, 4.1, 5.3, 4.0, 5.0, 4.4, 5.3, 4.3, 4.9, 4.2, 4.6, 4.8, 4.6, 3.4, 4.5, 4.3, 4.5, 4.2, 4.3, 3.3, 4.1]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [372778.1, 373769.6, 336406.2, 234608.4, 336859.0, 355456.5, 406289.8, 307174.1, 350001.0, 310670.4, 277275.8, 341932.5, 254009.4, 302640.5, 365584.5, 426178.0, 282375.2, 389109.2, 337113.0, 285662.3, 298265.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.2, 2.0, 2.6, 2.3, 2.3, 2.8, 2.8, 2.1, 2.7, 2.2, 2.2, 2.2, 2.3, 2.3, 2.1, 2.1, 2.2, 2.5, 2.1, 1.9, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [195514.6, 187714.9, 176753.5, 161930.8, 213758.4, 208260.8, 230123.5, 185351.1, 176780.3, 185920.8, 167764.0, 220945.9, 157748.2, 126025.3, 206057.1, 232543.4, 154177.1, 193493.0, 201610.4, 125933.8, 181383.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [2.7, 2.2, 2.6, 2.0, 2.3, 2.7, 3.1, 2.3, 2.9, 2.1, 2.1, 2.5, 2.2, 1.9, 2.2, 2.4, 2.5, 2.4, 2.1, 1.7, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [47787.7, 38098.6, 35356.9, 27495.4, 40907.3, 39896.1, 65219.2, 51444.2, 32242.0, 51050.6, 39680.2, 44737.4, 36847.2, 41433.5, 34956.9, 50934.1, 38052.1, 39963.9, 46682.8, 28488.5, 35367.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [4.7, 3.8, 4.3, 3.0, 4.1, 4.8, 6.2, 3.9, 4.2, 4.2, 3.8, 4.2, 4.0, 4.3, 4.1, 4.4, 4.3, 4.2, 4.0, 2.7, 4.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [137328.3, 128306.1, 108640.8, 93306.7, 132590.1, 125910.7, 154603.6, 133705.4, 125638.3, 141725.0, 129696.0, 126572.0, 76594.5, 95817.9, 104815.6, 114255.8, 95665.1, 115383.5, 136770.8, 87552.1, 108504.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.1, 1.9, 2.1, 1.5, 1.7, 2.2, 2.6, 1.8, 2.0, 1.7, 1.8, 1.9, 1.9, 2.2, 2.3, 2.2, 2.0, 2.0, 2.0, 1.4, 1.8]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [73648.7, 75887.3, 69815.8, 56668.8, 76011.0, 71612.1, 78355.2, 67084.8, 64084.7, 67819.5, 65312.4, 88273.6, 44023.8, 54639.3, 79127.7, 73822.2, 61819.5, 75274.3, 74483.1, 50537.6, 69075.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [2.2, 1.9, 2.3, 1.5, 1.8, 2.4, 2.7, 2.0, 2.0, 1.8, 2.0, 2.4, 2.3, 2.4, 2.3, 2.1, 2.1, 1.9, 2.2, 1.3, 1.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [11026.1, 16918.2, 15521.5, 9797.7, 9508.7, 9134.8, 13712.0, 12983.7, 15066.2, 12165.5, 9859.2, 12453.5, 7612.8, 13673.8, 12399.1, 14062.9, 10318.3, 10645.1, 10748.4, 9675.5, 11101.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [3.4, 4.1, 3.8, 2.1, 4.3, 2.5, 4.1, 2.6, 4.1, 2.9, 3.4, 2.9, 2.5, 3.0, 3.1, 2.9, 2.7, 3.2, 2.7, 1.9, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [38312.0, 43711.1, 41478.9, 27276.0, 35788.9, 36953.9, 35829.3, 38013.5, 36344.3, 36905.6, 36849.2, 38545.7, 22190.4, 32164.2, 35540.4, 32593.9, 32266.4, 34981.2, 36895.9, 25318.2, 35387.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.6, 2.3, 1.4, 1.0, 1.9, 1.1, 1.7, 1.4, 1.4, 1.1, 1.3, 1.4, 1.0, 1.3, 1.3, 1.3, 1.1, 1.3, 1.1, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [22879.8, 21158.9, 20669.5, 11234.5, 19247.9, 17048.0, 20987.0, 19918.4, 17534.1, 17975.5, 20171.6, 19571.7, 13753.6, 17986.1, 23204.7, 16153.3, 18929.6, 18437.8, 18960.1, 11473.1, 14264.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [1.6, 2.2, 1.3, 1.1, 1.7, 1.0, 1.5, 1.3, 1.4, 1.3, 1.2, 1.3, 1.1, 1.3, 1.3, 1.2, 1.2, 1.5, 1.3, 0.9, 1.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [144191.5, 140514.2, 134485.0, 130261.5, 89013.0, 82147.5, 141527.3, 85178.7, 93054.5, 145530.4, 117277.5, 128235.6, 132445.2, 117588.1, 81681.9, 77409.5, 101593.9, 121940.9, 133011.2, 74474.6, 153031.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [11248.1, 10707.8, 10302.5, 10359.6, 6592.8, 7093.9, 10933.7, 6606.9, 8681.5, 13599.3, 17256.9, 10272.1, 12392.1, 9737.1, 10396.5, 6646.1, 7998.2, 9224.9, 12250.0, 6165.1, 11516.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [260366.7, 236326.5, 235406.5, 250096.9, 168151.4, 169761.0, 242563.8, 152194.7, 166721.8, 257583.5, 223945.4, 216295.1, 240725.6, 199900.3, 128611.7, 134656.4, 169018.8, 209464.9, 243160.7, 137622.5, 246323.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.2, 2.7, 2.7, 1.9, 1.6, 1.4, 2.6, 1.7, 2.5, 2.1, 1.7, 2.1, 2.0, 2.4, 1.5, 1.6, 1.6, 2.3, 1.8, 1.1, 2.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [59382.1, 47163.0, 56325.0, 59974.6, 36771.8, 36674.9, 57452.2, 36385.9, 37691.9, 61528.7, 56220.6, 53356.4, 55997.9, 37737.5, 30759.5, 31729.4, 37632.9, 43690.4, 56834.8, 35958.0, 47617.0]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [4749.9, 5546.4, 3865.7, 3720.6, 3017.4, 2854.3, 4670.2, 2813.0, 3153.2, 4760.8, 3956.9, 3900.5, 3831.8, 4343.5, 2752.3, 2345.1, 3516.0, 4280.9, 4057.5, 2622.6, 6128.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [34412.2, 36085.4, 37382.1, 20706.1, 32140.0, 26623.2, 30774.8, 32361.7, 33242.0, 29099.6, 30092.4, 32734.4, 20692.2, 29234.6, 32995.8, 32240.2, 26225.2, 28687.0, 29001.3, 21571.5, 27224.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [4669.2, 3198.3, 3252.0, 1930.5, 2902.6, 2928.7, 3946.7, 4051.5, 3081.4, 3046.3, 2902.9, 3750.7, 2243.9, 2713.2, 4629.7, 2914.2, 3484.1, 2939.7, 2578.1, 2869.3, 3472.0]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [68108.7, 71660.9, 75806.4, 42217.4, 62298.3, 61281.9, 53695.7, 64546.5, 62570.4, 60368.7, 56579.0, 63787.1, 38757.7, 53282.0, 72249.1, 61604.7, 54157.2, 53916.6, 55507.8, 45276.4, 51813.8]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.1, 1.9, 1.4, 1.1, 2.0, 1.3, 1.7, 1.7, 1.9, 1.2, 1.4, 1.6, 1.1, 1.0, 1.5, 1.2, 1.0, 1.2, 1.1, 1.0, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [18186.3, 18219.7, 19870.3, 12513.3, 15413.1, 15726.8, 15680.2, 16890.0, 14603.6, 17704.5, 14222.5, 17170.2, 10266.4, 14132.2, 20670.2, 16217.2, 13954.8, 14077.5, 13918.1, 13239.7, 14831.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [905.4, 849.6, 808.8, 547.8, 794.9, 654.1, 763.5, 860.5, 791.5, 798.4, 667.7, 882.1, 475.1, 689.6, 899.0, 797.6, 720.7, 716.2, 698.0, 612.7, 684.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [13158.0, 8429.4, 10848.0, 11569.4, 11911.3, 8539.4, 15125.1, 10991.3, 5892.3, 8657.8, 8137.4, 12937.7, 9729.8, 11025.6, 9293.4, 14935.1, 9836.8, 13052.3, 14689.9, 8555.8, 5722.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [1280.2, 858.7, 1042.4, 1156.7, 1141.5, 851.7, 1395.7, 1098.2, 629.0, 899.1, 819.0, 1233.5, 943.6, 1117.3, 1103.0, 1468.4, 923.4, 1178.9, 1398.6, 914.5, 627.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [30461.1, 22198.7, 24478.9, 31175.6, 31943.1, 17261.9, 35373.7, 30637.1, 16961.6, 22644.9, 23751.1, 32104.5, 25775.1, 27061.4, 29120.0, 38895.4, 27944.7, 33450.4, 35338.8, 23835.2, 19881.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.2, 1.0, 1.5, 0.8, 1.0, 1.1, 2.3, 1.1, 0.7, 0.7, 0.9, 0.8, 0.8, 1.5, 1.3, 2.0, 0.8, 2.0, 1.7, 1.0, 0.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [9951.3, 7008.1, 7229.8, 9958.0, 9552.2, 5399.5, 10287.1, 8934.5, 5176.3, 7065.3, 6500.1, 9973.6, 7094.8, 7319.4, 7186.9, 9578.9, 6878.0, 8113.3, 10168.8, 7055.8, 5117.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [295.6, 232.2, 265.3, 275.9, 291.4, 196.9, 362.3, 300.1, 153.3, 231.9, 202.9, 291.7, 239.6, 291.9, 283.8, 428.6, 253.0, 299.8, 353.2, 228.5, 157.6]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 21
    line [648.8, 451.0, 532.3, 625.2, 352.1, 353.6, 517.7, 294.0, 303.3, 562.7, 478.3, 431.6, 521.0, 271.3, 196.3, 238.8, 259.0, 377.8, 429.7, 255.4, 451.9]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 21
    line [5245.3, 3804.5, 4306.4, 3519.8, 5135.7, 4590.1, 5414.2, 4531.8, 3249.8, 4401.7, 4133.2, 5643.5, 2722.8, 3484.3, 5442.4, 5439.3, 4492.1, 5476.5, 5668.4, 3521.9, 3772.5]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 21
    line [2780.0, 2903.7, 1969.5, 1580.4, 2830.6, 1939.5, 2595.0, 2923.3, 1532.7, 2950.3, 2072.1, 2967.3, 1327.1, 1710.7, 2440.6, 3070.6, 2186.1, 2475.8, 2994.7, 1868.7, 2573.7]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 21
    line [1566.5, 1082.5, 1636.5, 1120.3, 1667.0, 739.3, 863.9, 1654.3, 1622.4, 1034.5, 1282.9, 895.7, 1359.4, 1297.3, 1311.0, 1888.8, 1012.4, 1300.2, 1855.8, 1878.3, 1335.7]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 21
    line [38.4, 45.2, 34.0, 42.4, 32.4, 36.3, 36.9, 41.1, 31.0, 42.7, 45.4, 44.2, 35.2, 33.6, 35.7, 46.1, 43.3, 44.2, 36.2, 41.8, 43.4]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 21
    line [260.3, 256.5, 213.5, 172.8, 258.1, 219.1, 269.8, 260.4, 167.3, 261.5, 213.8, 267.3, 143.1, 173.0, 256.8, 265.6, 211.2, 246.0, 259.6, 168.9, 210.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 21
    line [755372.8, 643335.3, 840593.0, 677052.9, 785834.6, 447036.7, 596510.8, 938603.9, 746247.0, 530871.0, 646434.9, 470872.8, 750707.8, 681638.2, 662049.9, 837364.5, 547108.9, 756498.1, 769328.0, 790207.7, 706621.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 21
    line [450019.9, 386255.9, 516199.7, 409422.1, 470173.7, 268513.9, 351133.1, 563136.9, 462419.6, 318613.6, 381721.1, 289939.0, 456783.4, 403300.0, 395295.6, 507696.8, 329106.5, 440007.4, 466529.5, 485638.3, 428292.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 21
    line [1211615.7, 1025435.3, 1382544.8, 1109463.6, 1309554.5, 724338.0, 964863.9, 1612225.1, 1206519.5, 859505.5, 1057000.9, 747682.4, 1266930.3, 1110597.5, 1125318.7, 1376030.9, 871855.5, 1186688.0, 1227360.1, 1249547.4, 1259402.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 21
    line [2.1, 2.4, 2.5, 2.5, 2.2, 2.3, 3.4, 2.5, 2.2, 2.1, 2.3, 2.0, 2.8, 2.5, 2.4, 2.5, 2.5, 2.7, 2.4, 2.2, 2.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 21
    line [13279.0, 8339.0, 11562.3, 8141.6, 13210.6, 6162.0, 8838.7, 15537.4, 11593.8, 7516.6, 8968.2, 6856.1, 10803.0, 9590.5, 10173.6, 14997.6, 8725.6, 10664.8, 12471.2, 13407.5, 9293.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [544.4, 463.4, 584.8, 444.6, 569.7, 331.5, 461.1, 620.5, 563.1, 490.7, 564.3, 421.8, 652.6, 636.3, 594.7, 640.6, 551.9, 530.3, 609.5, 620.0, 510.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 21
    line [121470.1, 79686.1, 103625.3, 127661.2, 100448.7, 106251.2, 106137.2, 131623.8, 94646.0, 115888.9, 127506.7, 129294.6, 100674.6, 87884.5, 102061.0, 128041.2, 130044.5, 121011.9, 106655.5, 116632.9, 125849.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 21
    line [74703.0, 46699.4, 60701.8, 74330.6, 58665.5, 63669.7, 61809.0, 76680.7, 55753.7, 68358.3, 75102.5, 72258.0, 58990.4, 50039.8, 57833.8, 75819.0, 74754.7, 71316.8, 60155.2, 67000.0, 73643.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 21
    line [217228.4, 134954.8, 180781.0, 223302.7, 178084.1, 192467.5, 181373.0, 226362.4, 166216.6, 204595.4, 221204.2, 218412.1, 174601.0, 154482.8, 184397.5, 234583.6, 224525.9, 213897.4, 184070.3, 199650.9, 224517.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.5, 2.4, 2.2, 1.8, 2.0, 2.2, 2.3, 2.3, 1.8, 2.8, 2.0, 2.4, 2.0, 1.8, 2.0, 2.1, 2.4, 1.4, 2.1, 3.1, 2.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 21
    line [13239.5, 6151.5, 9835.8, 11064.6, 7944.4, 9176.7, 8000.5, 9779.7, 8686.4, 10592.2, 10166.9, 13669.6, 8382.2, 9064.9, 9762.7, 14746.7, 12309.4, 13252.0, 8773.1, 10816.1, 12272.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [343.3, 199.6, 274.7, 328.3, 270.9, 279.1, 287.0, 310.2, 271.2, 330.5, 353.4, 380.4, 295.0, 266.8, 318.2, 369.0, 441.2, 359.4, 304.9, 368.2, 396.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 21
    line [21378.5, 26026.2, 24174.5, 15497.0, 21738.3, 18653.7, 19957.8, 24248.5, 21634.7, 22269.4, 20117.1, 22155.0, 13976.6, 19123.0, 25629.5, 21039.5, 19626.2, 19242.6, 19918.3, 16793.9, 18716.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 21
    line [10758.2, 12413.2, 12867.8, 7685.3, 9918.1, 9292.0, 9642.4, 11908.8, 9962.5, 10498.9, 10509.3, 10673.4, 6957.1, 9552.4, 12046.7, 10250.7, 9788.5, 9968.2, 9900.5, 8086.2, 8869.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 21
    line [50886.2, 58244.0, 54192.1, 36278.0, 46768.7, 43658.1, 44783.7, 51449.1, 47835.8, 48264.6, 45370.0, 52288.9, 31969.1, 43400.7, 56758.2, 50055.0, 44075.6, 43505.4, 42212.5, 36589.2, 42244.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 21
    line [1.8, 2.2, 1.0, 1.2, 2.3, 1.3, 1.5, 1.4, 1.5, 1.1, 1.3, 1.7, 0.7, 0.9, 1.1, 1.3, 0.9, 1.3, 0.9, 1.0, 1.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 21
    line [10427.3, 9883.8, 9577.1, 5530.9, 7339.8, 8018.7, 7521.6, 9303.4, 8476.5, 9048.1, 8017.8, 10826.9, 5954.4, 7769.7, 10616.3, 8782.8, 8036.0, 9132.5, 7530.6, 7245.3, 7726.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 21
    line [178.1, 212.9, 196.0, 127.1, 182.7, 156.4, 173.1, 177.3, 168.5, 212.5, 186.0, 215.9, 128.3, 182.5, 224.2, 186.9, 172.9, 194.8, 174.9, 153.4, 171.2]
```
