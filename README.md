# Compose performance

Latest: `c688742b69cbece46f7bec3827e469f6b6ae443c` on 2026-12-09T020518Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 3.03 ms | 3.08 ms | -37.9% |
| animate-many/memory/mounted | 2094 KiB | 2094 KiB | +0.0% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 963.6 µs | 979.3 µs | -26.2% |
| animated-navigation.extreme/compose/burst | 6.93 ms | 7.20 ms | -5.0% |
| animated-navigation.extreme/compose/cold | 10.95 ms | 15.20 ms | +8.5% |
| animated-navigation.extreme/compose/counts | 76.43 ms | 76.43 ms | +0.5% |
| animated-navigation.extreme/compose/settle | 1.1 µs | 1.7 µs | -0.9% |
| animated-navigation.extreme/compose/steady | 29.70 ms | 30.15 ms | +0.6% |
| animated-navigation.extreme/compose/teardown | 2.90 ms | 4.21 ms | +2.4% |
| animated-navigation.extreme/memory/mounted | 6506 KiB | 6506 KiB | -0.1% |
| animated-navigation.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| animated-navigation.extreme/plain/burst | 1.40 ms | 1.43 ms | -0.8% |
| animated-navigation.extreme/plain/cold | 4.95 ms | 8.28 ms | +28.3% |
| animated-navigation.extreme/plain/settle | 0.9 µs | 1.2 µs | +23.7% |
| animated-navigation.extreme/plain/steady | 18.92 ms | 19.19 ms | +4.2% |
| animated-navigation.extreme/plain/teardown | 3.67 ms | 4.32 ms | -0.6% |
| animated-navigation.large/compose/burst | 3.51 ms | 3.67 ms | +13.9% |
| animated-navigation.large/compose/cold | 5.40 ms | 7.44 ms | +19.1% |
| animated-navigation.large/compose/counts | 56.87 ms | 56.87 ms | +22.3% |
| animated-navigation.large/compose/settle | 0.9 µs | 2.9 µs | -28.7% |
| animated-navigation.large/compose/steady | 23.55 ms | 23.92 ms | +25.2% |
| animated-navigation.large/compose/teardown | 1.26 ms | 1.96 ms | -6.3% |
| animated-navigation.large/memory/mounted | 3239 KiB | 3239 KiB | -0.5% |
| animated-navigation.large/memory/teardown | 0 KiB | 0 KiB | — |
| animated-navigation.large/plain/burst | 628.1 µs | 688.1 µs | +16.6% |
| animated-navigation.large/plain/cold | 2.08 ms | 3.98 ms | -18.5% |
| animated-navigation.large/plain/settle | 0.6 µs | 1.3 µs | +0.3% |
| animated-navigation.large/plain/steady | 7.93 ms | 8.03 ms | +13.7% |
| animated-navigation.large/plain/teardown | 1.12 ms | 1.58 ms | +6.6% |
| animated-navigation.medium/compose/burst | 1.18 ms | 1.24 ms | +70.4% |
| animated-navigation.medium/compose/cold | 1.55 ms | 2.65 ms | +22.9% |
| animated-navigation.medium/compose/counts | 21.34 ms | 21.34 ms | +68.4% |
| animated-navigation.medium/compose/settle | 0.6 µs | 0.6 µs | +20.3% |
| animated-navigation.medium/compose/steady | 9.19 ms | 9.41 ms | +68.0% |
| animated-navigation.medium/compose/teardown | 402.4 µs | 576.4 µs | +61.2% |
| animated-navigation.medium/memory/mounted | 1074 KiB | 1074 KiB | -0.7% |
| animated-navigation.medium/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| animated-navigation.medium/plain/burst | 214.9 µs | 282.6 µs | +40.3% |
| animated-navigation.medium/plain/cold | 614.4 µs | 1.92 ms | +53.1% |
| animated-navigation.medium/plain/settle | 0.5 µs | 0.8 µs | +45.8% |
| animated-navigation.medium/plain/steady | 2.61 ms | 2.69 ms | +42.2% |
| animated-navigation.medium/plain/teardown | 247.1 µs | 348.0 µs | +58.2% |
| branch-swap/compose | 4.41 ms | 7.11 ms | +13.8% |
| branch-swap/memory/mounted | 23 KiB | 23 KiB | +53.3% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | — |
| branch-swap/plain | 3.36 ms | 5.22 ms | +11.8% |
| cold-mount-100/compose | 737.6 µs | 1.01 ms | +40.5% |
| cold-mount-100/memory/mounted | 2387 KiB | 2387 KiB | -0.4% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-100/plain | 631.1 µs | 1.05 ms | -32.4% |
| cold-mount-1000/compose | 6.95 ms | 10.75 ms | +53.0% |
| cold-mount-1000/memory/mounted | 23551 KiB | 23551 KiB | -0.0% |
| cold-mount-1000/memory/teardown | 8 KiB | 8 KiB | -11.1% |
| cold-mount-1000/plain | 7.15 ms | 8.96 ms | +54.2% |
| cold-mount-10000/compose | 102.60 ms | 124.72 ms | +19.3% |
| cold-mount-10000/memory/mounted | 237289 KiB | 237289 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-10000/plain | 79.19 ms | 98.80 ms | +14.4% |
| data-grid.extreme/compose/burst | 801.68 ms | 831.06 ms | +36.9% |
| data-grid.extreme/compose/cold | 474.94 ms | 497.02 ms | +37.1% |
| data-grid.extreme/compose/counts | 1474.82 ms | 1474.82 ms | +55.3% |
| data-grid.extreme/compose/settle | 2.2 µs | 2.8 µs | -20.1% |
| data-grid.extreme/compose/steady | 15.80 ms | 19.13 ms | +63.1% |
| data-grid.extreme/compose/teardown | 1.34 ms | 2.18 ms | -4.6% |
| data-grid.extreme/memory/mounted | 30308 KiB | 30308 KiB | -0.0% |
| data-grid.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| data-grid.extreme/plain/burst | 740.25 ms | 1108.10 ms | +40.1% |
| data-grid.extreme/plain/cold | 460.42 ms | 639.56 ms | +42.3% |
| data-grid.extreme/plain/settle | 2.3 µs | 5.7 µs | -21.5% |
| data-grid.extreme/plain/steady | 21.07 ms | 26.82 ms | +74.3% |
| data-grid.extreme/plain/teardown | 446.1 µs | 1.17 ms | -43.4% |
| data-grid.large/compose/burst | 136.95 ms | 141.46 ms | +0.3% |
| data-grid.large/compose/cold | 74.23 ms | 83.69 ms | -0.9% |
| data-grid.large/compose/counts | 247.81 ms | 247.81 ms | +10.7% |
| data-grid.large/compose/settle | 1.8 µs | 2.4 µs | -17.2% |
| data-grid.large/compose/steady | 10.66 ms | 13.02 ms | -1.2% |
| data-grid.large/compose/teardown | 632.8 µs | 1.30 ms | +0.4% |
| data-grid.large/memory/mounted | 7024 KiB | 7024 KiB | +0.0% |
| data-grid.large/memory/teardown | 0 KiB | 0 KiB | — |
| data-grid.large/plain/burst | 116.84 ms | 120.43 ms | +5.5% |
| data-grid.large/plain/cold | 71.97 ms | 75.17 ms | +1.0% |
| data-grid.large/plain/settle | 2.4 µs | 3.1 µs | +1.6% |
| data-grid.large/plain/steady | 11.09 ms | 13.49 ms | +18.8% |
| data-grid.large/plain/teardown | 202.7 µs | 251.9 µs | -11.5% |
| data-grid.medium/compose/burst | 61.77 ms | 68.46 ms | -3.0% |
| data-grid.medium/compose/cold | 34.27 ms | 38.87 ms | -5.6% |
| data-grid.medium/compose/counts | 122.37 ms | 122.37 ms | -1.9% |
| data-grid.medium/compose/settle | 2.0 µs | 3.7 µs | +7.7% |
| data-grid.medium/compose/steady | 12.97 ms | 20.13 ms | +16.8% |
| data-grid.medium/compose/teardown | 357.6 µs | 424.3 µs | -4.4% |
| data-grid.medium/memory/mounted | 3655 KiB | 3655 KiB | +0.0% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.medium/plain/burst | 52.44 ms | 64.07 ms | -4.6% |
| data-grid.medium/plain/cold | 33.07 ms | 35.92 ms | -0.3% |
| data-grid.medium/plain/settle | 2.0 µs | 2.6 µs | +5.4% |
| data-grid.medium/plain/steady | 6.76 ms | 9.04 ms | -14.0% |
| data-grid.medium/plain/teardown | 134.4 µs | 229.4 µs | +26.5% |
| dense-dashboard.extreme/compose/burst | 8.05 ms | 8.37 ms | -25.6% |
| dense-dashboard.extreme/compose/cold | 263.7 µs | 422.6 µs | -31.1% |
| dense-dashboard.extreme/compose/counts | 11.87 ms | 11.87 ms | -32.7% |
| dense-dashboard.extreme/compose/settle | 0.5 µs | 0.6 µs | -31.5% |
| dense-dashboard.extreme/compose/steady | 557.0 µs | 591.3 µs | -31.2% |
| dense-dashboard.extreme/compose/teardown | 309.0 µs | 397.2 µs | -29.0% |
| dense-dashboard.extreme/memory/mounted | 1278 KiB | 1278 KiB | +0.0% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.extreme/plain/burst | 3.58 ms | 6.05 ms | -24.4% |
| dense-dashboard.extreme/plain/cold | 130.0 µs | 368.6 µs | -29.1% |
| dense-dashboard.extreme/plain/settle | 0.5 µs | 0.6 µs | -22.7% |
| dense-dashboard.extreme/plain/steady | 84.2 µs | 93.8 µs | -25.5% |
| dense-dashboard.extreme/plain/teardown | 127.6 µs | 214.2 µs | -25.0% |
| dense-dashboard.large/compose/burst | 7.41 ms | 10.83 ms | -9.2% |
| dense-dashboard.large/compose/cold | 301.7 µs | 547.4 µs | -11.6% |
| dense-dashboard.large/compose/counts | 15.90 ms | 15.90 ms | +4.4% |
| dense-dashboard.large/compose/settle | 0.7 µs | 1.0 µs | -34.3% |
| dense-dashboard.large/compose/steady | 1.03 ms | 1.06 ms | +19.6% |
| dense-dashboard.large/compose/teardown | 264.6 µs | 327.1 µs | -3.5% |
| dense-dashboard.large/memory/mounted | 685 KiB | 685 KiB | +1.2% |
| dense-dashboard.large/memory/teardown | 9 KiB | 9 KiB | — |
| dense-dashboard.large/plain/burst | 2.47 ms | 4.53 ms | -32.2% |
| dense-dashboard.large/plain/cold | 121.6 µs | 231.9 µs | -6.2% |
| dense-dashboard.large/plain/settle | 0.7 µs | 1.0 µs | -17.8% |
| dense-dashboard.large/plain/steady | 144.6 µs | 160.5 µs | +12.5% |
| dense-dashboard.large/plain/teardown | 116.9 µs | 170.8 µs | +23.6% |
| dense-dashboard.medium/compose/burst | 3.18 ms | 4.51 ms | +58.0% |
| dense-dashboard.medium/compose/cold | 252.6 µs | 550.4 µs | +48.9% |
| dense-dashboard.medium/compose/counts | 7.37 ms | 7.37 ms | +86.7% |
| dense-dashboard.medium/compose/settle | 0.7 µs | 7.1 µs | -7.6% |
| dense-dashboard.medium/compose/steady | 1.01 ms | 1.05 ms | +61.9% |
| dense-dashboard.medium/compose/teardown | 132.1 µs | 175.4 µs | +42.7% |
| dense-dashboard.medium/memory/mounted | 326 KiB | 326 KiB | -2.4% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.medium/plain/burst | 1.25 ms | 2.59 ms | +25.5% |
| dense-dashboard.medium/plain/cold | 105.7 µs | 218.1 µs | +70.1% |
| dense-dashboard.medium/plain/settle | 0.6 µs | 0.7 µs | -11.5% |
| dense-dashboard.medium/plain/steady | 135.4 µs | 164.4 µs | +48.7% |
| dense-dashboard.medium/plain/teardown | 55.0 µs | 89.0 µs | +48.6% |
| entities-identity-churn-10.extreme/compose/burst | 47.03 ms | 51.15 ms | +11.3% |
| entities-identity-churn-10.extreme/compose/cold | 27.11 ms | 32.79 ms | +13.4% |
| entities-identity-churn-10.extreme/compose/counts | 176.22 ms | 176.22 ms | +19.0% |
| entities-identity-churn-10.extreme/compose/settle | 2.0 µs | 2.5 µs | +7.9% |
| entities-identity-churn-10.extreme/compose/steady | 52.30 ms | 55.16 ms | +25.6% |
| entities-identity-churn-10.extreme/compose/teardown | 1.22 ms | 2.33 ms | +10.2% |
| entities-identity-churn-10.extreme/memory/mounted | 4462 KiB | 4462 KiB | -0.2% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.extreme/plain/burst | 16.81 ms | 21.68 ms | +6.3% |
| entities-identity-churn-10.extreme/plain/cold | 10.88 ms | 18.21 ms | +62.8% |
| entities-identity-churn-10.extreme/plain/settle | 1.8 µs | 2.2 µs | +13.1% |
| entities-identity-churn-10.extreme/plain/steady | 33.96 ms | 40.33 ms | +30.7% |
| entities-identity-churn-10.extreme/plain/teardown | 397.1 µs | 553.8 µs | +30.0% |
| entities-identity-churn-10.large/compose/burst | 14.24 ms | 24.03 ms | -8.5% |
| entities-identity-churn-10.large/compose/cold | 13.23 ms | 16.47 ms | +34.4% |
| entities-identity-churn-10.large/compose/counts | 64.72 ms | 64.72 ms | -0.6% |
| entities-identity-churn-10.large/compose/settle | 1.5 µs | 2.1 µs | +19.6% |
| entities-identity-churn-10.large/compose/steady | 18.29 ms | 24.21 ms | +9.9% |
| entities-identity-churn-10.large/compose/teardown | 460.8 µs | 756.7 µs | +3.7% |
| entities-identity-churn-10.large/memory/mounted | 1796 KiB | 1796 KiB | -0.4% |
| entities-identity-churn-10.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.large/plain/burst | 4.95 ms | 7.39 ms | +13.3% |
| entities-identity-churn-10.large/plain/cold | 4.01 ms | 7.55 ms | +54.5% |
| entities-identity-churn-10.large/plain/settle | 1.0 µs | 1.5 µs | -2.0% |
| entities-identity-churn-10.large/plain/steady | 11.17 ms | 12.52 ms | +2.1% |
| entities-identity-churn-10.large/plain/teardown | 126.0 µs | 171.9 µs | +8.7% |
| entities-identity-churn-10.medium/compose/burst | 8.71 ms | 11.96 ms | +60.5% |
| entities-identity-churn-10.medium/compose/cold | 5.70 ms | 9.31 ms | +53.0% |
| entities-identity-churn-10.medium/compose/counts | 37.38 ms | 37.38 ms | +40.6% |
| entities-identity-churn-10.medium/compose/settle | 1.3 µs | 2.8 µs | +29.6% |
| entities-identity-churn-10.medium/compose/steady | 8.78 ms | 12.14 ms | +69.6% |
| entities-identity-churn-10.medium/compose/teardown | 255.5 µs | 374.9 µs | +58.3% |
| entities-identity-churn-10.medium/memory/mounted | 963 KiB | 963 KiB | -0.8% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-10.medium/plain/burst | 2.62 ms | 5.67 ms | +91.3% |
| entities-identity-churn-10.medium/plain/cold | 2.10 ms | 2.94 ms | +159.2% |
| entities-identity-churn-10.medium/plain/settle | 0.9 µs | 1.4 µs | -13.1% |
| entities-identity-churn-10.medium/plain/steady | 5.23 ms | 6.59 ms | +52.5% |
| entities-identity-churn-10.medium/plain/teardown | 67.2 µs | 138.4 µs | +67.5% |
| entities-identity-churn-50.extreme/compose/burst | 51.76 ms | 63.42 ms | +12.9% |
| entities-identity-churn-50.extreme/compose/cold | 27.07 ms | 51.35 ms | -11.5% |
| entities-identity-churn-50.extreme/compose/counts | 374.52 ms | 374.52 ms | +12.0% |
| entities-identity-churn-50.extreme/compose/settle | 2.1 µs | 2.6 µs | +7.1% |
| entities-identity-churn-50.extreme/compose/steady | 169.84 ms | 189.58 ms | +12.9% |
| entities-identity-churn-50.extreme/compose/teardown | 1.69 ms | 2.80 ms | +27.9% |
| entities-identity-churn-50.extreme/memory/mounted | 4455 KiB | 4455 KiB | -0.2% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.extreme/plain/burst | 16.32 ms | 31.33 ms | +4.1% |
| entities-identity-churn-50.extreme/plain/cold | 7.69 ms | 22.64 ms | -14.5% |
| entities-identity-churn-50.extreme/plain/settle | 2.1 µs | 2.6 µs | +15.1% |
| entities-identity-churn-50.extreme/plain/steady | 62.95 ms | 81.28 ms | -8.4% |
| entities-identity-churn-50.extreme/plain/teardown | 368.5 µs | 487.5 µs | -0.6% |
| entities-identity-churn-50.large/compose/burst | 17.69 ms | 23.22 ms | +28.4% |
| entities-identity-churn-50.large/compose/cold | 10.84 ms | 17.06 ms | +22.2% |
| entities-identity-churn-50.large/compose/counts | 106.82 ms | 106.82 ms | +15.3% |
| entities-identity-churn-50.large/compose/settle | 2.3 µs | 3.4 µs | +30.5% |
| entities-identity-churn-50.large/compose/steady | 53.97 ms | 61.90 ms | +25.7% |
| entities-identity-churn-50.large/compose/teardown | 457.7 µs | 721.1 µs | +12.2% |
| entities-identity-churn-50.large/memory/mounted | 1895 KiB | 1895 KiB | -0.4% |
| entities-identity-churn-50.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn-50.large/plain/burst | 5.01 ms | 7.41 ms | +16.6% |
| entities-identity-churn-50.large/plain/cold | 2.42 ms | 4.48 ms | +0.3% |
| entities-identity-churn-50.large/plain/settle | 1.6 µs | 2.2 µs | +20.4% |
| entities-identity-churn-50.large/plain/steady | 23.13 ms | 29.45 ms | +40.7% |
| entities-identity-churn-50.large/plain/teardown | 128.3 µs | 268.3 µs | +29.9% |
| entities-identity-churn-50.medium/compose/burst | 8.65 ms | 11.53 ms | +1.7% |
| entities-identity-churn-50.medium/compose/cold | 6.90 ms | 10.50 ms | +19.0% |
| entities-identity-churn-50.medium/compose/counts | 57.66 ms | 57.66 ms | +3.6% |
| entities-identity-churn-50.medium/compose/settle | 1.1 µs | 3.7 µs | -31.8% |
| entities-identity-churn-50.medium/compose/steady | 25.33 ms | 37.00 ms | -0.5% |
| entities-identity-churn-50.medium/compose/teardown | 285.6 µs | 407.1 µs | +3.9% |
| entities-identity-churn-50.medium/memory/mounted | 1058 KiB | 1058 KiB | +0.0% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 2.63 ms | 4.96 ms | -3.4% |
| entities-identity-churn-50.medium/plain/cold | 1.55 ms | 3.63 ms | +23.6% |
| entities-identity-churn-50.medium/plain/settle | 0.8 µs | 1.2 µs | -34.3% |
| entities-identity-churn-50.medium/plain/steady | 9.56 ms | 12.78 ms | +3.5% |
| entities-identity-churn-50.medium/plain/teardown | 65.2 µs | 114.6 µs | -20.3% |
| entities-identity-churn.extreme/compose/burst | 56.76 ms | 69.95 ms | +8.3% |
| entities-identity-churn.extreme/compose/cold | 31.53 ms | 47.68 ms | +33.8% |
| entities-identity-churn.extreme/compose/counts | 232.79 ms | 232.79 ms | +6.2% |
| entities-identity-churn.extreme/compose/settle | 2.2 µs | 3.3 µs | +6.1% |
| entities-identity-churn.extreme/compose/steady | 88.63 ms | 101.26 ms | -4.3% |
| entities-identity-churn.extreme/compose/teardown | 1.54 ms | 2.86 ms | +5.9% |
| entities-identity-churn.extreme/memory/mounted | 4787 KiB | 4787 KiB | -0.3% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.extreme/plain/burst | 17.83 ms | 26.01 ms | -3.5% |
| entities-identity-churn.extreme/plain/cold | 9.67 ms | 24.66 ms | +11.9% |
| entities-identity-churn.extreme/plain/settle | 1.8 µs | 2.6 µs | -21.7% |
| entities-identity-churn.extreme/plain/steady | 45.83 ms | 53.53 ms | -5.7% |
| entities-identity-churn.extreme/plain/teardown | 489.7 µs | 663.0 µs | +4.4% |
| entities-identity-churn.large/compose/burst | 17.06 ms | 22.59 ms | +47.3% |
| entities-identity-churn.large/compose/cold | 11.26 ms | 20.10 ms | +47.4% |
| entities-identity-churn.large/compose/counts | 97.39 ms | 97.39 ms | +35.6% |
| entities-identity-churn.large/compose/settle | 1.3 µs | 1.8 µs | +13.1% |
| entities-identity-churn.large/compose/steady | 30.93 ms | 39.37 ms | +37.6% |
| entities-identity-churn.large/compose/teardown | 490.1 µs | 802.5 µs | +58.4% |
| entities-identity-churn.large/memory/mounted | 1784 KiB | 1784 KiB | +0.0% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.large/plain/burst | 5.27 ms | 9.02 ms | +39.0% |
| entities-identity-churn.large/plain/cold | 3.69 ms | 7.43 ms | +96.6% |
| entities-identity-churn.large/plain/settle | 1.0 µs | 1.8 µs | -11.0% |
| entities-identity-churn.large/plain/steady | 14.43 ms | 20.48 ms | +38.6% |
| entities-identity-churn.large/plain/teardown | 118.4 µs | 139.6 µs | +41.9% |
| entities-identity-churn.medium/compose/burst | 8.72 ms | 13.90 ms | +7.1% |
| entities-identity-churn.medium/compose/cold | 6.40 ms | 11.27 ms | +20.3% |
| entities-identity-churn.medium/compose/counts | 43.72 ms | 43.72 ms | +13.6% |
| entities-identity-churn.medium/compose/settle | 1.4 µs | 1.9 µs | +20.1% |
| entities-identity-churn.medium/compose/steady | 15.88 ms | 21.14 ms | +15.8% |
| entities-identity-churn.medium/compose/teardown | 266.7 µs | 839.1 µs | +6.0% |
| entities-identity-churn.medium/memory/mounted | 1031 KiB | 1031 KiB | -0.1% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn.medium/plain/burst | 2.50 ms | 3.68 ms | +2.9% |
| entities-identity-churn.medium/plain/cold | 1.34 ms | 2.88 ms | -28.6% |
| entities-identity-churn.medium/plain/settle | 0.9 µs | 1.3 µs | +0.0% |
| entities-identity-churn.medium/plain/steady | 7.71 ms | 10.35 ms | +15.0% |
| entities-identity-churn.medium/plain/teardown | 65.8 µs | 85.8 µs | +9.2% |
| entities-integrated.extreme/compose/burst | 20.96 ms | 27.10 ms | +16.3% |
| entities-integrated.extreme/compose/cold | 121.27 ms | 153.73 ms | +12.4% |
| entities-integrated.extreme/compose/counts | 394.82 ms | 394.82 ms | +42.6% |
| entities-integrated.extreme/compose/settle | 2.0 µs | 3.1 µs | +9.0% |
| entities-integrated.extreme/compose/steady | 107.92 ms | 134.96 ms | +47.2% |
| entities-integrated.extreme/compose/teardown | 61.75 ms | 73.24 ms | +37.1% |
| entities-integrated.extreme/memory/mounted | 44604 KiB | 44604 KiB | -0.0% |
| entities-integrated.extreme/memory/teardown | 16 KiB | 16 KiB | +1500.0% |
| entities-integrated.extreme/plain/burst | 6.79 ms | 10.93 ms | +9.2% |
| entities-integrated.extreme/plain/cold | 24.13 ms | 52.19 ms | +33.6% |
| entities-integrated.extreme/plain/settle | 2.1 µs | 2.5 µs | +51.3% |
| entities-integrated.extreme/plain/steady | 33.69 ms | 58.03 ms | +36.9% |
| entities-integrated.extreme/plain/teardown | 27.78 ms | 29.78 ms | +23.3% |
| entities-integrated.large/compose/burst | 9.30 ms | 10.59 ms | -7.7% |
| entities-integrated.large/compose/cold | 46.10 ms | 52.19 ms | +22.0% |
| entities-integrated.large/compose/counts | 143.49 ms | 143.49 ms | -10.2% |
| entities-integrated.large/compose/settle | 1.5 µs | 2.4 µs | -15.7% |
| entities-integrated.large/compose/steady | 45.16 ms | 51.55 ms | -14.0% |
| entities-integrated.large/compose/teardown | 15.17 ms | 16.59 ms | -7.2% |
| entities-integrated.large/memory/mounted | 18365 KiB | 18365 KiB | -0.0% |
| entities-integrated.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.large/plain/burst | 3.10 ms | 5.96 ms | -12.6% |
| entities-integrated.large/plain/cold | 10.23 ms | 18.71 ms | -20.2% |
| entities-integrated.large/plain/settle | 1.2 µs | 1.9 µs | -30.2% |
| entities-integrated.large/plain/steady | 14.74 ms | 21.56 ms | -0.4% |
| entities-integrated.large/plain/teardown | 5.95 ms | 8.12 ms | -0.2% |
| entities-integrated.medium/compose/burst | 7.29 ms | 12.70 ms | +41.9% |
| entities-integrated.medium/compose/cold | 18.64 ms | 29.75 ms | +41.1% |
| entities-integrated.medium/compose/counts | 95.77 ms | 95.77 ms | +61.7% |
| entities-integrated.medium/compose/settle | 1.5 µs | 1.8 µs | +67.4% |
| entities-integrated.medium/compose/steady | 38.92 ms | 47.83 ms | +57.5% |
| entities-integrated.medium/compose/teardown | 7.21 ms | 8.02 ms | +52.8% |
| entities-integrated.medium/memory/mounted | 9979 KiB | 9979 KiB | +0.0% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.medium/plain/burst | 3.07 ms | 6.32 ms | +122.7% |
| entities-integrated.medium/plain/cold | 7.55 ms | 13.55 ms | +144.6% |
| entities-integrated.medium/plain/settle | 2.2 µs | 3.3 µs | +103.1% |
| entities-integrated.medium/plain/steady | 13.10 ms | 21.80 ms | +74.5% |
| entities-integrated.medium/plain/teardown | 3.32 ms | 4.85 ms | +107.4% |
| entities-relevance-saturated.extreme/compose/burst | 88.95 ms | 116.17 ms | +13.8% |
| entities-relevance-saturated.extreme/compose/cold | 30.20 ms | 40.89 ms | +17.6% |
| entities-relevance-saturated.extreme/compose/counts | 252.12 ms | 252.12 ms | +13.6% |
| entities-relevance-saturated.extreme/compose/settle | 2.3 µs | 2.6 µs | +8.4% |
| entities-relevance-saturated.extreme/compose/steady | 48.70 ms | 89.57 ms | +14.9% |
| entities-relevance-saturated.extreme/compose/teardown | 13.99 ms | 15.38 ms | +1.1% |
| entities-relevance-saturated.extreme/memory/mounted | 13342 KiB | 13342 KiB | +0.2% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 18.19 ms | 26.60 ms | -8.8% |
| entities-relevance-saturated.extreme/plain/cold | 12.65 ms | 22.69 ms | +6.3% |
| entities-relevance-saturated.extreme/plain/settle | 2.0 µs | 2.6 µs | +8.2% |
| entities-relevance-saturated.extreme/plain/steady | 95.33 ms | 118.40 ms | -0.2% |
| entities-relevance-saturated.extreme/plain/teardown | 3.11 ms | 4.00 ms | -6.7% |
| entities-relevance-saturated.large/compose/burst | 29.47 ms | 43.18 ms | +1.3% |
| entities-relevance-saturated.large/compose/cold | 11.46 ms | 23.35 ms | +11.9% |
| entities-relevance-saturated.large/compose/counts | 101.90 ms | 101.90 ms | +6.4% |
| entities-relevance-saturated.large/compose/settle | 1.8 µs | 2.3 µs | +13.4% |
| entities-relevance-saturated.large/compose/steady | 16.74 ms | 26.55 ms | +1.1% |
| entities-relevance-saturated.large/compose/teardown | 3.32 ms | 4.24 ms | -1.2% |
| entities-relevance-saturated.large/memory/mounted | 5357 KiB | 5357 KiB | +0.0% |
| entities-relevance-saturated.large/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| entities-relevance-saturated.large/plain/burst | 6.64 ms | 7.92 ms | +6.6% |
| entities-relevance-saturated.large/plain/cold | 5.14 ms | 9.53 ms | +10.8% |
| entities-relevance-saturated.large/plain/settle | 1.9 µs | 2.5 µs | +36.0% |
| entities-relevance-saturated.large/plain/steady | 36.11 ms | 42.82 ms | +4.1% |
| entities-relevance-saturated.large/plain/teardown | 1.36 ms | 1.45 ms | +28.1% |
| entities-relevance-saturated.medium/compose/burst | 12.37 ms | 15.06 ms | +10.4% |
| entities-relevance-saturated.medium/compose/cold | 5.23 ms | 7.34 ms | +3.6% |
| entities-relevance-saturated.medium/compose/counts | 34.05 ms | 34.05 ms | +6.3% |
| entities-relevance-saturated.medium/compose/settle | 1.5 µs | 1.7 µs | +24.8% |
| entities-relevance-saturated.medium/compose/steady | 8.49 ms | 11.66 ms | +18.7% |
| entities-relevance-saturated.medium/compose/teardown | 1.09 ms | 1.49 ms | -0.6% |
| entities-relevance-saturated.medium/memory/mounted | 2666 KiB | 2666 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.medium/plain/burst | 2.28 ms | 3.78 ms | -11.7% |
| entities-relevance-saturated.medium/plain/cold | 1.54 ms | 3.42 ms | -24.5% |
| entities-relevance-saturated.medium/plain/settle | 1.1 µs | 1.4 µs | +21.8% |
| entities-relevance-saturated.medium/plain/steady | 14.62 ms | 20.25 ms | +20.8% |
| entities-relevance-saturated.medium/plain/teardown | 385.1 µs | 525.6 µs | +10.5% |
| entities-relevance-sweep.extreme/compose/burst | 127.54 ms | 139.28 ms | +0.6% |
| entities-relevance-sweep.extreme/compose/cold | 29.55 ms | 46.72 ms | -20.5% |
| entities-relevance-sweep.extreme/compose/counts | 368.29 ms | 368.29 ms | +13.3% |
| entities-relevance-sweep.extreme/compose/settle | 2.6 µs | 2.9 µs | +17.3% |
| entities-relevance-sweep.extreme/compose/steady | 141.47 ms | 156.99 ms | +33.7% |
| entities-relevance-sweep.extreme/compose/teardown | 14.22 ms | 16.66 ms | +10.2% |
| entities-relevance-sweep.extreme/memory/mounted | 13642 KiB | 13642 KiB | +0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entities-relevance-sweep.extreme/plain/burst | 34.62 ms | 55.98 ms | +40.6% |
| entities-relevance-sweep.extreme/plain/cold | 8.46 ms | 20.51 ms | -35.9% |
| entities-relevance-sweep.extreme/plain/settle | 2.4 µs | 3.0 µs | +16.6% |
| entities-relevance-sweep.extreme/plain/steady | 29.45 ms | 46.26 ms | +18.5% |
| entities-relevance-sweep.extreme/plain/teardown | 3.28 ms | 4.43 ms | -14.1% |
| entities-relevance-sweep.large/compose/burst | 50.60 ms | 63.65 ms | +30.9% |
| entities-relevance-sweep.large/compose/cold | 11.82 ms | 28.92 ms | -6.6% |
| entities-relevance-sweep.large/compose/counts | 156.39 ms | 156.39 ms | +19.5% |
| entities-relevance-sweep.large/compose/settle | 2.0 µs | 3.0 µs | +14.7% |
| entities-relevance-sweep.large/compose/steady | 48.58 ms | 66.67 ms | +7.8% |
| entities-relevance-sweep.large/compose/teardown | 3.67 ms | 5.06 ms | +6.6% |
| entities-relevance-sweep.large/memory/mounted | 5454 KiB | 5454 KiB | -0.3% |
| entities-relevance-sweep.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-relevance-sweep.large/plain/burst | 12.82 ms | 18.39 ms | +7.4% |
| entities-relevance-sweep.large/plain/cold | 3.86 ms | 8.55 ms | -10.4% |
| entities-relevance-sweep.large/plain/settle | 1.7 µs | 2.2 µs | +10.3% |
| entities-relevance-sweep.large/plain/steady | 11.41 ms | 19.12 ms | +0.4% |
| entities-relevance-sweep.large/plain/teardown | 1.32 ms | 1.47 ms | +39.2% |
| entities-relevance-sweep.medium/compose/burst | 24.80 ms | 32.49 ms | +37.7% |
| entities-relevance-sweep.medium/compose/cold | 5.99 ms | 15.49 ms | +44.3% |
| entities-relevance-sweep.medium/compose/counts | 87.01 ms | 87.01 ms | +42.8% |
| entities-relevance-sweep.medium/compose/settle | 2.0 µs | 2.6 µs | +60.0% |
| entities-relevance-sweep.medium/compose/steady | 23.80 ms | 33.87 ms | +38.0% |
| entities-relevance-sweep.medium/compose/teardown | 1.53 ms | 1.66 ms | +49.4% |
| entities-relevance-sweep.medium/memory/mounted | 2723 KiB | 2723 KiB | +0.0% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 6.99 ms | 10.87 ms | +35.7% |
| entities-relevance-sweep.medium/plain/cold | 1.92 ms | 5.49 ms | +40.4% |
| entities-relevance-sweep.medium/plain/settle | 1.5 µs | 2.5 µs | +32.2% |
| entities-relevance-sweep.medium/plain/steady | 5.70 ms | 8.85 ms | +29.9% |
| entities-relevance-sweep.medium/plain/teardown | 612.6 µs | 867.2 µs | +75.1% |
| entity-labels-sparse.extreme/compose/burst | 31.26 ms | 33.13 ms | +2.8% |
| entity-labels-sparse.extreme/compose/cold | 24.39 ms | 34.33 ms | +5.5% |
| entity-labels-sparse.extreme/compose/counts | 91.39 ms | 91.39 ms | +3.7% |
| entity-labels-sparse.extreme/compose/settle | 1.7 µs | 2.0 µs | -18.9% |
| entity-labels-sparse.extreme/compose/steady | 3.86 ms | 5.50 ms | -6.2% |
| entity-labels-sparse.extreme/compose/teardown | 13.21 ms | 13.83 ms | +7.2% |
| entity-labels-sparse.extreme/memory/mounted | 12523 KiB | 12523 KiB | -0.1% |
| entity-labels-sparse.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.extreme/plain/burst | 9.62 ms | 14.76 ms | +4.9% |
| entity-labels-sparse.extreme/plain/cold | 10.49 ms | 14.83 ms | +18.5% |
| entity-labels-sparse.extreme/plain/settle | 1.0 µs | 1.3 µs | -37.6% |
| entity-labels-sparse.extreme/plain/steady | 843.4 µs | 1.07 ms | -18.0% |
| entity-labels-sparse.extreme/plain/teardown | 6.44 ms | 7.04 ms | +2.5% |
| entity-labels-sparse.large/compose/burst | 13.02 ms | 17.27 ms | +1.8% |
| entity-labels-sparse.large/compose/cold | 12.27 ms | 15.27 ms | +18.4% |
| entity-labels-sparse.large/compose/counts | 42.68 ms | 42.68 ms | +5.6% |
| entity-labels-sparse.large/compose/settle | 1.2 µs | 1.6 µs | -26.8% |
| entity-labels-sparse.large/compose/steady | 2.00 ms | 2.21 ms | -2.6% |
| entity-labels-sparse.large/compose/teardown | 4.51 ms | 5.22 ms | +6.5% |
| entity-labels-sparse.large/memory/mounted | 6494 KiB | 6494 KiB | -0.2% |
| entity-labels-sparse.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entity-labels-sparse.large/plain/burst | 4.77 ms | 5.91 ms | -7.7% |
| entity-labels-sparse.large/plain/cold | 3.91 ms | 6.37 ms | -10.2% |
| entity-labels-sparse.large/plain/settle | 0.8 µs | 1.2 µs | -25.9% |
| entity-labels-sparse.large/plain/steady | 458.0 µs | 530.1 µs | -2.2% |
| entity-labels-sparse.large/plain/teardown | 1.94 ms | 2.05 ms | -3.6% |
| entity-labels-sparse.medium/compose/burst | 3.03 ms | 4.05 ms | -32.9% |
| entity-labels-sparse.medium/compose/cold | 2.18 ms | 4.07 ms | -36.3% |
| entity-labels-sparse.medium/compose/counts | 8.46 ms | 8.46 ms | -52.5% |
| entity-labels-sparse.medium/compose/settle | 0.6 µs | 0.7 µs | -8.2% |
| entity-labels-sparse.medium/compose/steady | 519.5 µs | 582.5 µs | -31.8% |
| entity-labels-sparse.medium/compose/teardown | 805.2 µs | 912.4 µs | -27.1% |
| entity-labels-sparse.medium/memory/mounted | 2876 KiB | 2876 KiB | +0.3% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.medium/plain/burst | 863.9 µs | 1.77 ms | -24.1% |
| entity-labels-sparse.medium/plain/cold | 715.8 µs | 1.31 ms | -40.6% |
| entity-labels-sparse.medium/plain/settle | 0.4 µs | 0.5 µs | -33.3% |
| entity-labels-sparse.medium/plain/steady | 127.9 µs | 137.2 µs | -20.7% |
| entity-labels-sparse.medium/plain/teardown | 346.1 µs | 420.3 µs | -16.5% |
| entity-labels.extreme/compose/burst | 35.53 ms | 47.55 ms | +28.0% |
| entity-labels.extreme/compose/cold | 28.34 ms | 38.62 ms | +38.9% |
| entity-labels.extreme/compose/counts | 154.63 ms | 154.63 ms | +54.3% |
| entity-labels.extreme/compose/settle | 2.1 µs | 4.0 µs | +41.4% |
| entity-labels.extreme/compose/steady | 34.44 ms | 41.55 ms | +62.3% |
| entity-labels.extreme/compose/teardown | 15.08 ms | 18.65 ms | +23.2% |
| entity-labels.extreme/memory/mounted | 13220 KiB | 13220 KiB | +0.0% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.extreme/plain/burst | 9.91 ms | 15.31 ms | +34.4% |
| entity-labels.extreme/plain/cold | 7.31 ms | 16.94 ms | +7.3% |
| entity-labels.extreme/plain/settle | 1.5 µs | 2.6 µs | +40.3% |
| entity-labels.extreme/plain/steady | 1.03 ms | 1.45 ms | +24.4% |
| entity-labels.extreme/plain/teardown | 6.68 ms | 7.29 ms | +16.3% |
| entity-labels.large/compose/burst | 14.28 ms | 19.75 ms | -6.4% |
| entity-labels.large/compose/cold | 13.72 ms | 18.75 ms | +17.0% |
| entity-labels.large/compose/counts | 60.13 ms | 60.13 ms | +2.9% |
| entity-labels.large/compose/settle | 1.4 µs | 1.7 µs | -28.2% |
| entity-labels.large/compose/steady | 13.93 ms | 18.31 ms | +15.4% |
| entity-labels.large/compose/teardown | 5.07 ms | 5.29 ms | +2.7% |
| entity-labels.large/memory/mounted | 6870 KiB | 6870 KiB | -0.1% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.large/plain/burst | 4.58 ms | 5.97 ms | +1.7% |
| entity-labels.large/plain/cold | 3.08 ms | 6.74 ms | -22.2% |
| entity-labels.large/plain/settle | 0.9 µs | 1.3 µs | -31.5% |
| entity-labels.large/plain/steady | 463.7 µs | 491.2 µs | -1.5% |
| entity-labels.large/plain/teardown | 1.97 ms | 2.64 ms | -3.9% |
| entity-labels.medium/compose/burst | 6.53 ms | 9.61 ms | +53.6% |
| entity-labels.medium/compose/cold | 5.98 ms | 9.14 ms | +61.3% |
| entity-labels.medium/compose/counts | 29.92 ms | 29.92 ms | +51.8% |
| entity-labels.medium/compose/settle | 1.4 µs | 2.1 µs | +36.4% |
| entity-labels.medium/compose/steady | 7.28 ms | 8.04 ms | +64.0% |
| entity-labels.medium/compose/teardown | 1.75 ms | 1.98 ms | +30.6% |
| entity-labels.medium/memory/mounted | 3041 KiB | 3041 KiB | -0.5% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.48 ms | 2.32 ms | -10.4% |
| entity-labels.medium/plain/cold | 2.41 ms | 4.65 ms | +79.7% |
| entity-labels.medium/plain/settle | 0.6 µs | 0.9 µs | -35.3% |
| entity-labels.medium/plain/steady | 222.3 µs | 246.0 µs | +18.9% |
| entity-labels.medium/plain/teardown | 550.6 µs | 886.2 µs | +10.5% |
| events/compose | 12.88 ms | 15.80 ms | -1.0% |
| events/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| events/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| events/plain | 10.94 ms | 14.88 ms | -0.2% |
| inspector.extreme/compose/burst | 8.15 ms | 8.45 ms | -4.8% |
| inspector.extreme/compose/cold | 21.65 ms | 28.98 ms | +7.5% |
| inspector.extreme/compose/counts | 36.24 ms | 36.24 ms | -2.4% |
| inspector.extreme/compose/settle | 1.3 µs | 1.8 µs | -3.6% |
| inspector.extreme/compose/steady | 234.9 µs | 274.3 µs | -3.4% |
| inspector.extreme/compose/teardown | 2.83 ms | 3.22 ms | -0.7% |
| inspector.extreme/memory/mounted | 18523 KiB | 18523 KiB | +0.0% |
| inspector.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| inspector.extreme/plain/burst | 1.76 ms | 2.22 ms | +2.6% |
| inspector.extreme/plain/cold | 8.21 ms | 11.18 ms | +8.9% |
| inspector.extreme/plain/settle | 0.8 µs | 1.2 µs | +12.1% |
| inspector.extreme/plain/steady | 77.4 µs | 101.5 µs | +5.5% |
| inspector.extreme/plain/teardown | 5.50 ms | 5.93 ms | -6.3% |
| inspector.large/compose/burst | 2.99 ms | 3.44 ms | -6.2% |
| inspector.large/compose/cold | 6.84 ms | 10.45 ms | +8.5% |
| inspector.large/compose/counts | 14.75 ms | 14.75 ms | +4.9% |
| inspector.large/compose/settle | 1.1 µs | 1.3 µs | +52.6% |
| inspector.large/compose/steady | 184.9 µs | 210.9 µs | +3.6% |
| inspector.large/compose/teardown | 1.12 ms | 1.67 ms | +19.0% |
| inspector.large/memory/mounted | 6591 KiB | 6591 KiB | +0.0% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 619.9 µs | 748.4 µs | +7.4% |
| inspector.large/plain/cold | 3.22 ms | 5.37 ms | +17.3% |
| inspector.large/plain/settle | 0.6 µs | 0.8 µs | +27.5% |
| inspector.large/plain/steady | 71.8 µs | 91.1 µs | +40.3% |
| inspector.large/plain/teardown | 1.80 ms | 2.01 ms | +33.1% |
| inspector.medium/compose/burst | 762.2 µs | 808.0 µs | -32.0% |
| inspector.medium/compose/cold | 1.10 ms | 2.28 ms | -40.1% |
| inspector.medium/compose/counts | 2.54 ms | 2.54 ms | -33.2% |
| inspector.medium/compose/settle | 0.4 µs | 0.5 µs | -18.0% |
| inspector.medium/compose/steady | 109.5 µs | 132.2 µs | -33.6% |
| inspector.medium/compose/teardown | 247.6 µs | 362.1 µs | -24.2% |
| inspector.medium/memory/mounted | 1882 KiB | 1882 KiB | +0.0% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 139.6 µs | 158.9 µs | -29.4% |
| inspector.medium/plain/cold | 721.9 µs | 1.49 ms | -8.5% |
| inspector.medium/plain/settle | 0.3 µs | 0.4 µs | -10.0% |
| inspector.medium/plain/steady | 36.2 µs | 38.9 µs | -25.2% |
| inspector.medium/plain/teardown | 217.3 µs | 270.6 µs | -22.7% |
| keyed-append/compose | 1.12 ms | 1.62 ms | +7.3% |
| keyed-append/memory/mounted | 2257 KiB | 2257 KiB | -0.4% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-append/plain | 1.46 ms | 2.10 ms | +14.9% |
| keyed-insert/compose | 2.69 ms | 3.09 ms | +74.8% |
| keyed-insert/memory/mounted | 2257 KiB | 2257 KiB | +0.4% |
| keyed-insert/memory/teardown | 8 KiB | 8 KiB | +700.0% |
| keyed-insert/plain | 1.69 ms | 2.14 ms | +39.9% |
| keyed-prepend/compose | 4.34 ms | 4.91 ms | +2.8% |
| keyed-prepend/memory/mounted | 2249 KiB | 2249 KiB | +0.0% |
| keyed-prepend/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-prepend/plain | 1.93 ms | 2.47 ms | +3.6% |
| keyed-remove/compose | 1.99 ms | 2.33 ms | +2.6% |
| keyed-remove/memory/mounted | 2261 KiB | 2261 KiB | +0.4% |
| keyed-remove/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-remove/plain | 1.55 ms | 1.70 ms | +24.9% |
| keyed-replace/compose | 50.70 ms | 56.06 ms | +2.9% |
| keyed-replace/memory/mounted | 2293 KiB | 2293 KiB | -0.3% |
| keyed-replace/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-replace/plain | 30.24 ms | 33.21 ms | +4.2% |
| keyed-reverse/compose | 3.08 ms | 3.19 ms | +84.8% |
| keyed-reverse/memory/mounted | 2253 KiB | 2253 KiB | +0.0% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-reverse/plain | 1.37 ms | 1.53 ms | +37.4% |
| keyed-rotate/compose | 3.25 ms | 3.31 ms | +26.3% |
| keyed-rotate/memory/mounted | 2262 KiB | 2262 KiB | +0.4% |
| keyed-rotate/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| keyed-rotate/plain | 1.37 ms | 1.50 ms | +11.6% |
| keyed-shuffle/compose | 1.52 ms | 1.54 ms | -40.3% |
| keyed-shuffle/memory/mounted | 2253 KiB | 2253 KiB | +0.0% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 874.5 µs | 1.06 ms | -24.0% |
| mount-cycles/compose | 20.60 ms | 26.87 ms | -8.4% |
| mount-cycles/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | — |
| mount-cycles/plain | 17.70 ms | 19.32 ms | +4.6% |
| mount-dispose/compose | 8.29 ms | 11.42 ms | +9.7% |
| mount-dispose/memory/mounted | 1 KiB | 1 KiB | -50.0% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| mount-dispose/plain | 6.35 ms | 8.59 ms | -1.1% |
| ordered-window-scroll/compose | 217.4 µs | 233.3 µs | +8.6% |
| ordered-window-scroll/memory/mounted | 1179 KiB | 1179 KiB | +0.0% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/compose | 5.47 ms | 5.85 ms | -31.5% |
| projection-keyed-append-500/memory/mounted | 3354 KiB | 3354 KiB | -0.2% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/plain | 1.56 ms | 2.08 ms | -18.0% |
| projection-observe-100/compose | 1.13 ms | 1.79 ms | -1.0% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 1.47 ms | 1.64 ms | +37.6% |
| projection-selection-500/memory/mounted | 4341 KiB | 4341 KiB | +0.0% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/plain | 197.5 µs | 213.5 µs | +31.1% |
| scene-2d.extreme/compose/burst | 25.05 ms | 40.68 ms | +8.4% |
| scene-2d.extreme/compose/cold | 13.27 ms | 21.26 ms | +77.3% |
| scene-2d.extreme/compose/counts | 221.73 ms | 221.73 ms | +25.2% |
| scene-2d.extreme/compose/settle | 2.1 µs | 2.7 µs | +93.0% |
| scene-2d.extreme/compose/steady | 92.18 ms | 105.84 ms | +27.9% |
| scene-2d.extreme/compose/teardown | 1.31 ms | 1.94 ms | +47.8% |
| scene-2d.extreme/memory/mounted | 10177 KiB | 10177 KiB | -0.1% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.extreme/plain/burst | 9.93 ms | 16.56 ms | +24.1% |
| scene-2d.extreme/plain/cold | 1.61 ms | 3.23 ms | +2.5% |
| scene-2d.extreme/plain/settle | 2.0 µs | 2.8 µs | +62.4% |
| scene-2d.extreme/plain/steady | 51.82 ms | 60.72 ms | +23.6% |
| scene-2d.extreme/plain/teardown | 610.7 µs | 779.0 µs | +50.2% |
| scene-2d.large/compose/burst | 27.46 ms | 32.73 ms | +12.0% |
| scene-2d.large/compose/cold | 4.99 ms | 8.26 ms | +8.4% |
| scene-2d.large/compose/counts | 167.24 ms | 167.24 ms | +4.5% |
| scene-2d.large/compose/settle | 1.9 µs | 2.4 µs | +10.0% |
| scene-2d.large/compose/steady | 73.79 ms | 91.32 ms | +0.7% |
| scene-2d.large/compose/teardown | 1.07 ms | 1.45 ms | +4.1% |
| scene-2d.large/memory/mounted | 4200 KiB | 4200 KiB | -0.2% |
| scene-2d.large/memory/teardown | 1 KiB | 1 KiB | — |
| scene-2d.large/plain/burst | 8.62 ms | 13.17 ms | +11.6% |
| scene-2d.large/plain/cold | 1.94 ms | 3.46 ms | +2.8% |
| scene-2d.large/plain/settle | 1.7 µs | 1.9 µs | +24.6% |
| scene-2d.large/plain/steady | 46.10 ms | 47.86 ms | +8.1% |
| scene-2d.large/plain/teardown | 530.1 µs | 706.4 µs | +14.2% |
| scene-2d.medium/compose/burst | 21.68 ms | 31.97 ms | +23.8% |
| scene-2d.medium/compose/cold | 4.27 ms | 11.57 ms | +51.2% |
| scene-2d.medium/compose/counts | 156.91 ms | 156.91 ms | +26.8% |
| scene-2d.medium/compose/settle | 1.9 µs | 2.3 µs | +72.8% |
| scene-2d.medium/compose/steady | 70.34 ms | 74.10 ms | +40.2% |
| scene-2d.medium/compose/teardown | 1.10 ms | 1.33 ms | +57.8% |
| scene-2d.medium/memory/mounted | 2319 KiB | 2319 KiB | +0.0% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 8.39 ms | 10.39 ms | +70.7% |
| scene-2d.medium/plain/cold | 1.40 ms | 2.78 ms | -19.3% |
| scene-2d.medium/plain/settle | 1.8 µs | 2.9 µs | +59.9% |
| scene-2d.medium/plain/steady | 41.16 ms | 43.34 ms | +24.9% |
| scene-2d.medium/plain/teardown | 496.2 µs | 700.8 µs | +21.8% |
| scene-3d/compose | 9.92 ms | 12.32 ms | +52.7% |
| scene-3d/memory/mounted | 1358 KiB | 1358 KiB | -0.1% |
| scene-3d/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-3d/plain | 4.29 ms | 4.98 ms | +47.1% |
| session-cycle.extreme/compose/burst | 122.56 ms | 207.66 ms | -13.8% |
| session-cycle.extreme/compose/cold | 4.8 µs | 6.6 µs | +4.7% |
| session-cycle.extreme/compose/counts | 341.93 ms | 341.93 ms | +23.3% |
| session-cycle.extreme/compose/settle | 2.2 µs | 2.8 µs | -1.9% |
| session-cycle.extreme/compose/steady | 220.95 ms | 274.00 ms | +31.7% |
| session-cycle.extreme/compose/teardown | 2.5 µs | 2.7 µs | +19.3% |
| session-cycle.extreme/memory/mounted | 10 KiB | 10 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| session-cycle.extreme/plain/burst | 145.16 ms | 153.52 ms | +11.9% |
| session-cycle.extreme/plain/cold | 4.6 µs | 6.9 µs | +5.3% |
| session-cycle.extreme/plain/settle | 2.5 µs | 3.0 µs | -3.4% |
| session-cycle.extreme/plain/steady | 204.72 ms | 270.11 ms | +16.3% |
| session-cycle.extreme/plain/teardown | 2.8 µs | 3.5 µs | +31.0% |
| session-cycle.large/compose/burst | 44.74 ms | 79.42 ms | +12.7% |
| session-cycle.large/compose/cold | 4.2 µs | 6.8 µs | +9.8% |
| session-cycle.large/compose/counts | 126.57 ms | 126.57 ms | -2.4% |
| session-cycle.large/compose/settle | 1.9 µs | 2.2 µs | +5.1% |
| session-cycle.large/compose/steady | 88.27 ms | 100.38 ms | +35.2% |
| session-cycle.large/compose/teardown | 2.4 µs | 2.9 µs | +21.5% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | +100.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 53.58 ms | 66.31 ms | +18.2% |
| session-cycle.large/plain/cold | 4.3 µs | 5.9 µs | +14.3% |
| session-cycle.large/plain/settle | 1.9 µs | 2.9 µs | -6.0% |
| session-cycle.large/plain/steady | 64.95 ms | 103.09 ms | +27.9% |
| session-cycle.large/plain/teardown | 2.0 µs | 2.6 µs | +6.2% |
| session-cycle.medium/compose/burst | 12.45 ms | 19.71 ms | +26.3% |
| session-cycle.medium/compose/cold | 2.9 µs | 5.7 µs | -16.5% |
| session-cycle.medium/compose/counts | 38.55 ms | 38.55 ms | +4.6% |
| session-cycle.medium/compose/settle | 1.4 µs | 1.9 µs | +3.4% |
| session-cycle.medium/compose/steady | 19.57 ms | 27.57 ms | -3.0% |
| session-cycle.medium/compose/teardown | 1.3 µs | 1.8 µs | +1.5% |
| session-cycle.medium/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.medium/memory/teardown | 1 KiB | 1 KiB | — |
| session-cycle.medium/plain/burst | 12.29 ms | 15.64 ms | +9.9% |
| session-cycle.medium/plain/cold | 3.2 µs | 8.6 µs | -5.8% |
| session-cycle.medium/plain/settle | 1.5 µs | 1.9 µs | +8.0% |
| session-cycle.medium/plain/steady | 15.54 ms | 25.06 ms | +4.4% |
| session-cycle.medium/plain/teardown | 1.5 µs | 1.8 µs | +30.3% |
| spatial-scene.extreme/compose/burst | 128.24 ms | 136.92 ms | +9.3% |
| spatial-scene.extreme/compose/cold | 10.27 ms | 26.18 ms | -40.5% |
| spatial-scene.extreme/compose/counts | 216.30 ms | 216.30 ms | -3.4% |
| spatial-scene.extreme/compose/settle | 2.1 µs | 2.5 µs | +19.6% |
| spatial-scene.extreme/compose/steady | 53.36 ms | 61.15 ms | -5.1% |
| spatial-scene.extreme/compose/teardown | 3.90 ms | 4.93 ms | -1.4% |
| spatial-scene.extreme/memory/mounted | 6633 KiB | 6633 KiB | -19.4% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.extreme/plain/burst | 53.25 ms | 64.42 ms | -0.9% |
| spatial-scene.extreme/plain/cold | 3.53 ms | 8.96 ms | +23.5% |
| spatial-scene.extreme/plain/settle | 1.8 µs | 2.6 µs | -15.6% |
| spatial-scene.extreme/plain/steady | 82.64 ms | 93.81 ms | +12.2% |
| spatial-scene.extreme/plain/teardown | 1.53 ms | 1.93 ms | -7.4% |
| spatial-scene.large/compose/burst | 32.73 ms | 37.89 ms | +8.8% |
| spatial-scene.large/compose/cold | 3.75 ms | 7.49 ms | +29.2% |
| spatial-scene.large/compose/counts | 63.79 ms | 63.79 ms | +12.7% |
| spatial-scene.large/compose/settle | 1.6 µs | 1.9 µs | +20.0% |
| spatial-scene.large/compose/steady | 17.17 ms | 19.91 ms | +20.7% |
| spatial-scene.large/compose/teardown | 882.1 µs | 1.17 ms | +32.1% |
| spatial-scene.large/memory/mounted | 1861 KiB | 1861 KiB | -0.4% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.large/plain/burst | 14.19 ms | 16.65 ms | +20.9% |
| spatial-scene.large/plain/cold | 966.5 µs | 2.37 ms | -0.4% |
| spatial-scene.large/plain/settle | 1.6 µs | 1.8 µs | +28.6% |
| spatial-scene.large/plain/steady | 22.00 ms | 24.11 ms | +23.5% |
| spatial-scene.large/plain/teardown | 279.4 µs | 428.1 µs | +9.7% |
| spatial-scene.medium/compose/burst | 12.94 ms | 15.38 ms | +59.0% |
| spatial-scene.medium/compose/cold | 1.23 ms | 2.45 ms | +50.6% |
| spatial-scene.medium/compose/counts | 32.10 ms | 32.10 ms | +35.2% |
| spatial-scene.medium/compose/settle | 0.8 µs | 1.2 µs | -16.4% |
| spatial-scene.medium/compose/steady | 9.97 ms | 12.99 ms | +53.4% |
| spatial-scene.medium/compose/teardown | 291.7 µs | 372.9 µs | +43.8% |
| spatial-scene.medium/memory/mounted | 731 KiB | 731 KiB | -0.9% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 3.81 ms | 7.16 ms | +34.4% |
| spatial-scene.medium/plain/cold | 428.3 µs | 835.7 µs | +57.3% |
| spatial-scene.medium/plain/settle | 0.8 µs | 1.0 µs | -31.8% |
| spatial-scene.medium/plain/steady | 9.08 ms | 10.13 ms | +35.0% |
| spatial-scene.medium/plain/teardown | 110.9 µs | 389.8 µs | +59.9% |
| status-panel/compose | 431.6 µs | 510.6 µs | -9.8% |
| status-panel/memory/mounted | 51 KiB | 51 KiB | +0.0% |
| status-panel/memory/teardown | 1 KiB | 1 KiB | — |
| status-panel/plain | 230.6 µs | 318.5 µs | +30.2% |
| unwind/compose | 5.64 ms | 7.88 ms | +36.5% |
| unwind/memory/mounted | 0 KiB | 0 KiB | — |
| unwind/memory/teardown | 0 KiB | 0 KiB | — |
| unwind/plain | 3.94 ms | 6.20 ms | +33.9% |
| update-batched/compose | 2.97 ms | 3.20 ms | +43.2% |
| update-batched/memory/mounted | 1982 KiB | 1982 KiB | -0.5% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-batched/plain | 998.4 µs | 1.10 ms | +36.0% |
| update-fanout/compose | 895.7 µs | 917.1 µs | -30.2% |
| update-fanout/memory/mounted | 1903 KiB | 1903 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-fanout/plain | 499.5 µs | 508.9 µs | -25.1% |
| update-leaf/compose | 44.2 µs | 49.9 µs | -2.5% |
| update-leaf/memory/mounted | 2963 KiB | 2963 KiB | +0.3% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-leaf/plain | 17.5 µs | 27.9 µs | -2.0% |
| update-repeated/compose | 267.3 µs | 286.7 µs | +25.0% |
| update-repeated/memory/mounted | 17 KiB | 17 KiB | -32.0% |
| update-repeated/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-repeated/plain | 40.9 µs | 51.5 µs | +14.9% |
| virtual-filtered-list.extreme/compose/burst | 470.87 ms | 519.25 ms | -27.2% |
| virtual-filtered-list.extreme/compose/cold | 289.94 ms | 305.28 ms | -24.0% |
| virtual-filtered-list.extreme/compose/counts | 747.68 ms | 747.68 ms | -29.3% |
| virtual-filtered-list.extreme/compose/settle | 2.0 µs | 2.6 µs | -12.4% |
| virtual-filtered-list.extreme/compose/steady | 6.86 ms | 9.28 ms | -23.6% |
| virtual-filtered-list.extreme/compose/teardown | 421.8 µs | 553.3 µs | -25.2% |
| virtual-filtered-list.extreme/memory/mounted | 29063 KiB | 29063 KiB | +0.0% |
| virtual-filtered-list.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| virtual-filtered-list.extreme/plain/burst | 427.51 ms | 446.17 ms | -27.2% |
| virtual-filtered-list.extreme/plain/cold | 269.29 ms | 281.59 ms | -26.1% |
| virtual-filtered-list.extreme/plain/settle | 2.2 µs | 2.3 µs | -14.9% |
| virtual-filtered-list.extreme/plain/steady | 6.45 ms | 7.16 ms | -31.8% |
| virtual-filtered-list.extreme/plain/teardown | 129.5 µs | 219.9 µs | -14.3% |
| virtual-filtered-list.large/compose/burst | 129.29 ms | 135.20 ms | +1.4% |
| virtual-filtered-list.large/compose/cold | 72.26 ms | 75.41 ms | -3.8% |
| virtual-filtered-list.large/compose/counts | 218.41 ms | 218.41 ms | -1.3% |
| virtual-filtered-list.large/compose/settle | 2.4 µs | 2.8 µs | +15.7% |
| virtual-filtered-list.large/compose/steady | 13.67 ms | 15.68 ms | +34.5% |
| virtual-filtered-list.large/compose/teardown | 380.4 µs | 391.8 µs | +7.7% |
| virtual-filtered-list.large/memory/mounted | 6502 KiB | 6502 KiB | -0.2% |
| virtual-filtered-list.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| virtual-filtered-list.large/plain/burst | 111.97 ms | 117.91 ms | -1.8% |
| virtual-filtered-list.large/plain/cold | 70.41 ms | 76.95 ms | -1.4% |
| virtual-filtered-list.large/plain/settle | 2.2 µs | 2.9 µs | -0.9% |
| virtual-filtered-list.large/plain/steady | 6.80 ms | 8.92 ms | -5.9% |
| virtual-filtered-list.large/plain/teardown | 104.9 µs | 137.2 µs | +1.3% |
| virtual-filtered-list.medium/compose/burst | 22.15 ms | 25.98 ms | +10.1% |
| virtual-filtered-list.medium/compose/cold | 10.67 ms | 12.15 ms | +1.6% |
| virtual-filtered-list.medium/compose/counts | 52.29 ms | 52.29 ms | +15.2% |
| virtual-filtered-list.medium/compose/settle | 1.7 µs | 1.9 µs | +28.5% |
| virtual-filtered-list.medium/compose/steady | 10.83 ms | 13.63 ms | +35.0% |
| virtual-filtered-list.medium/compose/teardown | 215.9 µs | 262.3 µs | +16.1% |
| virtual-filtered-list.medium/memory/mounted | 1643 KiB | 1643 KiB | -0.1% |
| virtual-filtered-list.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.medium/plain/burst | 16.68 ms | 18.50 ms | +3.7% |
| virtual-filtered-list.medium/plain/cold | 9.88 ms | 11.62 ms | +11.1% |
| virtual-filtered-list.medium/plain/settle | 1.5 µs | 1.9 µs | +19.3% |
| virtual-filtered-list.medium/plain/steady | 5.76 ms | 6.95 ms | +36.8% |
| virtual-filtered-list.medium/plain/teardown | 60.6 µs | 89.3 µs | +28.0% |

## Trends over the last 12 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 12
    line [7066.0, 5543.7, 7237.4, 5686.9, 7152.5, 3484.8, 3623.8, 7288.6, 7312.5, 3405.7, 4879.3, 3030.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [7973.4, 4469.2, 6372.6, 8329.1, 6486.0, 7140.4, 6879.3, 8330.4, 6229.4, 6159.7, 7299.4, 6932.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [10165.4, 9216.8, 9665.2, 9978.1, 9734.6, 9109.4, 10469.8, 10980.6, 7642.6, 9638.2, 10086.9, 10948.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [82802.3, 50581.5, 69828.4, 88769.8, 70657.9, 64308.9, 79705.4, 78322.2, 54706.9, 59019.2, 76029.7, 76426.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.0, 1.4, 0.9, 1.2, 1.1, 1.3, 1.6, 1.6, 0.9, 1.5, 1.1, 1.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [35005.4, 18632.4, 27080.2, 35193.8, 27318.4, 24105.6, 28744.7, 31755.8, 20169.2, 21301.7, 29529.4, 29696.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [2433.2, 2448.0, 2047.5, 2462.7, 2150.5, 2393.6, 2758.1, 2739.7, 1760.2, 3042.2, 2831.8, 2898.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [3977.2, 3224.9, 4140.0, 3890.5, 2308.2, 2269.8, 4187.7, 2265.4, 2026.8, 3371.0, 3083.3, 3511.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [5290.3, 4827.2, 5663.1, 4686.6, 3446.3, 3731.8, 6016.0, 3428.9, 4091.0, 5475.6, 4533.6, 5401.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [67246.0, 49519.1, 68492.1, 64174.5, 36431.4, 35580.6, 68019.4, 35376.9, 34327.6, 55568.9, 46489.8, 56869.6]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.2, 1.5, 1.3, 0.9, 0.7, 0.7, 1.3, 0.7, 1.1, 0.8, 1.3, 0.9]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [27760.5, 21861.1, 28776.1, 27735.8, 14259.9, 14446.6, 28754.7, 14089.8, 13998.7, 23383.4, 18807.2, 23550.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1322.6, 1369.8, 1473.6, 1235.4, 817.3, 866.7, 1479.5, 816.2, 1057.9, 1306.4, 1343.5, 1258.7]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [1323.9, 1003.8, 1015.7, 1393.3, 1350.3, 663.5, 1496.1, 1304.8, 583.7, 912.8, 692.9, 1180.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [1476.2, 1252.8, 1534.1, 2020.1, 1494.5, 1206.9, 2420.5, 2074.1, 886.5, 1377.3, 1260.3, 1548.4]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [23867.1, 19387.9, 19009.4, 26417.7, 23918.7, 12748.6, 26916.9, 24160.5, 10928.9, 16150.7, 12673.4, 21336.0]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [0.6, 0.5, 0.7, 0.6, 0.6, 1.0, 1.3, 0.6, 0.3, 0.4, 0.5, 0.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [10761.6, 7884.6, 7858.6, 11580.8, 10732.4, 5078.4, 11322.6, 10123.0, 4625.6, 7114.1, 5468.8, 9185.9]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [324.9, 265.1, 360.2, 330.2, 364.1, 396.5, 534.4, 350.3, 158.1, 292.6, 249.7, 402.4]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 12
    line [4364.7, 4110.5, 2967.2, 3933.9, 3387.8, 3169.4, 4238.1, 4218.3, 2927.1, 4575.1, 3870.4, 4406.4]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 12
    line [711.2, 800.6, 607.6, 477.6, 634.0, 457.8, 621.1, 811.6, 497.8, 941.4, 525.1, 737.6]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 12
    line [7902.9, 7477.1, 6241.6, 4790.8, 8023.0, 6598.3, 9040.4, 7437.3, 4953.3, 6517.2, 4541.1, 6945.9]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 12
    line [78609.4, 92594.9, 68205.5, 61162.9, 102717.0, 87404.5, 91485.7, 91059.4, 131095.9, 74715.1, 85980.0, 102604.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [1000995.4, 649605.7, 827609.5, 817730.1, 850748.3, 730330.8, 1006206.3, 863790.3, 496669.0, 664190.3, 585446.5, 801677.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [577895.2, 378612.6, 488248.8, 479347.6, 508048.6, 418796.0, 600244.5, 498627.7, 287286.3, 388384.7, 346331.7, 474944.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [1654603.7, 1079198.6, 1175097.4, 1250668.3, 1290869.1, 1104561.5, 1623849.3, 1385645.8, 752095.0, 1054811.5, 949367.2, 1474817.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.4, 2.3, 2.1, 2.5, 2.7, 3.0, 3.0, 2.5, 2.7, 2.6, 2.7, 2.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [15779.8, 10502.8, 11138.1, 14441.3, 14435.6, 10156.8, 16873.6, 12384.1, 7534.5, 10284.8, 9683.8, 15798.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1548.2, 1027.8, 1454.5, 1218.9, 1300.6, 1440.2, 1619.3, 1460.3, 1087.3, 1260.3, 1406.6, 1341.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [154890.4, 128444.6, 160634.8, 131127.1, 92747.6, 91644.8, 150861.9, 91641.3, 84596.1, 144030.1, 136576.3, 136945.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [85427.7, 67633.1, 88323.0, 75304.4, 50982.4, 50983.5, 83011.5, 49678.4, 47062.6, 80143.0, 74900.2, 74234.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [239021.5, 215132.1, 252864.3, 233980.3, 154574.8, 158490.5, 250197.2, 158639.7, 150780.2, 257030.4, 223840.8, 247812.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.3, 2.6, 2.3, 2.1, 1.4, 1.6, 2.7, 1.7, 2.4, 2.0, 2.2, 1.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [12579.7, 10061.1, 11578.2, 12301.5, 7189.3, 7072.1, 13078.8, 7286.1, 8542.8, 14898.8, 10792.1, 10659.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [645.5, 560.0, 667.9, 524.8, 426.5, 419.8, 613.6, 410.5, 464.3, 845.2, 630.6, 632.8]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [60973.5, 38031.4, 52376.8, 60401.2, 49832.6, 51735.6, 51377.2, 64480.3, 47159.2, 59648.2, 63684.6, 61769.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [34661.7, 22286.8, 27784.8, 34773.5, 27032.4, 29645.8, 28088.5, 35243.5, 26727.3, 31523.0, 36306.9, 34267.7]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [118514.1, 79511.4, 99478.7, 120244.3, 95518.8, 104134.2, 99447.2, 122512.0, 91866.3, 112032.9, 124678.4, 122370.3]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.2, 1.7, 2.0, 1.8, 1.8, 1.5, 2.1, 2.5, 1.5, 2.6, 1.8, 2.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [11085.7, 7253.2, 10012.1, 11555.7, 9325.5, 10390.8, 7993.0, 9654.1, 7561.5, 11748.5, 11103.9, 12967.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [321.2, 197.5, 272.8, 300.0, 260.6, 266.7, 269.6, 338.1, 239.2, 339.3, 373.9, 357.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [14803.3, 14614.1, 16726.1, 12786.5, 14954.0, 7729.6, 9887.6, 18166.3, 13927.8, 10033.3, 10825.9, 8050.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [494.7, 460.2, 556.3, 438.8, 498.1, 270.4, 358.7, 599.3, 465.1, 365.3, 382.7, 263.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [24076.5, 20102.2, 26337.7, 16857.9, 22473.3, 10541.9, 16705.9, 26453.9, 22277.5, 15187.6, 17648.6, 11872.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [0.9, 1.4, 1.4, 1.0, 1.0, 0.5, 1.1, 2.0, 0.8, 1.0, 0.8, 0.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [898.5, 738.2, 915.4, 728.4, 913.1, 480.5, 561.5, 918.3, 903.7, 622.2, 809.9, 557.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [505.0, 483.9, 570.6, 456.2, 552.6, 282.2, 430.2, 689.1, 504.1, 384.3, 435.5, 309.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [9267.5, 7649.3, 8819.0, 7527.5, 4153.5, 4646.2, 8819.3, 4449.4, 5125.5, 8344.3, 8160.4, 7413.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [364.9, 363.0, 352.1, 354.9, 214.0, 213.7, 463.7, 214.8, 204.9, 375.1, 341.3, 301.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [17186.9, 15138.1, 17133.4, 18196.5, 9183.4, 8959.1, 18698.1, 9484.5, 9605.1, 18197.7, 15231.8, 15898.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.2, 1.3, 1.0, 1.0, 1.0, 1.0, 1.0, 1.1, 0.8, 0.9, 1.1, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [900.6, 740.9, 960.9, 914.2, 562.5, 560.3, 953.2, 549.6, 511.2, 1026.9, 863.3, 1032.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [293.1, 268.3, 300.4, 261.4, 176.8, 178.7, 300.8, 175.6, 196.1, 329.3, 274.1, 264.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [2903.0, 2205.0, 2099.8, 2974.5, 2556.9, 1658.6, 3736.2, 2465.6, 1573.8, 1954.7, 2010.4, 3177.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [235.7, 151.9, 177.1, 197.7, 205.0, 161.7, 260.0, 199.7, 97.2, 160.6, 169.6, 252.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [6235.9, 4301.7, 4056.7, 5171.3, 5243.2, 2979.6, 5620.8, 6002.6, 3193.8, 4484.5, 3947.0, 7370.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [0.7, 0.5, 0.6, 0.7, 0.8, 0.5, 0.9, 0.7, 0.5, 0.5, 0.7, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [900.7, 721.7, 726.3, 893.6, 900.0, 463.0, 903.8, 937.7, 469.5, 812.5, 621.7, 1006.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [129.6, 93.9, 92.8, 117.3, 114.1, 81.1, 163.4, 118.4, 60.4, 101.2, 92.6, 132.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [43944.8, 49652.7, 47988.8, 29698.3, 43176.2, 39512.9, 43997.0, 40736.7, 52102.7, 43236.5, 42269.6, 47028.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [24318.3, 29383.2, 27673.1, 16670.2, 31766.8, 21022.8, 25186.4, 24984.2, 24871.8, 26055.2, 23893.3, 27106.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [171957.2, 186039.1, 167310.6, 123295.7, 165354.6, 153649.9, 147582.3, 158412.5, 180983.9, 160375.5, 148061.6, 176215.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.5, 2.4, 1.9, 1.4, 2.6, 2.2, 2.5, 1.8, 2.3, 1.8, 1.8, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [55777.6, 53577.7, 50133.5, 39276.8, 46710.4, 50198.8, 47802.9, 48699.4, 50319.1, 48597.0, 41628.9, 52303.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1166.2, 1250.5, 1210.7, 852.8, 1125.1, 1019.6, 1138.0, 1138.2, 1131.1, 1231.5, 1105.1, 1218.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [14223.9, 10112.5, 12562.1, 14156.6, 12318.3, 11792.5, 14027.7, 13374.1, 11767.1, 16887.1, 15566.9, 14241.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [10085.2, 8093.3, 10786.3, 9774.7, 8187.3, 11459.7, 11118.6, 9351.2, 6715.6, 12402.8, 9845.9, 13229.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [61324.7, 43273.8, 49318.3, 59239.5, 50342.9, 54154.3, 60392.3, 65824.2, 45935.0, 67232.2, 65092.6, 64725.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.3, 2.3, 1.3, 1.4, 1.4, 1.4, 2.2, 2.1, 1.2, 2.7, 1.2, 1.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [17757.5, 11250.2, 13808.3, 16812.4, 14226.7, 16035.4, 16162.0, 20158.6, 13120.7, 18334.9, 16648.2, 18288.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [402.0, 334.5, 342.0, 409.0, 328.1, 361.3, 413.7, 405.6, 291.0, 490.5, 444.3, 460.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [6598.0, 5759.0, 5832.8, 7397.0, 8031.5, 4888.1, 10275.9, 7079.7, 3893.0, 5691.7, 5423.3, 8706.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [5533.0, 4973.6, 4379.8, 5367.7, 5532.3, 4337.6, 7073.1, 5709.6, 2896.6, 4010.6, 3727.4, 5702.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [36821.5, 27186.0, 29297.7, 36840.3, 37324.1, 24323.2, 47497.9, 34576.7, 18345.5, 31060.3, 26583.5, 37381.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.0, 0.8, 1.0, 1.0, 0.9, 1.7, 2.4, 1.0, 0.5, 0.7, 1.0, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [8122.5, 6013.4, 6587.9, 8257.8, 8611.3, 5074.6, 11068.0, 7643.2, 4003.4, 6129.4, 5178.7, 8781.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [209.9, 162.9, 178.2, 203.1, 223.5, 169.3, 298.3, 200.7, 99.5, 185.6, 161.4, 255.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [43856.4, 30819.5, 39620.1, 46195.7, 34050.9, 38977.4, 38233.7, 40704.4, 41151.4, 47097.0, 45840.9, 51763.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [35272.0, 22316.5, 25958.4, 25272.5, 22521.0, 26364.9, 23086.6, 26567.1, 19472.6, 26812.3, 30581.6, 27068.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [299395.8, 224918.6, 354874.5, 344164.7, 305465.2, 304375.3, 331953.4, 377292.5, 284243.8, 358087.1, 334401.4, 374515.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.0, 2.3, 2.2, 2.1, 2.1, 2.4, 2.2, 2.8, 2.2, 2.7, 2.0, 2.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [138828.9, 114442.8, 130389.3, 149022.8, 141442.9, 150773.2, 150513.6, 192995.1, 138343.3, 169624.7, 150466.1, 169840.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1113.1, 1008.7, 1135.0, 1142.7, 938.4, 1127.0, 1018.7, 1216.4, 891.6, 1409.1, 1320.5, 1689.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [14799.5, 16107.6, 15068.8, 9562.3, 14103.5, 14209.8, 12356.8, 13313.9, 16204.9, 14238.8, 13774.0, 17691.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [9959.0, 11012.2, 12054.0, 5995.1, 10893.4, 8360.6, 10336.5, 10281.2, 8882.6, 8976.1, 8870.4, 10838.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [108575.7, 122392.3, 109901.4, 70803.8, 95278.8, 95619.2, 95390.3, 103590.3, 110674.7, 96575.7, 92676.6, 106823.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.4, 2.3, 1.7, 1.2, 2.3, 1.5, 1.8, 1.7, 2.1, 1.6, 1.8, 2.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [54663.7, 53686.1, 49520.9, 35601.7, 50620.8, 46289.8, 42648.2, 49556.5, 46703.9, 49946.9, 42950.6, 53969.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [426.8, 468.9, 421.4, 301.8, 417.1, 381.3, 355.2, 379.0, 401.7, 427.5, 407.9, 457.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [9587.3, 8032.4, 8990.0, 8246.6, 6141.7, 5962.4, 10479.1, 5192.2, 6595.1, 8604.6, 8503.3, 8647.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [7363.0, 4577.9, 5476.0, 5199.7, 2955.3, 3418.1, 7079.2, 3002.7, 4709.2, 5588.1, 5794.4, 6896.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [66811.1, 53620.8, 58818.8, 56716.4, 42587.3, 44764.8, 60362.0, 40651.4, 43778.2, 58326.3, 55640.5, 57662.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.0, 2.4, 1.9, 1.3, 1.2, 1.2, 2.2, 1.3, 2.1, 1.4, 1.6, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [30611.6, 24331.2, 26350.4, 25439.1, 16851.3, 18430.0, 28016.3, 18548.7, 15411.4, 25734.4, 25447.2, 25330.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [343.8, 275.0, 275.3, 250.5, 178.5, 186.4, 302.4, 173.4, 215.0, 288.0, 274.7, 285.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [56918.5, 57816.9, 64861.9, 57298.0, 41668.2, 43647.0, 58372.8, 38308.2, 34902.4, 61847.7, 52425.4, 56759.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [37585.3, 33439.3, 26639.5, 26370.2, 17709.3, 17537.1, 39720.6, 18403.4, 21718.4, 26974.7, 23563.8, 31531.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [299971.8, 290261.6, 275882.9, 246923.8, 188701.7, 180908.2, 281101.6, 166395.8, 190626.1, 300229.8, 219122.4, 232794.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.2, 2.5, 2.6, 2.4, 2.2, 1.9, 2.6, 1.9, 2.4, 2.1, 2.1, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [111100.1, 98602.0, 108843.3, 96709.2, 80918.4, 76932.9, 121187.0, 77110.3, 73711.4, 104451.9, 92624.0, 88629.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1695.6, 1492.8, 1554.0, 1321.7, 1121.2, 1058.9, 1614.5, 1034.6, 1007.5, 1842.1, 1453.4, 1539.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [14579.0, 10613.4, 14545.8, 14630.5, 14294.8, 12525.8, 16686.4, 14681.1, 9392.4, 12472.8, 11582.7, 17062.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [11822.7, 8962.3, 10446.4, 10920.2, 12397.9, 9905.6, 12839.3, 10122.7, 7904.3, 10643.6, 7640.1, 11262.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [106981.6, 68152.6, 84031.0, 81943.8, 92461.0, 68658.9, 110621.0, 85672.5, 44815.9, 68213.2, 71795.1, 97386.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.1, 1.5, 2.0, 1.2, 1.4, 2.6, 2.0, 1.3, 1.0, 1.3, 1.1, 1.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [32130.3, 24615.2, 26060.1, 29804.4, 29026.2, 24983.5, 32204.8, 30284.8, 16199.6, 23782.0, 22474.5, 30925.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [444.3, 312.1, 398.7, 366.4, 398.2, 319.4, 436.1, 383.9, 229.5, 379.3, 309.4, 490.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [7886.3, 5951.2, 5651.3, 7005.2, 5975.9, 7062.1, 8617.7, 8532.2, 5649.5, 9220.7, 8144.7, 8719.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [4741.2, 4034.3, 4349.6, 4621.4, 4139.0, 4123.5, 4313.2, 4414.6, 3662.6, 4871.7, 5321.1, 6402.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [39739.3, 28322.1, 30443.5, 40006.1, 31482.7, 34012.1, 37625.7, 40180.3, 27666.7, 41402.7, 38477.1, 43716.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [0.9, 1.8, 0.9, 1.2, 1.2, 1.5, 1.6, 2.2, 1.1, 2.0, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [13505.6, 10554.5, 10764.4, 14004.6, 11660.6, 11870.2, 11718.5, 15554.4, 9439.5, 13958.5, 13717.7, 15883.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [219.7, 209.5, 176.3, 239.2, 181.0, 215.9, 201.7, 251.4, 170.0, 299.4, 251.6, 266.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [21545.6, 16593.9, 19732.0, 18223.0, 20240.0, 20247.5, 22924.0, 16355.8, 11471.5, 16160.7, 18018.9, 20955.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [108357.4, 97604.6, 94554.7, 68774.7, 105463.9, 93079.9, 141371.4, 97070.6, 75809.8, 115760.7, 107853.3, 121265.1]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [380852.7, 318600.3, 305469.4, 235747.9, 326134.3, 306238.3, 459689.5, 320772.5, 266276.8, 353356.5, 276792.8, 394821.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.1, 1.6, 2.6, 2.0, 2.1, 2.4, 2.5, 1.9, 1.9, 1.7, 1.8, 2.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [108117.0, 86268.3, 85563.0, 67830.7, 94100.7, 86092.0, 120225.9, 89686.3, 64820.2, 91815.4, 73302.6, 107924.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [58095.6, 47581.7, 53524.2, 41865.2, 55282.8, 53515.4, 75270.1, 49666.0, 45375.3, 52014.4, 45045.0, 61751.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [12272.4, 8336.9, 9602.7, 10258.2, 8653.9, 8406.2, 9680.7, 8090.7, 5761.9, 9963.8, 10071.1, 9296.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [44369.0, 37505.6, 42657.7, 45583.5, 28770.4, 28986.5, 42367.0, 24956.9, 31209.7, 46001.9, 37802.5, 46100.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [167975.4, 156757.3, 178778.4, 177748.5, 126893.5, 113424.6, 181162.3, 112911.8, 122126.8, 188638.3, 159800.2, 143493.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.9, 2.2, 2.1, 2.1, 1.7, 1.9, 1.8, 1.2, 1.8, 1.9, 1.7, 1.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [59586.7, 47559.2, 52936.9, 56323.7, 38112.9, 36462.2, 50783.5, 35120.0, 32081.9, 58868.5, 52506.1, 45159.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [20125.3, 18784.0, 18141.3, 18008.7, 11747.8, 12361.6, 18395.5, 10396.7, 14547.8, 19587.7, 16355.0, 15170.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [7716.5, 5306.9, 5607.2, 6834.3, 6801.6, 4963.2, 7021.8, 6749.8, 3845.0, 5654.3, 5139.3, 7294.1]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [21813.3, 15408.9, 18680.9, 19246.9, 18054.5, 15531.7, 18377.6, 18232.3, 15250.9, 14932.8, 13213.5, 18638.2]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [115027.8, 65603.9, 79817.6, 84277.7, 93806.3, 63815.9, 103914.5, 82789.6, 43874.7, 74106.6, 59215.0, 95769.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.9, 1.1, 1.8, 1.3, 1.5, 2.1, 1.6, 1.4, 1.0, 1.2, 0.9, 1.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [43725.5, 23670.9, 26073.3, 34292.7, 37507.0, 24831.7, 39093.7, 29794.7, 18041.3, 26790.4, 24712.0, 38924.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [8434.1, 5180.9, 6439.8, 5700.6, 6849.4, 7715.0, 7453.5, 6378.6, 3900.0, 5782.3, 4716.0, 7205.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [68538.4, 64651.8, 71363.8, 67582.7, 73434.2, 71380.0, 78379.9, 82609.6, 51871.2, 90405.2, 78166.1, 88953.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [30533.7, 18067.7, 24857.5, 26173.7, 23390.4, 24799.6, 23235.8, 29010.1, 23223.9, 29647.6, 25674.1, 30198.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [214046.5, 183672.4, 194654.5, 212861.2, 192775.5, 192873.3, 214554.9, 231410.3, 249974.2, 240448.2, 221847.8, 252116.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.7, 2.8, 2.5, 2.4, 2.2, 2.2, 2.3, 2.4, 1.8, 2.7, 2.2, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [40959.9, 41895.2, 45104.4, 49642.6, 41875.3, 51074.1, 48188.6, 60751.3, 47473.4, 53103.6, 42381.6, 48702.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [12574.4, 12110.7, 12281.4, 13947.6, 11981.9, 12860.5, 12920.1, 13117.6, 10565.7, 15035.1, 13830.5, 13986.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [25138.0, 29117.1, 26084.3, 27208.0, 22278.1, 23787.1, 29808.1, 29138.5, 20303.2, 30544.9, 29101.1, 29474.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [11042.2, 9049.6, 9356.3, 9991.6, 9867.0, 9457.4, 9871.4, 9456.0, 7316.8, 11920.1, 10244.4, 11459.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [93732.8, 86681.3, 82697.6, 91767.0, 79084.2, 79450.3, 97874.2, 89225.0, 69967.0, 90800.6, 95794.7, 101898.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.4, 2.9, 2.0, 1.6, 1.6, 1.4, 2.6, 2.1, 1.3, 2.5, 1.6, 1.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [15319.7, 16098.0, 14467.8, 15851.3, 15552.1, 14989.2, 17287.3, 17698.1, 14813.4, 17442.7, 16552.8, 16737.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [2935.6, 4085.6, 3071.7, 3324.2, 3016.4, 2848.0, 3351.2, 3012.8, 2416.4, 3406.1, 3359.8, 3320.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [11385.0, 12950.9, 11111.7, 7729.0, 12240.9, 9202.2, 10284.2, 10200.8, 10755.1, 10649.1, 11205.8, 12366.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [4668.4, 5256.4, 5871.1, 3177.0, 5191.4, 4624.1, 4375.2, 4411.2, 5474.7, 5439.3, 5049.2, 5231.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [35454.1, 40535.5, 35093.2, 22790.3, 37201.8, 28456.2, 30374.3, 34479.6, 32765.0, 31899.8, 32015.9, 34047.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.8, 1.7, 1.2, 1.1, 2.1, 1.3, 1.0, 1.3, 1.9, 1.3, 1.2, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [7724.8, 9185.6, 7616.8, 6113.4, 6830.1, 7611.3, 5970.1, 7807.9, 6430.3, 7391.9, 7155.3, 8493.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1145.7, 1272.3, 1097.5, 826.3, 1385.0, 936.7, 905.0, 1040.6, 1335.5, 1078.9, 1094.2, 1088.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [140397.7, 148326.6, 131611.6, 81796.9, 128068.8, 110792.4, 120091.7, 115033.2, 142741.4, 107475.3, 126781.3, 127542.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [25019.6, 33925.3, 31218.3, 16487.5, 30058.6, 27014.9, 22800.0, 28111.5, 43040.7, 28028.8, 37148.4, 29545.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [373375.2, 386115.4, 369867.2, 235835.5, 339320.5, 315774.3, 298972.9, 337474.9, 367409.2, 344523.3, 325173.9, 368292.4]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.6, 2.7, 2.1, 1.5, 2.7, 2.6, 2.3, 2.1, 2.7, 2.7, 2.2, 2.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [121050.5, 127031.9, 128855.2, 88021.1, 107979.0, 113656.2, 98214.6, 120167.1, 114000.5, 138452.2, 105803.5, 141469.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [15043.8, 16492.8, 13210.1, 9857.1, 13678.4, 12997.9, 12325.1, 12015.8, 14647.4, 13239.2, 12908.0, 14219.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [41078.1, 34277.5, 38519.9, 43347.7, 37716.2, 39812.9, 41452.1, 45530.7, 33196.8, 43821.0, 38666.4, 50598.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [10292.0, 7577.0, 8738.7, 10809.0, 10632.3, 9326.3, 10324.1, 9315.7, 9188.3, 10901.9, 12656.1, 11824.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [127397.4, 84635.3, 108901.3, 131714.8, 109539.2, 116443.4, 129151.3, 139512.7, 96738.0, 146064.6, 130913.8, 156394.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.6, 2.2, 1.8, 1.8, 1.8, 1.6, 2.3, 2.2, 1.5, 2.5, 1.7, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [43098.3, 26645.0, 36343.2, 42235.9, 34420.2, 41924.3, 37163.7, 46684.6, 39516.0, 50558.7, 45067.5, 48583.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [3211.8, 2923.8, 3086.8, 3432.1, 3239.7, 3070.4, 3396.0, 3266.0, 2629.4, 3796.2, 3445.6, 3673.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [22636.1, 18106.0, 18715.3, 16105.4, 20259.8, 20051.6, 21434.9, 17635.1, 13678.0, 21459.6, 18006.1, 24796.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [6971.5, 6940.3, 6135.0, 3581.2, 5214.3, 4816.9, 6128.6, 5270.6, 3739.0, 5327.0, 4150.2, 5987.2]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [70724.6, 62309.9, 61495.9, 50995.3, 70898.9, 62593.0, 68509.7, 63756.5, 51563.1, 72718.4, 60915.3, 87015.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.9, 1.0, 1.6, 1.3, 1.7, 1.7, 1.5, 1.4, 1.9, 1.2, 1.3, 2.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [21462.4, 18406.4, 17783.9, 14098.3, 19390.3, 20519.7, 19530.1, 18885.9, 14689.2, 20179.0, 17245.7, 23803.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1468.9, 1088.2, 1098.0, 998.7, 1246.2, 1300.2, 1339.7, 1240.5, 1239.9, 1161.3, 1021.8, 1526.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [35492.8, 38602.6, 34853.2, 34503.4, 24137.3, 23042.5, 41104.5, 21301.8, 19847.4, 27501.8, 30423.8, 31261.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [25381.9, 25373.2, 24411.1, 26921.3, 16595.1, 16327.5, 28367.4, 14089.4, 20322.1, 30565.9, 23117.6, 24388.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [109609.2, 119787.4, 107055.1, 109314.0, 70902.7, 70865.9, 118788.3, 78227.1, 76268.7, 101697.1, 88154.3, 91386.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.2, 3.1, 2.5, 1.8, 1.5, 1.4, 2.9, 1.4, 2.2, 2.1, 2.1, 1.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [4326.5, 4520.8, 4564.6, 4269.4, 2805.8, 2646.1, 4991.6, 2473.0, 2756.9, 4132.6, 4119.7, 3863.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [14348.5, 15324.6, 15509.0, 13026.3, 10207.1, 10376.6, 17694.5, 9521.0, 10654.3, 13280.4, 12328.7, 13210.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [14055.7, 10898.0, 14228.7, 13100.6, 10595.1, 9615.4, 16129.6, 9109.6, 9748.9, 16280.8, 12783.4, 13019.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [9940.6, 12355.7, 14006.6, 13761.2, 7721.3, 7356.6, 12926.3, 6728.1, 10086.0, 14427.3, 10362.9, 12266.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [47881.0, 46492.0, 47396.1, 44780.0, 29172.0, 30652.3, 58713.1, 29973.7, 32889.5, 45544.1, 40426.8, 42684.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.8, 1.7, 1.6, 1.3, 1.3, 1.3, 2.3, 1.2, 1.7, 1.8, 1.6, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [2208.7, 1616.4, 2008.0, 1870.3, 1496.1, 1364.1, 2247.1, 1331.7, 1527.9, 2441.8, 2056.9, 2003.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [4892.3, 4018.5, 4929.6, 4478.3, 3532.1, 3350.4, 5681.5, 3282.0, 3813.0, 4977.8, 4236.1, 4510.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [5473.9, 4110.7, 5427.5, 4373.5, 5080.1, 2794.1, 3971.5, 5411.9, 5539.8, 3390.0, 4517.4, 3029.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [4287.2, 4624.6, 4364.6, 3852.2, 4096.7, 2347.0, 3052.0, 5305.3, 3855.4, 3142.6, 3423.9, 2181.2]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [19123.3, 18176.0, 18997.5, 15044.3, 18674.9, 10296.6, 11828.3, 25871.3, 16023.7, 11350.0, 17812.0, 8460.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [0.9, 1.2, 1.3, 0.7, 0.9, 0.6, 1.0, 1.6, 0.8, 1.0, 0.6, 0.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [863.8, 726.5, 899.3, 732.0, 872.4, 451.8, 601.4, 930.9, 897.9, 621.4, 761.2, 519.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1391.5, 1238.5, 1467.3, 1201.7, 1425.7, 756.6, 1029.0, 1600.8, 1324.2, 1035.4, 1105.0, 805.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [35946.3, 27146.4, 29329.0, 24353.0, 34556.2, 32586.3, 33747.3, 32011.2, 20886.4, 30871.4, 27754.4, 35528.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [28235.2, 27816.7, 22586.1, 16003.2, 22804.4, 22148.9, 28127.8, 25633.8, 17335.6, 24441.7, 20406.7, 28340.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [154106.7, 124071.9, 108745.5, 95561.3, 141698.7, 121327.6, 130563.8, 130880.1, 92110.6, 135238.7, 100221.0, 154633.5]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.4, 1.6, 1.9, 1.6, 1.9, 2.4, 2.3, 1.7, 1.8, 1.8, 1.5, 2.1]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [34056.0, 30224.5, 21788.0, 18348.1, 31071.1, 23273.5, 30383.3, 32338.2, 16582.1, 34078.2, 21216.8, 34444.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [14673.6, 12207.9, 13021.1, 10238.6, 13451.5, 13453.2, 14106.0, 12808.8, 9885.0, 14057.4, 12238.7, 15076.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [17732.3, 15097.1, 15259.6, 16394.6, 10029.1, 10659.1, 17995.6, 10055.5, 9079.7, 15332.3, 15252.1, 14277.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [16897.1, 13038.8, 15023.8, 14164.7, 7750.0, 9261.3, 15435.3, 7812.5, 10411.6, 12426.9, 11724.4, 13722.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [71479.3, 68708.5, 64235.0, 74282.3, 43773.9, 46093.9, 75700.0, 43117.2, 42662.9, 70169.0, 58439.8, 60134.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.2, 2.4, 1.8, 1.9, 1.3, 1.4, 2.6, 1.4, 1.6, 1.5, 1.9, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [18561.6, 12725.0, 14855.1, 17039.3, 7377.7, 7528.4, 16405.0, 7597.7, 7226.8, 16786.6, 12072.6, 13929.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [5599.3, 5261.8, 5232.4, 5032.5, 3577.1, 3634.9, 5979.0, 3558.5, 3631.7, 5233.0, 4934.1, 5066.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [5689.1, 5080.1, 4394.3, 3609.1, 5867.0, 4192.7, 5202.2, 5758.3, 3541.0, 5417.6, 4248.7, 6527.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [5193.7, 4689.2, 4341.1, 3796.9, 4646.5, 4812.1, 5277.3, 4951.3, 3532.3, 4693.7, 3708.9, 5981.5]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [26376.9, 24044.1, 20707.4, 16214.0, 24178.2, 19091.1, 22931.7, 25612.6, 20879.9, 25447.9, 19708.5, 29924.9]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.2, 0.8, 1.2, 1.1, 1.1, 1.4, 1.0, 1.0, 0.8, 0.7, 1.1, 1.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [6834.0, 6284.3, 4505.0, 3461.8, 6410.6, 4320.5, 5518.6, 6885.5, 3442.8, 7090.6, 4439.2, 7279.4]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1516.4, 1367.4, 1346.2, 1065.7, 1469.7, 1322.9, 1476.4, 1526.6, 1087.5, 1474.1, 1340.7, 1750.7]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 12
    line [12197.4, 14827.2, 11431.8, 11755.4, 10694.2, 9409.2, 12911.1, 12230.3, 9484.8, 12908.9, 13011.6, 12879.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [8488.5, 5878.7, 7025.5, 8978.6, 7100.4, 7491.7, 8692.7, 8773.8, 6314.5, 7825.5, 8557.9, 8145.8]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [19992.7, 17445.9, 18918.7, 20856.9, 16661.2, 16224.7, 19953.6, 20314.6, 16771.4, 20497.8, 20134.6, 21650.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [33878.1, 35074.4, 30162.2, 36223.4, 31923.4, 30405.2, 40319.2, 36442.9, 26475.8, 35574.1, 37136.8, 36240.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [0.9, 1.9, 1.0, 1.2, 1.0, 1.4, 2.6, 2.5, 1.3, 2.2, 1.4, 1.3]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [217.2, 231.3, 192.3, 232.7, 187.9, 203.0, 278.5, 260.0, 168.0, 248.6, 243.2, 234.9]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [2387.5, 2847.7, 2186.6, 2630.9, 2126.2, 2564.0, 3529.4, 2851.9, 2047.2, 3050.4, 2849.6, 2830.3]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [3280.9, 4437.2, 4088.1, 2196.9, 3941.0, 2700.9, 3426.7, 3708.3, 3603.9, 2918.6, 3185.9, 2987.4]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [7897.4, 8389.0, 8199.7, 4577.1, 7277.8, 5385.1, 7190.2, 6307.6, 6791.3, 7033.9, 6302.9, 6836.3]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [15822.8, 17748.2, 17092.5, 12308.3, 15882.3, 14572.6, 14975.1, 15250.9, 14559.8, 14141.4, 14064.1, 14749.5]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.4, 1.0, 0.7, 1.2, 1.7, 1.1, 0.8, 1.1, 0.9, 1.0, 0.7, 1.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [189.5, 217.6, 195.6, 129.9, 247.9, 152.7, 175.9, 182.1, 187.0, 186.0, 178.5, 184.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1237.9, 1247.6, 1095.5, 832.6, 1525.5, 994.3, 966.8, 1149.9, 1145.5, 1009.4, 939.5, 1117.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [1527.7, 1183.3, 1470.7, 1150.7, 1461.5, 698.4, 776.7, 1633.6, 1447.4, 791.0, 1120.9, 762.2]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [2017.3, 1670.7, 2283.9, 2199.8, 1775.2, 891.8, 1518.6, 2503.4, 1989.1, 1707.8, 1842.5, 1104.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [5005.1, 3727.9, 4751.2, 4012.8, 4772.8, 2439.8, 3036.5, 6770.2, 5148.2, 3793.8, 3800.4, 2537.0]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [0.6, 0.5, 0.7, 0.6, 0.6, 0.4, 0.6, 0.8, 0.6, 0.5, 0.5, 0.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [192.2, 151.9, 195.4, 169.3, 193.7, 101.2, 118.4, 208.1, 186.1, 135.7, 164.9, 109.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [405.5, 357.7, 409.6, 379.3, 410.0, 212.0, 253.8, 490.2, 396.4, 279.2, 326.6, 247.6]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 12
    line [1388.4, 1121.1, 1165.5, 1246.5, 744.6, 738.8, 1188.8, 733.7, 622.5, 1248.9, 1048.0, 1124.5]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 12
    line [2947.2, 2067.9, 2230.9, 2757.4, 2776.5, 1481.1, 3074.2, 2607.8, 1226.7, 2050.5, 1537.5, 2687.3]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 12
    line [4310.0, 2715.8, 3384.8, 4196.1, 3253.8, 3135.6, 3399.0, 3640.3, 2697.1, 3350.1, 4219.5, 4339.6]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 12
    line [2195.4, 2629.4, 2645.7, 1597.5, 2154.0, 1854.7, 2026.9, 2219.4, 2301.7, 1904.9, 1937.3, 1987.5]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 12
    line [62427.3, 55411.9, 59007.2, 55268.0, 37452.3, 32142.3, 62668.7, 33768.6, 40673.4, 53718.6, 49254.3, 50698.3]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 12
    line [3260.2, 2310.3, 2308.4, 2998.5, 3130.1, 1485.3, 3235.9, 2932.9, 1326.6, 2500.6, 1667.2, 3081.3]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 12
    line [3123.4, 2426.1, 3070.7, 3075.5, 1510.8, 1573.2, 3147.9, 1525.8, 1482.9, 3237.4, 2569.8, 3246.1]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 12
    line [3153.5, 2368.2, 3156.9, 2493.3, 3173.9, 1400.1, 1649.3, 3199.9, 3188.1, 1757.5, 2546.2, 1518.9]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 12
    line [23507.6, 25502.7, 24268.1, 23925.0, 13826.7, 14572.5, 25590.7, 14248.0, 15811.2, 24995.5, 22500.8, 20603.8]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 12
    line [8589.5, 10063.8, 8321.7, 5755.2, 9096.4, 7092.4, 7164.7, 8993.5, 7799.8, 8077.9, 7556.4, 8286.8]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 12
    line [210.1, 255.9, 233.8, 154.5, 199.1, 177.5, 201.3, 216.7, 204.0, 205.8, 200.2, 217.4]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 12
    line [12737.8, 7972.3, 14040.4, 8399.4, 13018.7, 5247.9, 6383.3, 13633.2, 13616.4, 6602.1, 7977.1, 5466.2]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 12
    line [1114.2, 1418.0, 1237.9, 833.8, 1092.2, 1052.3, 1089.5, 1148.0, 1098.7, 1094.7, 1139.8, 1128.0]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 12
    line [1383.2, 1315.4, 1053.7, 814.1, 1357.6, 1058.8, 1418.8, 1356.6, 820.1, 1318.4, 1068.8, 1470.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [30587.6, 27153.8, 21618.8, 17819.1, 28569.3, 24469.7, 28649.9, 26806.0, 19824.0, 26574.6, 23116.6, 25049.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [10856.9, 10168.8, 11266.7, 7203.0, 9615.5, 9452.7, 11996.0, 11139.8, 7911.9, 13135.6, 7484.4, 13272.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [220548.6, 195202.9, 178735.2, 150158.9, 213045.7, 183380.8, 222317.7, 218259.9, 137429.5, 217825.9, 177059.1, 221727.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.1, 1.5, 2.3, 1.5, 1.8, 2.2, 2.5, 1.8, 1.9, 1.6, 1.1, 2.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [95344.4, 86399.7, 78517.3, 57748.3, 88680.4, 76654.9, 96394.3, 89174.8, 56957.7, 89987.2, 72099.1, 92183.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1440.2, 1108.3, 1017.0, 945.1, 1329.3, 1011.4, 1375.3, 1277.9, 925.9, 1163.8, 886.3, 1310.4]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [28331.7, 29194.4, 23898.9, 15283.2, 21304.2, 27141.7, 20660.3, 27129.4, 26377.9, 25169.3, 24522.5, 27464.6]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [5033.3, 5556.1, 7082.4, 4225.2, 5750.3, 4326.7, 5916.9, 4726.0, 5097.7, 4866.7, 4605.0, 4990.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [164944.4, 199293.7, 189399.8, 118589.2, 158304.3, 150997.5, 164263.5, 183755.3, 164704.1, 166424.4, 160106.6, 167240.8]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.3, 2.2, 1.5, 1.3, 2.2, 1.9, 2.0, 1.8, 2.3, 1.9, 1.7, 1.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [78144.2, 91648.4, 90392.9, 57216.1, 74792.3, 67475.3, 75554.7, 88334.2, 74124.9, 74004.7, 73302.7, 73786.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1131.9, 1340.4, 1154.4, 679.0, 1138.3, 947.0, 1037.0, 1072.9, 1369.2, 1073.2, 1028.8, 1070.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [23453.3, 21799.1, 18220.6, 12056.4, 18087.1, 17677.8, 21557.9, 21229.7, 14161.7, 21613.4, 17514.3, 21683.4]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [3916.3, 3552.1, 3471.8, 3619.8, 5195.7, 4532.1, 4205.6, 3559.9, 2645.5, 3776.2, 2825.3, 4271.2]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [157341.3, 144619.5, 120989.0, 101507.4, 150427.7, 121616.2, 159568.7, 150116.0, 96330.6, 149562.3, 123789.5, 156912.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.6, 1.1, 1.6, 1.3, 1.5, 1.9, 1.7, 1.2, 1.2, 1.1, 1.1, 1.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [68137.6, 66827.8, 52448.9, 42684.5, 69240.1, 53603.3, 69214.3, 66777.2, 43704.8, 67379.3, 50185.5, 70342.5]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1127.7, 851.7, 786.2, 667.7, 1018.8, 850.2, 1105.7, 917.5, 635.0, 931.6, 695.8, 1098.1]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 12
    line [9311.5, 7812.6, 5289.2, 4995.3, 8422.7, 5446.8, 7863.9, 8126.7, 5398.0, 8347.6, 6500.6, 9923.6]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [150273.0, 112911.0, 121416.5, 93176.6, 92457.5, 109726.5, 123348.4, 115901.9, 103908.8, 132788.1, 142111.2, 122558.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [4.7, 4.1, 5.3, 4.0, 5.0, 4.4, 5.3, 4.3, 4.9, 4.2, 4.6, 4.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [372778.1, 373769.6, 336406.2, 234608.4, 336859.0, 355456.5, 406289.8, 307174.1, 350001.0, 310670.4, 277275.8, 341932.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.2, 2.0, 2.6, 2.3, 2.3, 2.8, 2.8, 2.1, 2.7, 2.2, 2.2, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [195514.6, 187714.9, 176753.5, 161930.8, 213758.4, 208260.8, 230123.5, 185351.1, 176780.3, 185920.8, 167764.0, 220945.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [2.7, 2.2, 2.6, 2.0, 2.3, 2.7, 3.1, 2.3, 2.9, 2.1, 2.1, 2.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [47787.7, 38098.6, 35356.9, 27495.4, 40907.3, 39896.1, 65219.2, 51444.2, 32242.0, 51050.6, 39680.2, 44737.4]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [4.7, 3.8, 4.3, 3.0, 4.1, 4.8, 6.2, 3.9, 4.2, 4.2, 3.8, 4.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [137328.3, 128306.1, 108640.8, 93306.7, 132590.1, 125910.7, 154603.6, 133705.4, 125638.3, 141725.0, 129696.0, 126572.0]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.1, 1.9, 2.1, 1.5, 1.7, 2.2, 2.6, 1.8, 2.0, 1.7, 1.8, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [73648.7, 75887.3, 69815.8, 56668.8, 76011.0, 71612.1, 78355.2, 67084.8, 64084.7, 67819.5, 65312.4, 88273.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [2.2, 1.9, 2.3, 1.5, 1.8, 2.4, 2.7, 2.0, 2.0, 1.8, 2.0, 2.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [11026.1, 16918.2, 15521.5, 9797.7, 9508.7, 9134.8, 13712.0, 12983.7, 15066.2, 12165.5, 9859.2, 12453.5]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [3.4, 4.1, 3.8, 2.1, 4.3, 2.5, 4.1, 2.6, 4.1, 2.9, 3.4, 2.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [38312.0, 43711.1, 41478.9, 27276.0, 35788.9, 36953.9, 35829.3, 38013.5, 36344.3, 36905.6, 36849.2, 38545.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.6, 2.3, 1.4, 1.0, 1.9, 1.1, 1.7, 1.4, 1.4, 1.1, 1.3, 1.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [22879.8, 21158.9, 20669.5, 11234.5, 19247.9, 17048.0, 20987.0, 19918.4, 17534.1, 17975.5, 20171.6, 19571.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [1.6, 2.2, 1.3, 1.1, 1.7, 1.0, 1.5, 1.3, 1.4, 1.3, 1.2, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [144191.5, 140514.2, 134485.0, 130261.5, 89013.0, 82147.5, 141527.3, 85178.7, 93054.5, 145530.4, 117277.5, 128235.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [11248.1, 10707.8, 10302.5, 10359.6, 6592.8, 7093.9, 10933.7, 6606.9, 8681.5, 13599.3, 17256.9, 10272.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [260366.7, 236326.5, 235406.5, 250096.9, 168151.4, 169761.0, 242563.8, 152194.7, 166721.8, 257583.5, 223945.4, 216295.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.2, 2.7, 2.7, 1.9, 1.6, 1.4, 2.6, 1.7, 2.5, 2.1, 1.7, 2.1]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [59382.1, 47163.0, 56325.0, 59974.6, 36771.8, 36674.9, 57452.2, 36385.9, 37691.9, 61528.7, 56220.6, 53356.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [4749.9, 5546.4, 3865.7, 3720.6, 3017.4, 2854.3, 4670.2, 2813.0, 3153.2, 4760.8, 3956.9, 3900.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [34412.2, 36085.4, 37382.1, 20706.1, 32140.0, 26623.2, 30774.8, 32361.7, 33242.0, 29099.6, 30092.4, 32734.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [4669.2, 3198.3, 3252.0, 1930.5, 2902.6, 2928.7, 3946.7, 4051.5, 3081.4, 3046.3, 2902.9, 3750.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [68108.7, 71660.9, 75806.4, 42217.4, 62298.3, 61281.9, 53695.7, 64546.5, 62570.4, 60368.7, 56579.0, 63787.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.1, 1.9, 1.4, 1.1, 2.0, 1.3, 1.7, 1.7, 1.9, 1.2, 1.4, 1.6]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [18186.3, 18219.7, 19870.3, 12513.3, 15413.1, 15726.8, 15680.2, 16890.0, 14603.6, 17704.5, 14222.5, 17170.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [905.4, 849.6, 808.8, 547.8, 794.9, 654.1, 763.5, 860.5, 791.5, 798.4, 667.7, 882.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [13158.0, 8429.4, 10848.0, 11569.4, 11911.3, 8539.4, 15125.1, 10991.3, 5892.3, 8657.8, 8137.4, 12937.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [1280.2, 858.7, 1042.4, 1156.7, 1141.5, 851.7, 1395.7, 1098.2, 629.0, 899.1, 819.0, 1233.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [30461.1, 22198.7, 24478.9, 31175.6, 31943.1, 17261.9, 35373.7, 30637.1, 16961.6, 22644.9, 23751.1, 32104.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.2, 1.0, 1.5, 0.8, 1.0, 1.1, 2.3, 1.1, 0.7, 0.7, 0.9, 0.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [9951.3, 7008.1, 7229.8, 9958.0, 9552.2, 5399.5, 10287.1, 8934.5, 5176.3, 7065.3, 6500.1, 9973.6]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [295.6, 232.2, 265.3, 275.9, 291.4, 196.9, 362.3, 300.1, 153.3, 231.9, 202.9, 291.7]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 12
    line [648.8, 451.0, 532.3, 625.2, 352.1, 353.6, 517.7, 294.0, 303.3, 562.7, 478.3, 431.6]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 12
    line [5245.3, 3804.5, 4306.4, 3519.8, 5135.7, 4590.1, 5414.2, 4531.8, 3249.8, 4401.7, 4133.2, 5643.5]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 12
    line [2780.0, 2903.7, 1969.5, 1580.4, 2830.6, 1939.5, 2595.0, 2923.3, 1532.7, 2950.3, 2072.1, 2967.3]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 12
    line [1566.5, 1082.5, 1636.5, 1120.3, 1667.0, 739.3, 863.9, 1654.3, 1622.4, 1034.5, 1282.9, 895.7]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 12
    line [38.4, 45.2, 34.0, 42.4, 32.4, 36.3, 36.9, 41.1, 31.0, 42.7, 45.4, 44.2]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 12
    line [260.3, 256.5, 213.5, 172.8, 258.1, 219.1, 269.8, 260.4, 167.3, 261.5, 213.8, 267.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 12
    line [755372.8, 643335.3, 840593.0, 677052.9, 785834.6, 447036.7, 596510.8, 938603.9, 746247.0, 530871.0, 646434.9, 470872.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 12
    line [450019.9, 386255.9, 516199.7, 409422.1, 470173.7, 268513.9, 351133.1, 563136.9, 462419.6, 318613.6, 381721.1, 289939.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 12
    line [1211615.7, 1025435.3, 1382544.8, 1109463.6, 1309554.5, 724338.0, 964863.9, 1612225.1, 1206519.5, 859505.5, 1057000.9, 747682.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 12
    line [2.1, 2.4, 2.5, 2.5, 2.2, 2.3, 3.4, 2.5, 2.2, 2.1, 2.3, 2.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 12
    line [13279.0, 8339.0, 11562.3, 8141.6, 13210.6, 6162.0, 8838.7, 15537.4, 11593.8, 7516.6, 8968.2, 6856.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [544.4, 463.4, 584.8, 444.6, 569.7, 331.5, 461.1, 620.5, 563.1, 490.7, 564.3, 421.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 12
    line [121470.1, 79686.1, 103625.3, 127661.2, 100448.7, 106251.2, 106137.2, 131623.8, 94646.0, 115888.9, 127506.7, 129294.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 12
    line [74703.0, 46699.4, 60701.8, 74330.6, 58665.5, 63669.7, 61809.0, 76680.7, 55753.7, 68358.3, 75102.5, 72258.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 12
    line [217228.4, 134954.8, 180781.0, 223302.7, 178084.1, 192467.5, 181373.0, 226362.4, 166216.6, 204595.4, 221204.2, 218412.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.5, 2.4, 2.2, 1.8, 2.0, 2.2, 2.3, 2.3, 1.8, 2.8, 2.0, 2.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 12
    line [13239.5, 6151.5, 9835.8, 11064.6, 7944.4, 9176.7, 8000.5, 9779.7, 8686.4, 10592.2, 10166.9, 13669.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [343.3, 199.6, 274.7, 328.3, 270.9, 279.1, 287.0, 310.2, 271.2, 330.5, 353.4, 380.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 12
    line [21378.5, 26026.2, 24174.5, 15497.0, 21738.3, 18653.7, 19957.8, 24248.5, 21634.7, 22269.4, 20117.1, 22155.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 12
    line [10758.2, 12413.2, 12867.8, 7685.3, 9918.1, 9292.0, 9642.4, 11908.8, 9962.5, 10498.9, 10509.3, 10673.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 12
    line [50886.2, 58244.0, 54192.1, 36278.0, 46768.7, 43658.1, 44783.7, 51449.1, 47835.8, 48264.6, 45370.0, 52288.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 12
    line [1.8, 2.2, 1.0, 1.2, 2.3, 1.3, 1.5, 1.4, 1.5, 1.1, 1.3, 1.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 12
    line [10427.3, 9883.8, 9577.1, 5530.9, 7339.8, 8018.7, 7521.6, 9303.4, 8476.5, 9048.1, 8017.8, 10826.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 12
    line [178.1, 212.9, 196.0, 127.1, 182.7, 156.4, 173.1, 177.3, 168.5, 212.5, 186.0, 215.9]
```
