# Compose performance

Latest: `1b29d75f1424a450067cfa6d395a52fbf97868b4` on 2026-12-07T182023Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 3.62 ms | 3.76 ms | +4.0% |
| animate-many/memory/mounted | 2230 KiB | 2230 KiB | -0.4% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 1.07 ms | 1.11 ms | +11.0% |
| animated-navigation.extreme/compose/burst | 6.88 ms | 7.80 ms | -3.7% |
| animated-navigation.extreme/compose/cold | 10.47 ms | 13.45 ms | +14.9% |
| animated-navigation.extreme/compose/counts | 79.71 ms | 79.71 ms | +23.9% |
| animated-navigation.extreme/compose/settle | 1.6 µs | 1.8 µs | +18.7% |
| animated-navigation.extreme/compose/steady | 28.74 ms | 29.71 ms | +19.2% |
| animated-navigation.extreme/compose/teardown | 2.76 ms | 3.36 ms | +15.2% |
| animated-navigation.extreme/memory/mounted | 7109 KiB | 7109 KiB | -0.1% |
| animated-navigation.extreme/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| animated-navigation.extreme/plain/burst | 1.11 ms | 1.29 ms | +11.3% |
| animated-navigation.extreme/plain/cold | 4.65 ms | 9.64 ms | +12.5% |
| animated-navigation.extreme/plain/settle | 1.1 µs | 1.7 µs | +61.9% |
| animated-navigation.extreme/plain/steady | 14.65 ms | 14.95 ms | +10.1% |
| animated-navigation.extreme/plain/teardown | 3.60 ms | 4.36 ms | -2.8% |
| animated-navigation.large/compose/burst | 4.19 ms | 4.50 ms | +84.5% |
| animated-navigation.large/compose/cold | 6.02 ms | 9.04 ms | +61.2% |
| animated-navigation.large/compose/counts | 68.02 ms | 68.02 ms | +91.2% |
| animated-navigation.large/compose/settle | 1.3 µs | 2.5 µs | +73.8% |
| animated-navigation.large/compose/steady | 28.75 ms | 29.60 ms | +99.0% |
| animated-navigation.large/compose/teardown | 1.48 ms | 2.26 ms | +70.7% |
| animated-navigation.large/memory/mounted | 3554 KiB | 3554 KiB | -0.2% |
| animated-navigation.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| animated-navigation.large/plain/burst | 648.5 µs | 731.7 µs | +61.9% |
| animated-navigation.large/plain/cold | 2.38 ms | 5.75 ms | +109.3% |
| animated-navigation.large/plain/settle | 1.1 µs | 1.3 µs | +147.6% |
| animated-navigation.large/plain/steady | 8.44 ms | 8.58 ms | +59.8% |
| animated-navigation.large/plain/teardown | 1.46 ms | 2.05 ms | +69.2% |
| animated-navigation.medium/compose/burst | 1.50 ms | 1.54 ms | +125.5% |
| animated-navigation.medium/compose/cold | 2.42 ms | 4.70 ms | +100.6% |
| animated-navigation.medium/compose/counts | 26.92 ms | 26.92 ms | +111.1% |
| animated-navigation.medium/compose/settle | 1.3 µs | 2.1 µs | +30.3% |
| animated-navigation.medium/compose/steady | 11.32 ms | 11.63 ms | +123.0% |
| animated-navigation.medium/compose/teardown | 534.4 µs | 582.0 µs | +34.8% |
| animated-navigation.medium/memory/mounted | 1175 KiB | 1175 KiB | +0.7% |
| animated-navigation.medium/memory/teardown | 1 KiB | 1 KiB | — |
| animated-navigation.medium/plain/burst | 262.3 µs | 449.0 µs | +107.3% |
| animated-navigation.medium/plain/cold | 1.09 ms | 2.71 ms | +51.5% |
| animated-navigation.medium/plain/settle | 0.8 µs | 1.2 µs | +62.4% |
| animated-navigation.medium/plain/steady | 2.66 ms | 4.37 ms | +73.4% |
| animated-navigation.medium/plain/teardown | 415.6 µs | 696.4 µs | +176.8% |
| branch-swap/compose | 4.24 ms | 6.26 ms | +33.7% |
| branch-swap/memory/mounted | 24 KiB | 24 KiB | +0.0% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | — |
| branch-swap/plain | 3.22 ms | 4.37 ms | +32.5% |
| cold-mount-100/compose | 621.1 µs | 902.7 µs | +35.7% |
| cold-mount-100/memory/mounted | 2396 KiB | 2396 KiB | +0.0% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-100/plain | 663.3 µs | 868.7 µs | +20.0% |
| cold-mount-1000/compose | 9.04 ms | 11.87 ms | +37.0% |
| cold-mount-1000/memory/mounted | 23552 KiB | 23552 KiB | +0.0% |
| cold-mount-1000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-1000/plain | 6.09 ms | 9.97 ms | +20.7% |
| cold-mount-10000/compose | 91.49 ms | 96.46 ms | +4.7% |
| cold-mount-10000/memory/mounted | 237265 KiB | 237265 KiB | -0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | — |
| cold-mount-10000/plain | 79.45 ms | 102.34 ms | +11.9% |
| data-grid.extreme/compose/burst | 1006.21 ms | 1060.09 ms | +37.8% |
| data-grid.extreme/compose/cold | 600.24 ms | 632.78 ms | +43.3% |
| data-grid.extreme/compose/counts | 1623.85 ms | 1623.85 ms | +47.0% |
| data-grid.extreme/compose/settle | 3.0 µs | 3.5 µs | +0.0% |
| data-grid.extreme/compose/steady | 16.87 ms | 25.60 ms | +66.1% |
| data-grid.extreme/compose/teardown | 1.62 ms | 1.91 ms | +12.4% |
| data-grid.extreme/memory/mounted | 30549 KiB | 30549 KiB | +0.1% |
| data-grid.extreme/memory/teardown | 16 KiB | 16 KiB | +1500.0% |
| data-grid.extreme/plain/burst | 926.01 ms | 949.11 ms | +45.6% |
| data-grid.extreme/plain/cold | 563.85 ms | 583.33 ms | +39.3% |
| data-grid.extreme/plain/settle | 2.8 µs | 3.7 µs | -4.4% |
| data-grid.extreme/plain/steady | 19.49 ms | 23.83 ms | +79.5% |
| data-grid.extreme/plain/teardown | 690.9 µs | 879.7 µs | -5.7% |
| data-grid.large/compose/burst | 150.86 ms | 156.28 ms | +64.6% |
| data-grid.large/compose/cold | 83.01 ms | 87.46 ms | +62.8% |
| data-grid.large/compose/counts | 250.20 ms | 250.20 ms | +57.9% |
| data-grid.large/compose/settle | 2.7 µs | 3.2 µs | +66.5% |
| data-grid.large/compose/steady | 13.08 ms | 18.83 ms | +84.9% |
| data-grid.large/compose/teardown | 613.6 µs | 851.9 µs | +46.2% |
| data-grid.large/memory/mounted | 7136 KiB | 7136 KiB | +0.0% |
| data-grid.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| data-grid.large/plain/burst | 125.31 ms | 136.05 ms | +60.2% |
| data-grid.large/plain/cold | 77.28 ms | 84.05 ms | +61.5% |
| data-grid.large/plain/settle | 2.8 µs | 3.3 µs | +79.6% |
| data-grid.large/plain/steady | 10.58 ms | 14.06 ms | +59.5% |
| data-grid.large/plain/teardown | 206.7 µs | 479.3 µs | +9.3% |
| data-grid.medium/compose/burst | 51.38 ms | 57.42 ms | -0.7% |
| data-grid.medium/compose/cold | 28.09 ms | 31.78 ms | -5.3% |
| data-grid.medium/compose/counts | 99.45 ms | 99.45 ms | -4.5% |
| data-grid.medium/compose/settle | 2.1 µs | 3.6 µs | +39.2% |
| data-grid.medium/compose/steady | 7.99 ms | 13.00 ms | -23.1% |
| data-grid.medium/compose/teardown | 269.6 µs | 346.8 µs | +1.1% |
| data-grid.medium/memory/mounted | 3743 KiB | 3743 KiB | +0.2% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| data-grid.medium/plain/burst | 41.91 ms | 45.31 ms | -5.7% |
| data-grid.medium/plain/cold | 25.45 ms | 29.94 ms | -7.7% |
| data-grid.medium/plain/settle | 2.0 µs | 2.7 µs | +50.3% |
| data-grid.medium/plain/steady | 5.66 ms | 7.01 ms | -18.6% |
| data-grid.medium/plain/teardown | 80.4 µs | 226.8 µs | -10.2% |
| dense-dashboard.extreme/compose/burst | 9.89 ms | 15.09 ms | +27.9% |
| dense-dashboard.extreme/compose/cold | 358.7 µs | 723.6 µs | +32.6% |
| dense-dashboard.extreme/compose/counts | 16.71 ms | 16.71 ms | +58.5% |
| dense-dashboard.extreme/compose/settle | 1.1 µs | 1.2 µs | +102.2% |
| dense-dashboard.extreme/compose/steady | 561.5 µs | 586.1 µs | +16.9% |
| dense-dashboard.extreme/compose/teardown | 430.2 µs | 495.5 µs | +52.5% |
| dense-dashboard.extreme/memory/mounted | 1362 KiB | 1362 KiB | +1.2% |
| dense-dashboard.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| dense-dashboard.extreme/plain/burst | 4.15 ms | 7.66 ms | +27.1% |
| dense-dashboard.extreme/plain/cold | 160.0 µs | 296.8 µs | +51.8% |
| dense-dashboard.extreme/plain/settle | 0.9 µs | 1.1 µs | +107.3% |
| dense-dashboard.extreme/plain/steady | 95.8 µs | 107.9 µs | +20.1% |
| dense-dashboard.extreme/plain/teardown | 164.3 µs | 250.8 µs | +34.3% |
| dense-dashboard.large/compose/burst | 8.82 ms | 12.11 ms | +89.8% |
| dense-dashboard.large/compose/cold | 463.7 µs | 1.01 ms | +117.0% |
| dense-dashboard.large/compose/counts | 18.70 ms | 18.70 ms | +108.7% |
| dense-dashboard.large/compose/settle | 1.0 µs | 1.8 µs | -0.2% |
| dense-dashboard.large/compose/steady | 953.2 µs | 969.2 µs | +70.1% |
| dense-dashboard.large/compose/teardown | 300.8 µs | 469.8 µs | +68.3% |
| dense-dashboard.large/memory/mounted | 715 KiB | 715 KiB | +1.1% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.large/plain/burst | 4.15 ms | 5.31 ms | +80.8% |
| dense-dashboard.large/plain/cold | 162.9 µs | 406.5 µs | +90.5% |
| dense-dashboard.large/plain/settle | 1.1 µs | 1.9 µs | +1.4% |
| dense-dashboard.large/plain/steady | 145.7 µs | 158.0 µs | +53.9% |
| dense-dashboard.large/plain/teardown | 126.2 µs | 242.6 µs | +76.1% |
| dense-dashboard.medium/compose/burst | 3.74 ms | 6.55 ms | +125.3% |
| dense-dashboard.medium/compose/cold | 260.0 µs | 765.4 µs | +60.8% |
| dense-dashboard.medium/compose/counts | 5.62 ms | 5.62 ms | +88.6% |
| dense-dashboard.medium/compose/settle | 0.9 µs | 1.7 µs | +80.6% |
| dense-dashboard.medium/compose/steady | 903.8 µs | 922.9 µs | +95.2% |
| dense-dashboard.medium/compose/teardown | 163.4 µs | 568.6 µs | +101.5% |
| dense-dashboard.medium/memory/mounted | 346 KiB | 346 KiB | +0.0% |
| dense-dashboard.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| dense-dashboard.medium/plain/burst | 1.57 ms | 2.76 ms | +69.2% |
| dense-dashboard.medium/plain/cold | 123.2 µs | 268.7 µs | +100.6% |
| dense-dashboard.medium/plain/settle | 0.6 µs | 1.3 µs | +51.1% |
| dense-dashboard.medium/plain/steady | 135.1 µs | 165.2 µs | +77.9% |
| dense-dashboard.medium/plain/teardown | 50.1 µs | 86.7 µs | +56.1% |
| entities-identity-churn-10.extreme/compose/burst | 44.00 ms | 58.06 ms | +11.3% |
| entities-identity-churn-10.extreme/compose/cold | 25.19 ms | 44.21 ms | +19.8% |
| entities-identity-churn-10.extreme/compose/counts | 147.58 ms | 147.58 ms | -3.9% |
| entities-identity-churn-10.extreme/compose/settle | 2.5 µs | 4.0 µs | +12.2% |
| entities-identity-churn-10.extreme/compose/steady | 47.80 ms | 55.01 ms | -4.8% |
| entities-identity-churn-10.extreme/compose/teardown | 1.14 ms | 2.05 ms | +11.6% |
| entities-identity-churn-10.extreme/memory/mounted | 4620 KiB | 4620 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 16.56 ms | 26.20 ms | +3.3% |
| entities-identity-churn-10.extreme/plain/cold | 8.01 ms | 17.33 ms | +11.5% |
| entities-identity-churn-10.extreme/plain/settle | 2.2 µs | 2.6 µs | +22.6% |
| entities-identity-churn-10.extreme/plain/steady | 25.71 ms | 31.45 ms | -15.7% |
| entities-identity-churn-10.extreme/plain/teardown | 321.1 µs | 491.4 µs | -11.0% |
| entities-identity-churn-10.large/compose/burst | 14.03 ms | 21.10 ms | +19.0% |
| entities-identity-churn-10.large/compose/cold | 11.12 ms | 18.03 ms | -3.0% |
| entities-identity-churn-10.large/compose/counts | 60.39 ms | 60.39 ms | +11.5% |
| entities-identity-churn-10.large/compose/settle | 2.2 µs | 2.9 µs | +60.9% |
| entities-identity-churn-10.large/compose/steady | 16.16 ms | 19.40 ms | +0.8% |
| entities-identity-churn-10.large/compose/teardown | 413.7 µs | 526.6 µs | +14.5% |
| entities-identity-churn-10.large/memory/mounted | 1883 KiB | 1883 KiB | +0.0% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-10.large/plain/burst | 4.62 ms | 6.73 ms | +1.6% |
| entities-identity-churn-10.large/plain/cold | 2.47 ms | 6.42 ms | -14.9% |
| entities-identity-churn-10.large/plain/settle | 1.0 µs | 2.6 µs | -17.5% |
| entities-identity-churn-10.large/plain/steady | 8.42 ms | 11.65 ms | -5.7% |
| entities-identity-churn-10.large/plain/teardown | 105.8 µs | 138.0 µs | -13.4% |
| entities-identity-churn-10.medium/compose/burst | 10.28 ms | 15.09 ms | +110.2% |
| entities-identity-churn-10.medium/compose/cold | 7.07 ms | 10.41 ms | +63.1% |
| entities-identity-churn-10.medium/compose/counts | 47.50 ms | 47.50 ms | +95.3% |
| entities-identity-churn-10.medium/compose/settle | 2.4 µs | 3.7 µs | +42.8% |
| entities-identity-churn-10.medium/compose/steady | 11.07 ms | 12.19 ms | +118.1% |
| entities-identity-churn-10.medium/compose/teardown | 298.3 µs | 579.0 µs | +76.2% |
| entities-identity-churn-10.medium/memory/mounted | 1016 KiB | 1016 KiB | -0.8% |
| entities-identity-churn-10.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.medium/plain/burst | 2.56 ms | 4.99 ms | +69.4% |
| entities-identity-churn-10.medium/plain/cold | 2.22 ms | 3.35 ms | +32.7% |
| entities-identity-churn-10.medium/plain/settle | 1.3 µs | 1.7 µs | +42.4% |
| entities-identity-churn-10.medium/plain/steady | 5.39 ms | 7.49 ms | +91.7% |
| entities-identity-churn-10.medium/plain/teardown | 67.4 µs | 129.8 µs | +50.3% |
| entities-identity-churn-50.extreme/compose/burst | 38.23 ms | 57.54 ms | -1.9% |
| entities-identity-churn-50.extreme/compose/cold | 23.09 ms | 49.46 ms | -12.4% |
| entities-identity-churn-50.extreme/compose/counts | 331.95 ms | 331.95 ms | +9.1% |
| entities-identity-churn-50.extreme/compose/settle | 2.2 µs | 2.8 µs | -6.5% |
| entities-identity-churn-50.extreme/compose/steady | 150.51 ms | 188.55 ms | -0.2% |
| entities-identity-churn-50.extreme/compose/teardown | 1.02 ms | 1.21 ms | -9.6% |
| entities-identity-churn-50.extreme/memory/mounted | 4618 KiB | 4618 KiB | +0.0% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.extreme/plain/burst | 15.67 ms | 25.72 ms | -5.6% |
| entities-identity-churn-50.extreme/plain/cold | 7.21 ms | 15.13 ms | +10.4% |
| entities-identity-churn-50.extreme/plain/settle | 2.3 µs | 2.7 µs | +21.8% |
| entities-identity-churn-50.extreme/plain/steady | 63.69 ms | 88.57 ms | -14.6% |
| entities-identity-churn-50.extreme/plain/teardown | 329.1 µs | 448.9 µs | -24.7% |
| entities-identity-churn-50.large/compose/burst | 12.36 ms | 20.57 ms | -13.0% |
| entities-identity-churn-50.large/compose/cold | 10.34 ms | 20.70 ms | +23.6% |
| entities-identity-churn-50.large/compose/counts | 95.39 ms | 95.39 ms | -0.2% |
| entities-identity-churn-50.large/compose/settle | 1.8 µs | 2.7 µs | +17.6% |
| entities-identity-churn-50.large/compose/steady | 42.65 ms | 55.56 ms | -7.9% |
| entities-identity-churn-50.large/compose/teardown | 355.2 µs | 681.3 µs | -6.8% |
| entities-identity-churn-50.large/memory/mounted | 2000 KiB | 2000 KiB | +0.5% |
| entities-identity-churn-50.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.large/plain/burst | 4.79 ms | 13.82 ms | -2.3% |
| entities-identity-churn-50.large/plain/cold | 3.51 ms | 8.96 ms | +15.0% |
| entities-identity-churn-50.large/plain/settle | 1.7 µs | 2.8 µs | +63.7% |
| entities-identity-churn-50.large/plain/steady | 17.05 ms | 30.21 ms | -20.7% |
| entities-identity-churn-50.large/plain/teardown | 112.1 µs | 154.1 µs | +7.9% |
| entities-identity-churn-50.medium/compose/burst | 10.48 ms | 14.27 ms | +75.8% |
| entities-identity-churn-50.medium/compose/cold | 7.08 ms | 12.06 ms | +107.1% |
| entities-identity-churn-50.medium/compose/counts | 60.36 ms | 60.36 ms | +34.8% |
| entities-identity-churn-50.medium/compose/settle | 2.2 µs | 3.1 µs | +93.8% |
| entities-identity-churn-50.medium/compose/steady | 28.02 ms | 34.06 ms | +52.0% |
| entities-identity-churn-50.medium/compose/teardown | 302.4 µs | 443.4 µs | +62.2% |
| entities-identity-churn-50.medium/memory/mounted | 1122 KiB | 1122 KiB | +0.7% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.medium/plain/burst | 3.35 ms | 7.71 ms | +48.2% |
| entities-identity-churn-50.medium/plain/cold | 1.52 ms | 2.63 ms | +24.2% |
| entities-identity-churn-50.medium/plain/settle | 1.6 µs | 2.4 µs | +41.3% |
| entities-identity-churn-50.medium/plain/steady | 11.57 ms | 16.01 ms | +64.5% |
| entities-identity-churn-50.medium/plain/teardown | 84.4 µs | 109.2 µs | +54.8% |
| entities-identity-churn.extreme/compose/burst | 58.37 ms | 70.39 ms | +33.7% |
| entities-identity-churn.extreme/compose/cold | 39.72 ms | 53.36 ms | +126.5% |
| entities-identity-churn.extreme/compose/counts | 281.10 ms | 281.10 ms | +55.4% |
| entities-identity-churn.extreme/compose/settle | 2.6 µs | 3.6 µs | +39.0% |
| entities-identity-churn.extreme/compose/steady | 121.19 ms | 142.15 ms | +57.5% |
| entities-identity-churn.extreme/compose/teardown | 1.61 ms | 3.40 ms | +52.5% |
| entities-identity-churn.extreme/memory/mounted | 4994 KiB | 4994 KiB | +0.3% |
| entities-identity-churn.extreme/memory/teardown | 1 KiB | 1 KiB | — |
| entities-identity-churn.extreme/plain/burst | 22.88 ms | 35.34 ms | +42.3% |
| entities-identity-churn.extreme/plain/cold | 9.39 ms | 20.92 ms | +71.3% |
| entities-identity-churn.extreme/plain/settle | 2.6 µs | 2.9 µs | +51.4% |
| entities-identity-churn.extreme/plain/steady | 49.54 ms | 64.36 ms | +21.3% |
| entities-identity-churn.extreme/plain/teardown | 493.7 µs | 773.2 µs | +19.9% |
| entities-identity-churn.large/compose/burst | 16.69 ms | 23.99 ms | +33.2% |
| entities-identity-churn.large/compose/cold | 12.84 ms | 20.18 ms | +29.6% |
| entities-identity-churn.large/compose/counts | 110.62 ms | 110.62 ms | +61.1% |
| entities-identity-churn.large/compose/settle | 2.0 µs | 2.5 µs | -21.2% |
| entities-identity-churn.large/compose/steady | 32.20 ms | 49.56 ms | +28.9% |
| entities-identity-churn.large/compose/teardown | 436.1 µs | 530.9 µs | +36.5% |
| entities-identity-churn.large/memory/mounted | 1878 KiB | 1878 KiB | +0.0% |
| entities-identity-churn.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.large/plain/burst | 6.31 ms | 6.99 ms | +62.6% |
| entities-identity-churn.large/plain/cold | 5.63 ms | 9.54 ms | +112.4% |
| entities-identity-churn.large/plain/settle | 1.7 µs | 2.1 µs | -7.4% |
| entities-identity-churn.large/plain/steady | 15.24 ms | 19.69 ms | +44.2% |
| entities-identity-churn.large/plain/teardown | 133.9 µs | 169.2 µs | +49.8% |
| entities-identity-churn.medium/compose/burst | 8.62 ms | 12.70 ms | +22.0% |
| entities-identity-churn.medium/compose/cold | 4.31 ms | 7.68 ms | +4.6% |
| entities-identity-churn.medium/compose/counts | 37.63 ms | 37.63 ms | +10.6% |
| entities-identity-churn.medium/compose/settle | 1.6 µs | 2.2 µs | +9.9% |
| entities-identity-churn.medium/compose/steady | 11.72 ms | 16.63 ms | -1.3% |
| entities-identity-churn.medium/compose/teardown | 201.7 µs | 295.2 µs | -6.6% |
| entities-identity-churn.medium/memory/mounted | 1078 KiB | 1078 KiB | +0.0% |
| entities-identity-churn.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| entities-identity-churn.medium/plain/burst | 2.13 ms | 6.27 ms | -5.4% |
| entities-identity-churn.medium/plain/cold | 1.20 ms | 2.59 ms | +4.8% |
| entities-identity-churn.medium/plain/settle | 0.8 µs | 1.3 µs | -23.8% |
| entities-identity-churn.medium/plain/steady | 5.65 ms | 8.53 ms | -7.8% |
| entities-identity-churn.medium/plain/teardown | 52.3 µs | 82.9 µs | -13.5% |
| entities-integrated.extreme/compose/burst | 22.92 ms | 27.50 ms | +13.2% |
| entities-integrated.extreme/compose/cold | 141.37 ms | 198.03 ms | +51.9% |
| entities-integrated.extreme/compose/counts | 459.69 ms | 459.69 ms | +50.1% |
| entities-integrated.extreme/compose/settle | 2.5 µs | 3.5 µs | +6.3% |
| entities-integrated.extreme/compose/steady | 120.23 ms | 165.28 ms | +39.6% |
| entities-integrated.extreme/compose/teardown | 75.27 ms | 88.10 ms | +40.7% |
| entities-integrated.extreme/memory/mounted | 43826 KiB | 43826 KiB | -0.0% |
| entities-integrated.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.extreme/plain/burst | 9.65 ms | 12.51 ms | +42.8% |
| entities-integrated.extreme/plain/cold | 41.88 ms | 89.61 ms | +71.5% |
| entities-integrated.extreme/plain/settle | 2.5 µs | 3.7 µs | +28.3% |
| entities-integrated.extreme/plain/steady | 37.99 ms | 61.95 ms | +34.6% |
| entities-integrated.extreme/plain/teardown | 35.60 ms | 39.69 ms | +42.2% |
| entities-integrated.large/compose/burst | 9.68 ms | 18.18 ms | +15.2% |
| entities-integrated.large/compose/cold | 42.37 ms | 58.75 ms | +46.2% |
| entities-integrated.large/compose/counts | 181.16 ms | 181.16 ms | +59.7% |
| entities-integrated.large/compose/settle | 1.8 µs | 2.6 µs | -3.5% |
| entities-integrated.large/compose/steady | 50.78 ms | 60.73 ms | +39.3% |
| entities-integrated.large/compose/teardown | 18.40 ms | 24.69 ms | +48.8% |
| entities-integrated.large/memory/mounted | 18085 KiB | 18085 KiB | -0.0% |
| entities-integrated.large/memory/teardown | 9 KiB | 9 KiB | +0.0% |
| entities-integrated.large/plain/burst | 3.22 ms | 6.40 ms | +49.6% |
| entities-integrated.large/plain/cold | 9.71 ms | 18.82 ms | +42.0% |
| entities-integrated.large/plain/settle | 1.6 µs | 3.7 µs | +21.8% |
| entities-integrated.large/plain/steady | 16.44 ms | 22.84 ms | +62.9% |
| entities-integrated.large/plain/teardown | 7.31 ms | 8.53 ms | +54.8% |
| entities-integrated.medium/compose/burst | 7.02 ms | 13.85 ms | +41.5% |
| entities-integrated.medium/compose/cold | 18.38 ms | 27.92 ms | +18.3% |
| entities-integrated.medium/compose/counts | 103.91 ms | 103.91 ms | +62.8% |
| entities-integrated.medium/compose/settle | 1.6 µs | 2.1 µs | -22.7% |
| entities-integrated.medium/compose/steady | 39.09 ms | 46.90 ms | +57.4% |
| entities-integrated.medium/compose/teardown | 7.45 ms | 9.63 ms | -3.4% |
| entities-integrated.medium/memory/mounted | 9843 KiB | 9843 KiB | +0.1% |
| entities-integrated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-integrated.medium/plain/burst | 2.41 ms | 5.61 ms | +52.2% |
| entities-integrated.medium/plain/cold | 5.54 ms | 15.24 ms | -1.3% |
| entities-integrated.medium/plain/settle | 1.5 µs | 1.8 µs | -21.4% |
| entities-integrated.medium/plain/steady | 12.88 ms | 18.28 ms | +71.4% |
| entities-integrated.medium/plain/teardown | 2.87 ms | 3.80 ms | +0.2% |
| entities-relevance-saturated.extreme/compose/burst | 78.38 ms | 93.77 ms | +9.8% |
| entities-relevance-saturated.extreme/compose/cold | 23.24 ms | 34.21 ms | -6.3% |
| entities-relevance-saturated.extreme/compose/counts | 214.55 ms | 214.55 ms | +11.2% |
| entities-relevance-saturated.extreme/compose/settle | 2.3 µs | 3.0 µs | +3.9% |
| entities-relevance-saturated.extreme/compose/steady | 48.19 ms | 83.32 ms | -5.6% |
| entities-relevance-saturated.extreme/compose/teardown | 12.92 ms | 14.05 ms | +0.5% |
| entities-relevance-saturated.extreme/memory/mounted | 12695 KiB | 12695 KiB | -3.6% |
| entities-relevance-saturated.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 17.98 ms | 33.40 ms | +11.7% |
| entities-relevance-saturated.extreme/plain/cold | 8.17 ms | 23.13 ms | +14.0% |
| entities-relevance-saturated.extreme/plain/settle | 2.3 µs | 3.3 µs | -1.5% |
| entities-relevance-saturated.extreme/plain/steady | 79.97 ms | 114.93 ms | -15.1% |
| entities-relevance-saturated.extreme/plain/teardown | 3.60 ms | 5.86 ms | +32.0% |
| entities-relevance-saturated.large/compose/burst | 29.81 ms | 35.68 ms | +25.3% |
| entities-relevance-saturated.large/compose/cold | 9.87 ms | 20.87 ms | +4.4% |
| entities-relevance-saturated.large/compose/counts | 97.87 ms | 97.87 ms | +23.2% |
| entities-relevance-saturated.large/compose/settle | 2.6 µs | 3.1 µs | +87.5% |
| entities-relevance-saturated.large/compose/steady | 17.29 ms | 23.43 ms | +15.3% |
| entities-relevance-saturated.large/compose/teardown | 3.35 ms | 4.72 ms | +17.7% |
| entities-relevance-saturated.large/memory/mounted | 5281 KiB | 5281 KiB | -0.3% |
| entities-relevance-saturated.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-relevance-saturated.large/plain/burst | 6.33 ms | 9.20 ms | +8.3% |
| entities-relevance-saturated.large/plain/cold | 3.29 ms | 8.58 ms | +8.3% |
| entities-relevance-saturated.large/plain/settle | 2.3 µs | 2.9 µs | +54.1% |
| entities-relevance-saturated.large/plain/steady | 29.63 ms | 41.07 ms | -6.3% |
| entities-relevance-saturated.large/plain/teardown | 1.44 ms | 1.75 ms | +48.0% |
| entities-relevance-saturated.medium/compose/burst | 10.28 ms | 15.25 ms | +11.8% |
| entities-relevance-saturated.medium/compose/cold | 4.38 ms | 9.15 ms | -5.4% |
| entities-relevance-saturated.medium/compose/counts | 30.37 ms | 30.37 ms | +6.7% |
| entities-relevance-saturated.medium/compose/settle | 1.0 µs | 1.3 µs | -20.1% |
| entities-relevance-saturated.medium/compose/steady | 5.97 ms | 7.73 ms | -21.6% |
| entities-relevance-saturated.medium/compose/teardown | 905.0 µs | 1.28 ms | -3.4% |
| entities-relevance-saturated.medium/memory/mounted | 2636 KiB | 2636 KiB | +0.0% |
| entities-relevance-saturated.medium/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-relevance-saturated.medium/plain/burst | 2.28 ms | 3.78 ms | +6.5% |
| entities-relevance-saturated.medium/plain/cold | 1.38 ms | 3.57 ms | +1.3% |
| entities-relevance-saturated.medium/plain/settle | 0.8 µs | 1.0 µs | -34.9% |
| entities-relevance-saturated.medium/plain/steady | 12.88 ms | 19.97 ms | -4.6% |
| entities-relevance-saturated.medium/plain/teardown | 350.1 µs | 423.3 µs | -5.0% |
| entities-relevance-sweep.extreme/compose/burst | 120.09 ms | 146.60 ms | +8.4% |
| entities-relevance-sweep.extreme/compose/cold | 22.80 ms | 51.63 ms | -15.6% |
| entities-relevance-sweep.extreme/compose/counts | 298.97 ms | 298.97 ms | -5.3% |
| entities-relevance-sweep.extreme/compose/settle | 2.3 µs | 4.0 µs | -10.7% |
| entities-relevance-sweep.extreme/compose/steady | 98.21 ms | 120.54 ms | -13.6% |
| entities-relevance-sweep.extreme/compose/teardown | 12.33 ms | 14.66 ms | -5.2% |
| entities-relevance-sweep.extreme/memory/mounted | 13195 KiB | 13195 KiB | -0.1% |
| entities-relevance-sweep.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| entities-relevance-sweep.extreme/plain/burst | 37.39 ms | 43.01 ms | +5.0% |
| entities-relevance-sweep.extreme/plain/cold | 8.77 ms | 34.64 ms | +6.3% |
| entities-relevance-sweep.extreme/plain/settle | 2.4 µs | 4.0 µs | -6.8% |
| entities-relevance-sweep.extreme/plain/steady | 25.39 ms | 43.61 ms | -14.2% |
| entities-relevance-sweep.extreme/plain/teardown | 3.64 ms | 4.71 ms | +14.8% |
| entities-relevance-sweep.large/compose/burst | 41.45 ms | 56.40 ms | +4.1% |
| entities-relevance-sweep.large/compose/cold | 10.32 ms | 16.70 ms | +10.7% |
| entities-relevance-sweep.large/compose/counts | 129.15 ms | 129.15 ms | +10.9% |
| entities-relevance-sweep.large/compose/settle | 2.3 µs | 2.8 µs | +40.0% |
| entities-relevance-sweep.large/compose/steady | 37.16 ms | 46.51 ms | -11.4% |
| entities-relevance-sweep.large/compose/teardown | 3.40 ms | 4.49 ms | +10.6% |
| entities-relevance-sweep.large/memory/mounted | 5313 KiB | 5313 KiB | +0.2% |
| entities-relevance-sweep.large/memory/teardown | 8 KiB | 8 KiB | — |
| entities-relevance-sweep.large/plain/burst | 12.59 ms | 20.63 ms | +30.1% |
| entities-relevance-sweep.large/plain/cold | 3.32 ms | 7.20 ms | -28.4% |
| entities-relevance-sweep.large/plain/settle | 2.1 µs | 3.3 µs | +49.5% |
| entities-relevance-sweep.large/plain/steady | 11.67 ms | 16.55 ms | +21.1% |
| entities-relevance-sweep.large/plain/teardown | 1.43 ms | 1.79 ms | +75.6% |
| entities-relevance-sweep.medium/compose/burst | 21.43 ms | 27.28 ms | +6.9% |
| entities-relevance-sweep.medium/compose/cold | 6.13 ms | 15.72 ms | +27.2% |
| entities-relevance-sweep.medium/compose/counts | 68.51 ms | 68.51 ms | +9.5% |
| entities-relevance-sweep.medium/compose/settle | 1.5 µs | 2.2 µs | -13.5% |
| entities-relevance-sweep.medium/compose/steady | 19.53 ms | 24.63 ms | -4.8% |
| entities-relevance-sweep.medium/compose/teardown | 1.34 ms | 1.83 ms | +3.0% |
| entities-relevance-sweep.medium/memory/mounted | 2636 KiB | 2636 KiB | -0.3% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-sweep.medium/plain/burst | 5.37 ms | 6.86 ms | +17.7% |
| entities-relevance-sweep.medium/plain/cold | 1.76 ms | 5.36 ms | -16.7% |
| entities-relevance-sweep.medium/plain/settle | 0.9 µs | 1.2 µs | -28.7% |
| entities-relevance-sweep.medium/plain/steady | 4.61 ms | 8.81 ms | +6.4% |
| entities-relevance-sweep.medium/plain/teardown | 424.5 µs | 779.4 µs | -2.0% |
| entity-labels-sparse.extreme/compose/burst | 41.10 ms | 54.19 ms | +78.4% |
| entity-labels-sparse.extreme/compose/cold | 28.37 ms | 36.35 ms | +73.7% |
| entity-labels-sparse.extreme/compose/counts | 118.79 ms | 118.79 ms | +67.6% |
| entity-labels-sparse.extreme/compose/settle | 2.9 µs | 3.8 µs | +103.3% |
| entity-labels-sparse.extreme/compose/steady | 4.99 ms | 5.93 ms | +88.6% |
| entity-labels-sparse.extreme/compose/teardown | 17.69 ms | 21.63 ms | +70.5% |
| entity-labels-sparse.extreme/memory/mounted | 12972 KiB | 12972 KiB | -0.1% |
| entity-labels-sparse.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| entity-labels-sparse.extreme/plain/burst | 13.44 ms | 17.09 ms | +118.1% |
| entity-labels-sparse.extreme/plain/cold | 12.15 ms | 19.62 ms | +111.3% |
| entity-labels-sparse.extreme/plain/settle | 2.6 µs | 3.3 µs | +143.8% |
| entity-labels-sparse.extreme/plain/steady | 1.16 ms | 1.49 ms | +52.2% |
| entity-labels-sparse.extreme/plain/teardown | 8.32 ms | 9.34 ms | +66.7% |
| entity-labels-sparse.large/compose/burst | 16.13 ms | 19.06 ms | +67.7% |
| entity-labels-sparse.large/compose/cold | 12.93 ms | 18.60 ms | +75.7% |
| entity-labels-sparse.large/compose/counts | 58.71 ms | 58.71 ms | +91.5% |
| entity-labels-sparse.large/compose/settle | 2.3 µs | 2.9 µs | +70.9% |
| entity-labels-sparse.large/compose/steady | 2.25 ms | 3.69 ms | +64.7% |
| entity-labels-sparse.large/compose/teardown | 5.68 ms | 7.60 ms | +69.6% |
| entity-labels-sparse.large/memory/mounted | 6744 KiB | 6744 KiB | -0.1% |
| entity-labels-sparse.large/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.large/plain/burst | 5.38 ms | 6.96 ms | +68.3% |
| entity-labels-sparse.large/plain/cold | 5.48 ms | 7.96 ms | +96.0% |
| entity-labels-sparse.large/plain/settle | 1.2 µs | 1.7 µs | +1.0% |
| entity-labels-sparse.large/plain/steady | 491.3 µs | 521.8 µs | +32.2% |
| entity-labels-sparse.large/plain/teardown | 2.27 ms | 2.83 ms | +33.8% |
| entity-labels-sparse.medium/compose/burst | 3.97 ms | 4.75 ms | +42.1% |
| entity-labels-sparse.medium/compose/cold | 3.05 ms | 5.85 ms | +30.0% |
| entity-labels-sparse.medium/compose/counts | 11.83 ms | 11.83 ms | +14.9% |
| entity-labels-sparse.medium/compose/settle | 1.0 µs | 1.2 µs | +83.2% |
| entity-labels-sparse.medium/compose/steady | 601.4 µs | 740.7 µs | +33.1% |
| entity-labels-sparse.medium/compose/teardown | 1.03 ms | 1.33 ms | +36.0% |
| entity-labels-sparse.medium/memory/mounted | 2978 KiB | 2978 KiB | +0.0% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels-sparse.medium/plain/burst | 951.6 µs | 1.89 ms | +34.1% |
| entity-labels-sparse.medium/plain/cold | 1.26 ms | 2.05 ms | +62.4% |
| entity-labels-sparse.medium/plain/settle | 0.9 µs | 1.0 µs | +129.3% |
| entity-labels-sparse.medium/plain/steady | 155.6 µs | 204.5 µs | +27.1% |
| entity-labels-sparse.medium/plain/teardown | 413.4 µs | 467.1 µs | +37.3% |
| entity-labels.extreme/compose/burst | 33.75 ms | 40.19 ms | +3.6% |
| entity-labels.extreme/compose/cold | 28.13 ms | 40.64 ms | +27.0% |
| entity-labels.extreme/compose/counts | 130.56 ms | 130.56 ms | +7.6% |
| entity-labels.extreme/compose/settle | 2.3 µs | 3.5 µs | -3.6% |
| entity-labels.extreme/compose/steady | 30.38 ms | 35.11 ms | +30.5% |
| entity-labels.extreme/compose/teardown | 14.11 ms | 14.68 ms | +4.9% |
| entity-labels.extreme/memory/mounted | 13468 KiB | 13468 KiB | -0.1% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.extreme/plain/burst | 8.53 ms | 18.70 ms | -17.5% |
| entity-labels.extreme/plain/cold | 11.49 ms | 18.63 ms | +32.5% |
| entity-labels.extreme/plain/settle | 1.3 µs | 1.6 µs | -19.2% |
| entity-labels.extreme/plain/steady | 859.2 µs | 1.04 ms | -20.0% |
| entity-labels.extreme/plain/teardown | 6.31 ms | 7.06 ms | -9.0% |
| entity-labels.large/compose/burst | 18.00 ms | 22.30 ms | +68.8% |
| entity-labels.large/compose/cold | 15.44 ms | 21.00 ms | +66.7% |
| entity-labels.large/compose/counts | 75.70 ms | 75.70 ms | +64.2% |
| entity-labels.large/compose/settle | 2.6 µs | 3.5 µs | +84.2% |
| entity-labels.large/compose/steady | 16.41 ms | 22.91 ms | +117.9% |
| entity-labels.large/compose/teardown | 5.98 ms | 7.01 ms | +64.5% |
| entity-labels.large/memory/mounted | 7014 KiB | 7014 KiB | +0.0% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.large/plain/burst | 6.16 ms | 6.98 ms | +127.3% |
| entity-labels.large/plain/cold | 6.16 ms | 7.92 ms | +108.6% |
| entity-labels.large/plain/settle | 1.8 µs | 2.3 µs | +76.2% |
| entity-labels.large/plain/steady | 560.5 µs | 641.8 µs | +43.8% |
| entity-labels.large/plain/teardown | 2.61 ms | 3.43 ms | +51.7% |
| entity-labels.medium/compose/burst | 5.20 ms | 7.80 ms | +24.1% |
| entity-labels.medium/compose/cold | 5.28 ms | 6.97 ms | +9.7% |
| entity-labels.medium/compose/counts | 22.93 ms | 22.93 ms | +20.1% |
| entity-labels.medium/compose/settle | 1.0 µs | 1.6 µs | -26.2% |
| entity-labels.medium/compose/steady | 5.52 ms | 6.03 ms | +27.7% |
| entity-labels.medium/compose/teardown | 1.48 ms | 1.96 ms | +11.6% |
| entity-labels.medium/memory/mounted | 3116 KiB | 3116 KiB | +0.0% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entity-labels.medium/plain/burst | 1.50 ms | 2.30 ms | +10.7% |
| entity-labels.medium/plain/cold | 1.76 ms | 4.37 ms | -18.7% |
| entity-labels.medium/plain/settle | 0.7 µs | 1.1 µs | -30.3% |
| entity-labels.medium/plain/steady | 206.5 µs | 217.4 µs | -1.5% |
| entity-labels.medium/plain/teardown | 514.4 µs | 717.2 µs | -2.9% |
| events/compose | 12.91 ms | 17.60 ms | +37.2% |
| events/memory/mounted | 1 KiB | 1 KiB | — |
| events/memory/teardown | 0 KiB | 0 KiB | — |
| events/plain | 10.77 ms | 13.36 ms | +10.7% |
| inspector.extreme/compose/burst | 8.69 ms | 9.18 ms | +16.0% |
| inspector.extreme/compose/cold | 19.95 ms | 31.17 ms | +23.0% |
| inspector.extreme/compose/counts | 40.32 ms | 40.32 ms | +32.6% |
| inspector.extreme/compose/settle | 2.6 µs | 3.1 µs | +82.8% |
| inspector.extreme/compose/steady | 278.5 µs | 308.0 µs | +37.2% |
| inspector.extreme/compose/teardown | 3.53 ms | 5.04 ms | +37.7% |
| inspector.extreme/memory/mounted | 18489 KiB | 18489 KiB | -0.0% |
| inspector.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.extreme/plain/burst | 1.63 ms | 2.28 ms | +24.2% |
| inspector.extreme/plain/cold | 8.49 ms | 11.58 ms | +20.1% |
| inspector.extreme/plain/settle | 1.2 µs | 2.2 µs | +32.7% |
| inspector.extreme/plain/steady | 97.3 µs | 104.7 µs | +16.0% |
| inspector.extreme/plain/teardown | 5.62 ms | 6.29 ms | -1.8% |
| inspector.large/compose/burst | 3.43 ms | 4.94 ms | +26.9% |
| inspector.large/compose/cold | 7.19 ms | 11.88 ms | +33.5% |
| inspector.large/compose/counts | 14.98 ms | 14.98 ms | +2.8% |
| inspector.large/compose/settle | 0.8 µs | 1.2 µs | -28.1% |
| inspector.large/compose/steady | 175.9 µs | 248.4 µs | +15.2% |
| inspector.large/compose/teardown | 966.8 µs | 1.60 ms | -2.8% |
| inspector.large/memory/mounted | 6582 KiB | 6582 KiB | -0.1% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 564.3 µs | 659.6 µs | +3.9% |
| inspector.large/plain/cold | 2.58 ms | 4.51 ms | -5.5% |
| inspector.large/plain/settle | 0.4 µs | 0.7 µs | -24.7% |
| inspector.large/plain/steady | 52.5 µs | 72.3 µs | -11.4% |
| inspector.large/plain/teardown | 1.35 ms | 1.76 ms | -13.5% |
| inspector.medium/compose/burst | 776.7 µs | 1.13 ms | +11.2% |
| inspector.medium/compose/cold | 1.52 ms | 2.54 ms | +70.3% |
| inspector.medium/compose/counts | 3.04 ms | 3.04 ms | +24.5% |
| inspector.medium/compose/settle | 0.6 µs | 1.3 µs | +62.2% |
| inspector.medium/compose/steady | 118.4 µs | 162.1 µs | +16.9% |
| inspector.medium/compose/teardown | 253.8 µs | 370.5 µs | +19.7% |
| inspector.medium/memory/mounted | 1880 KiB | 1880 KiB | +0.0% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 165.7 µs | 219.3 µs | +23.9% |
| inspector.medium/plain/cold | 1.00 ms | 1.61 ms | +95.9% |
| inspector.medium/plain/settle | 0.4 µs | 0.5 µs | +72.0% |
| inspector.medium/plain/steady | 44.8 µs | 72.0 µs | +24.5% |
| inspector.medium/plain/teardown | 266.2 µs | 345.8 µs | +17.5% |
| keyed-append/compose | 1.19 ms | 2.44 ms | +60.9% |
| keyed-append/memory/mounted | 2430 KiB | 2430 KiB | +0.0% |
| keyed-append/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-append/plain | 1.79 ms | 2.73 ms | +62.5% |
| keyed-insert/compose | 3.07 ms | 4.50 ms | +107.6% |
| keyed-insert/memory/mounted | 2442 KiB | 2442 KiB | +0.0% |
| keyed-insert/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-insert/plain | 2.12 ms | 2.74 ms | +94.9% |
| keyed-prepend/compose | 3.40 ms | 3.89 ms | +8.4% |
| keyed-prepend/memory/mounted | 2438 KiB | 2438 KiB | +0.0% |
| keyed-prepend/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-prepend/plain | 1.45 ms | 1.86 ms | -18.3% |
| keyed-remove/compose | 2.03 ms | 2.37 ms | +9.3% |
| keyed-remove/memory/mounted | 2446 KiB | 2446 KiB | +0.4% |
| keyed-remove/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| keyed-remove/plain | 1.26 ms | 1.82 ms | -0.1% |
| keyed-replace/compose | 62.67 ms | 65.37 ms | +95.0% |
| keyed-replace/memory/mounted | 2473 KiB | 2473 KiB | -0.6% |
| keyed-replace/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| keyed-replace/plain | 33.98 ms | 39.70 ms | +70.7% |
| keyed-reverse/compose | 3.24 ms | 3.50 ms | +117.9% |
| keyed-reverse/memory/mounted | 2433 KiB | 2433 KiB | +0.0% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 1.45 ms | 1.56 ms | +74.5% |
| keyed-rotate/compose | 3.15 ms | 3.39 ms | +100.1% |
| keyed-rotate/memory/mounted | 2433 KiB | 2433 KiB | -0.4% |
| keyed-rotate/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-rotate/plain | 1.38 ms | 1.54 ms | +45.4% |
| keyed-shuffle/compose | 1.65 ms | 1.83 ms | +17.8% |
| keyed-shuffle/memory/mounted | 2433 KiB | 2433 KiB | +0.0% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.03 ms | 1.12 ms | +27.5% |
| mount-cycles/compose | 25.59 ms | 37.65 ms | +75.6% |
| mount-cycles/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/plain | 20.12 ms | 27.76 ms | +89.9% |
| mount-dispose/compose | 7.16 ms | 11.69 ms | +1.0% |
| mount-dispose/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 6.63 ms | 9.30 ms | +10.6% |
| ordered-window-scroll/compose | 201.3 µs | 209.8 µs | +13.4% |
| ordered-window-scroll/memory/mounted | 1198 KiB | 1198 KiB | +0.6% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/compose | 6.38 ms | 7.25 ms | +21.6% |
| projection-keyed-append-500/memory/mounted | 3418 KiB | 3418 KiB | +0.0% |
| projection-keyed-append-500/memory/teardown | 8 KiB | 8 KiB | — |
| projection-keyed-append-500/plain | 2.26 ms | 2.67 ms | +53.0% |
| projection-observe-100/compose | 1.09 ms | 1.70 ms | +3.5% |
| projection-observe-100/memory/mounted | 74 KiB | 74 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-selection-500/compose | 1.42 ms | 1.51 ms | +34.0% |
| projection-selection-500/memory/mounted | 4334 KiB | 4334 KiB | -0.2% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-selection-500/plain | 180.5 µs | 193.5 µs | +14.6% |
| scene-2d.extreme/compose/burst | 28.65 ms | 52.12 ms | +17.1% |
| scene-2d.extreme/compose/cold | 12.00 ms | 29.39 ms | +26.9% |
| scene-2d.extreme/compose/counts | 222.32 ms | 222.32 ms | +21.2% |
| scene-2d.extreme/compose/settle | 2.5 µs | 3.2 µs | +16.0% |
| scene-2d.extreme/compose/steady | 96.39 ms | 104.68 ms | +25.8% |
| scene-2d.extreme/compose/teardown | 1.38 ms | 2.30 ms | +36.0% |
| scene-2d.extreme/memory/mounted | 10298 KiB | 10298 KiB | +0.0% |
| scene-2d.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.extreme/plain/burst | 9.69 ms | 17.18 ms | +16.8% |
| scene-2d.extreme/plain/cold | 1.94 ms | 3.71 ms | +40.6% |
| scene-2d.extreme/plain/settle | 2.3 µs | 4.0 µs | +22.1% |
| scene-2d.extreme/plain/steady | 54.38 ms | 61.88 ms | +20.2% |
| scene-2d.extreme/plain/teardown | 726.3 µs | 878.1 µs | +41.7% |
| scene-2d.large/compose/burst | 20.66 ms | 27.68 ms | -23.9% |
| scene-2d.large/compose/cold | 5.92 ms | 7.81 ms | +36.8% |
| scene-2d.large/compose/counts | 164.26 ms | 164.26 ms | +8.8% |
| scene-2d.large/compose/settle | 2.0 µs | 4.9 µs | +9.7% |
| scene-2d.large/compose/steady | 75.55 ms | 81.38 ms | +12.0% |
| scene-2d.large/compose/teardown | 1.04 ms | 1.20 ms | +9.5% |
| scene-2d.large/memory/mounted | 4329 KiB | 4329 KiB | -0.0% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.large/plain/burst | 10.24 ms | 12.57 ms | +8.3% |
| scene-2d.large/plain/cold | 1.38 ms | 2.65 ms | -14.0% |
| scene-2d.large/plain/settle | 1.6 µs | 2.7 µs | -18.8% |
| scene-2d.large/plain/steady | 41.24 ms | 47.17 ms | -4.2% |
| scene-2d.large/plain/teardown | 492.4 µs | 599.6 µs | +3.2% |
| scene-2d.medium/compose/burst | 21.56 ms | 31.93 ms | +21.9% |
| scene-2d.medium/compose/cold | 4.21 ms | 5.91 ms | -7.2% |
| scene-2d.medium/compose/counts | 159.57 ms | 159.57 ms | +31.2% |
| scene-2d.medium/compose/settle | 1.7 µs | 2.7 µs | -13.6% |
| scene-2d.medium/compose/steady | 69.21 ms | 74.09 ms | +29.1% |
| scene-2d.medium/compose/teardown | 1.11 ms | 1.30 ms | +30.1% |
| scene-2d.medium/memory/mounted | 2423 KiB | 2423 KiB | +0.7% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.medium/plain/burst | 9.41 ms | 12.86 ms | +49.7% |
| scene-2d.medium/plain/cold | 1.49 ms | 3.62 ms | -33.4% |
| scene-2d.medium/plain/settle | 1.7 µs | 2.7 µs | +15.3% |
| scene-2d.medium/plain/steady | 39.81 ms | 42.38 ms | +19.3% |
| scene-2d.medium/plain/teardown | 516.2 µs | 724.6 µs | -8.7% |
| scene-3d/compose | 7.86 ms | 10.13 ms | +44.4% |
| scene-3d/memory/mounted | 1390 KiB | 1390 KiB | +0.0% |
| scene-3d/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| scene-3d/plain | 3.41 ms | 4.18 ms | +13.6% |
| session-cycle.extreme/compose/burst | 123.35 ms | 224.86 ms | +12.4% |
| session-cycle.extreme/compose/cold | 5.3 µs | 7.5 µs | +20.3% |
| session-cycle.extreme/compose/counts | 406.29 ms | 406.29 ms | +14.3% |
| session-cycle.extreme/compose/settle | 2.8 µs | 3.6 µs | +0.5% |
| session-cycle.extreme/compose/steady | 230.12 ms | 332.16 ms | +10.5% |
| session-cycle.extreme/compose/teardown | 3.1 µs | 3.4 µs | +13.2% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| session-cycle.extreme/plain/burst | 178.41 ms | 232.62 ms | +37.2% |
| session-cycle.extreme/plain/cold | 5.6 µs | 8.2 µs | +1.7% |
| session-cycle.extreme/plain/settle | 3.0 µs | 4.0 µs | +1.6% |
| session-cycle.extreme/plain/steady | 201.37 ms | 304.22 ms | -8.0% |
| session-cycle.extreme/plain/teardown | 3.0 µs | 3.5 µs | +11.6% |
| session-cycle.large/compose/burst | 65.22 ms | 82.78 ms | +63.5% |
| session-cycle.large/compose/cold | 6.2 µs | 9.2 µs | +30.9% |
| session-cycle.large/compose/counts | 154.60 ms | 154.60 ms | +22.8% |
| session-cycle.large/compose/settle | 2.6 µs | 3.2 µs | +20.1% |
| session-cycle.large/compose/steady | 78.36 ms | 109.26 ms | +9.4% |
| session-cycle.large/compose/teardown | 2.7 µs | 3.6 µs | +10.1% |
| session-cycle.large/memory/mounted | 2 KiB | 2 KiB | +0.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.large/plain/burst | 61.15 ms | 100.31 ms | +63.8% |
| session-cycle.large/plain/cold | 6.0 µs | 9.7 µs | +28.4% |
| session-cycle.large/plain/settle | 2.7 µs | 3.7 µs | +18.6% |
| session-cycle.large/plain/steady | 77.58 ms | 128.15 ms | +14.7% |
| session-cycle.large/plain/teardown | 2.2 µs | 3.0 µs | -1.3% |
| session-cycle.medium/compose/burst | 13.71 ms | 17.36 ms | +50.1% |
| session-cycle.medium/compose/cold | 4.1 µs | 6.8 µs | +63.0% |
| session-cycle.medium/compose/counts | 35.83 ms | 35.83 ms | -3.0% |
| session-cycle.medium/compose/settle | 1.7 µs | 2.4 µs | +49.0% |
| session-cycle.medium/compose/steady | 20.99 ms | 31.16 ms | +23.1% |
| session-cycle.medium/compose/teardown | 1.5 µs | 2.5 µs | +53.0% |
| session-cycle.medium/memory/mounted | 1 KiB | 1 KiB | +0.0% |
| session-cycle.medium/memory/teardown | 0 KiB | 0 KiB | — |
| session-cycle.medium/plain/burst | 10.96 ms | 15.18 ms | -12.0% |
| session-cycle.medium/plain/cold | 4.5 µs | 6.6 µs | +70.0% |
| session-cycle.medium/plain/settle | 1.8 µs | 2.9 µs | +54.0% |
| session-cycle.medium/plain/steady | 14.74 ms | 25.27 ms | +5.6% |
| session-cycle.medium/plain/teardown | 1.9 µs | 9.6 µs | +71.4% |
| spatial-scene.extreme/compose/burst | 141.53 ms | 161.46 ms | +72.3% |
| spatial-scene.extreme/compose/cold | 10.93 ms | 18.10 ms | +54.1% |
| spatial-scene.extreme/compose/counts | 242.56 ms | 242.56 ms | +42.9% |
| spatial-scene.extreme/compose/settle | 2.6 µs | 3.0 µs | +78.7% |
| spatial-scene.extreme/compose/steady | 57.45 ms | 61.83 ms | +56.7% |
| spatial-scene.extreme/compose/teardown | 4.67 ms | 6.28 ms | +63.6% |
| spatial-scene.extreme/memory/mounted | 5683 KiB | 5683 KiB | -31.7% |
| spatial-scene.extreme/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.extreme/plain/burst | 69.17 ms | 82.82 ms | +76.9% |
| spatial-scene.extreme/plain/cold | 4.23 ms | 10.17 ms | +93.4% |
| spatial-scene.extreme/plain/settle | 3.3 µs | 4.0 µs | +133.1% |
| spatial-scene.extreme/plain/steady | 84.16 ms | 99.16 ms | +52.3% |
| spatial-scene.extreme/plain/teardown | 2.06 ms | 2.81 ms | +32.9% |
| spatial-scene.large/compose/burst | 30.77 ms | 37.46 ms | +15.6% |
| spatial-scene.large/compose/cold | 3.95 ms | 6.88 ms | +34.8% |
| spatial-scene.large/compose/counts | 53.70 ms | 53.70 ms | -12.4% |
| spatial-scene.large/compose/settle | 1.7 µs | 2.5 µs | +28.1% |
| spatial-scene.large/compose/steady | 15.68 ms | 16.53 ms | -0.3% |
| spatial-scene.large/compose/teardown | 763.5 µs | 845.4 µs | +16.7% |
| spatial-scene.large/memory/mounted | 1905 KiB | 1905 KiB | +0.0% |
| spatial-scene.large/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.large/plain/burst | 12.91 ms | 17.78 ms | +9.1% |
| spatial-scene.large/plain/cold | 979.3 µs | 2.79 ms | +5.7% |
| spatial-scene.large/plain/settle | 1.0 µs | 1.4 µs | -16.0% |
| spatial-scene.large/plain/steady | 17.69 ms | 19.39 ms | -10.9% |
| spatial-scene.large/plain/teardown | 264.5 µs | 568.2 µs | +7.3% |
| spatial-scene.medium/compose/burst | 15.13 ms | 20.11 ms | +77.1% |
| spatial-scene.medium/compose/cold | 1.40 ms | 2.33 ms | +63.9% |
| spatial-scene.medium/compose/counts | 35.37 ms | 35.37 ms | +104.9% |
| spatial-scene.medium/compose/settle | 2.3 µs | 3.1 µs | +106.7% |
| spatial-scene.medium/compose/steady | 10.29 ms | 12.19 ms | +90.5% |
| spatial-scene.medium/compose/teardown | 362.3 µs | 467.7 µs | +84.0% |
| spatial-scene.medium/memory/mounted | 748 KiB | 748 KiB | +0.0% |
| spatial-scene.medium/memory/teardown | 0 KiB | 0 KiB | — |
| spatial-scene.medium/plain/burst | 6.03 ms | 11.94 ms | +76.5% |
| spatial-scene.medium/plain/cold | 624.5 µs | 1.16 ms | +108.0% |
| spatial-scene.medium/plain/settle | 2.8 µs | 4.8 µs | +211.4% |
| spatial-scene.medium/plain/steady | 9.64 ms | 10.81 ms | +61.2% |
| spatial-scene.medium/plain/teardown | 159.4 µs | 217.0 µs | +113.9% |
| status-panel/compose | 517.7 µs | 561.5 µs | +46.4% |
| status-panel/memory/mounted | 52 KiB | 52 KiB | +0.0% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | — |
| status-panel/plain | 243.7 µs | 346.6 µs | +48.8% |
| unwind/compose | 5.41 ms | 7.92 ms | +18.0% |
| unwind/memory/mounted | 0 KiB | 0 KiB | -100.0% |
| unwind/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| unwind/plain | 3.81 ms | 5.39 ms | +24.1% |
| update-batched/compose | 2.59 ms | 2.72 ms | +33.8% |
| update-batched/memory/mounted | 1983 KiB | 1983 KiB | -0.4% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 853.3 µs | 885.9 µs | +15.2% |
| update-fanout/compose | 863.9 µs | 908.1 µs | +16.9% |
| update-fanout/memory/mounted | 1934 KiB | 1934 KiB | +0.0% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | — |
| update-fanout/plain | 579.2 µs | 613.0 µs | +21.9% |
| update-leaf/compose | 36.9 µs | 41.7 µs | +1.7% |
| update-leaf/memory/mounted | 2963 KiB | 2963 KiB | +0.0% |
| update-leaf/memory/teardown | 0 KiB | 0 KiB | — |
| update-leaf/plain | 16.8 µs | 22.0 µs | -8.7% |
| update-repeated/compose | 269.8 µs | 282.5 µs | +23.1% |
| update-repeated/memory/mounted | 18 KiB | 18 KiB | +80.0% |
| update-repeated/memory/teardown | 1 KiB | 1 KiB | — |
| update-repeated/plain | 39.8 µs | 45.3 µs | +12.1% |
| virtual-filtered-list.extreme/compose/burst | 596.51 ms | 628.99 ms | +33.4% |
| virtual-filtered-list.extreme/compose/cold | 351.13 ms | 360.50 ms | +30.8% |
| virtual-filtered-list.extreme/compose/counts | 964.86 ms | 964.86 ms | +33.2% |
| virtual-filtered-list.extreme/compose/settle | 3.4 µs | 4.3 µs | +49.8% |
| virtual-filtered-list.extreme/compose/steady | 8.84 ms | 12.61 ms | +43.4% |
| virtual-filtered-list.extreme/compose/teardown | 461.1 µs | 1.12 ms | +39.1% |
| virtual-filtered-list.extreme/memory/mounted | 29270 KiB | 29270 KiB | +0.3% |
| virtual-filtered-list.extreme/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| virtual-filtered-list.extreme/plain/burst | 550.02 ms | 633.40 ms | +31.5% |
| virtual-filtered-list.extreme/plain/cold | 349.42 ms | 391.23 ms | +31.5% |
| virtual-filtered-list.extreme/plain/settle | 2.9 µs | 3.6 µs | +24.8% |
| virtual-filtered-list.extreme/plain/steady | 6.73 ms | 14.27 ms | +8.0% |
| virtual-filtered-list.extreme/plain/teardown | 201.7 µs | 422.5 µs | +75.8% |
| virtual-filtered-list.large/compose/burst | 106.14 ms | 112.64 ms | -0.1% |
| virtual-filtered-list.large/compose/cold | 61.81 ms | 64.86 ms | -2.9% |
| virtual-filtered-list.large/compose/counts | 181.37 ms | 181.37 ms | -5.8% |
| virtual-filtered-list.large/compose/settle | 2.3 µs | 3.1 µs | +3.0% |
| virtual-filtered-list.large/compose/steady | 8.00 ms | 11.84 ms | -12.8% |
| virtual-filtered-list.large/compose/teardown | 287.0 µs | 498.2 µs | +2.8% |
| virtual-filtered-list.large/memory/mounted | 6583 KiB | 6583 KiB | -0.2% |
| virtual-filtered-list.large/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| virtual-filtered-list.large/plain/burst | 91.40 ms | 98.15 ms | -5.0% |
| virtual-filtered-list.large/plain/cold | 57.60 ms | 61.83 ms | -4.0% |
| virtual-filtered-list.large/plain/settle | 2.5 µs | 2.9 µs | +14.8% |
| virtual-filtered-list.large/plain/steady | 6.86 ms | 10.53 ms | -0.5% |
| virtual-filtered-list.large/plain/teardown | 80.8 µs | 130.3 µs | -15.0% |
| virtual-filtered-list.medium/compose/burst | 19.96 ms | 22.99 ms | +7.0% |
| virtual-filtered-list.medium/compose/cold | 9.64 ms | 13.59 ms | +3.8% |
| virtual-filtered-list.medium/compose/counts | 44.78 ms | 44.78 ms | +2.6% |
| virtual-filtered-list.medium/compose/settle | 1.5 µs | 2.5 µs | +16.0% |
| virtual-filtered-list.medium/compose/steady | 7.52 ms | 11.40 ms | -6.2% |
| virtual-filtered-list.medium/compose/teardown | 173.1 µs | 305.1 µs | +10.7% |
| virtual-filtered-list.medium/memory/mounted | 1690 KiB | 1690 KiB | +0.0% |
| virtual-filtered-list.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| virtual-filtered-list.medium/plain/burst | 15.70 ms | 17.48 ms | +3.1% |
| virtual-filtered-list.medium/plain/cold | 9.19 ms | 10.35 ms | +4.2% |
| virtual-filtered-list.medium/plain/settle | 1.6 µs | 2.1 µs | +21.4% |
| virtual-filtered-list.medium/plain/steady | 4.38 ms | 7.01 ms | -20.0% |
| virtual-filtered-list.medium/plain/teardown | 49.6 µs | 89.6 µs | -14.4% |

## Trends over the last 7 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 7
    line [7066.0, 5543.7, 7237.4, 5686.9, 7152.5, 3484.8, 3623.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [7973.4, 4469.2, 6372.6, 8329.1, 6486.0, 7140.4, 6879.3]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [10165.4, 9216.8, 9665.2, 9978.1, 9734.6, 9109.4, 10469.8]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [82802.3, 50581.5, 69828.4, 88769.8, 70657.9, 64308.9, 79705.4]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.0, 1.4, 0.9, 1.2, 1.1, 1.3, 1.6]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [35005.4, 18632.4, 27080.2, 35193.8, 27318.4, 24105.6, 28744.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2433.2, 2448.0, 2047.5, 2462.7, 2150.5, 2393.6, 2758.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [3977.2, 3224.9, 4140.0, 3890.5, 2308.2, 2269.8, 4187.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [5290.3, 4827.2, 5663.1, 4686.6, 3446.3, 3731.8, 6016.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [67246.0, 49519.1, 68492.1, 64174.5, 36431.4, 35580.6, 68019.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 1.5, 1.3, 0.9, 0.7, 0.7, 1.3]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [27760.5, 21861.1, 28776.1, 27735.8, 14259.9, 14446.6, 28754.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1322.6, 1369.8, 1473.6, 1235.4, 817.3, 866.7, 1479.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [1323.9, 1003.8, 1015.7, 1393.3, 1350.3, 663.5, 1496.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [1476.2, 1252.8, 1534.1, 2020.1, 1494.5, 1206.9, 2420.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [23867.1, 19387.9, 19009.4, 26417.7, 23918.7, 12748.6, 26916.9]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.6, 0.5, 0.7, 0.6, 0.6, 1.0, 1.3]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [10761.6, 7884.6, 7858.6, 11580.8, 10732.4, 5078.4, 11322.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [324.9, 265.1, 360.2, 330.2, 364.1, 396.5, 534.4]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 7
    line [4364.7, 4110.5, 2967.2, 3933.9, 3387.8, 3169.4, 4238.1]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 7
    line [711.2, 800.6, 607.6, 477.6, 634.0, 457.8, 621.1]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 7
    line [7902.9, 7477.1, 6241.6, 4790.8, 8023.0, 6598.3, 9040.4]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 7
    line [78609.4, 92594.9, 68205.5, 61162.9, 102717.0, 87404.5, 91485.7]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [1000995.4, 649605.7, 827609.5, 817730.1, 850748.3, 730330.8, 1006206.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [577895.2, 378612.6, 488248.8, 479347.6, 508048.6, 418796.0, 600244.5]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [1654603.7, 1079198.6, 1175097.4, 1250668.3, 1290869.1, 1104561.5, 1623849.3]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.4, 2.3, 2.1, 2.5, 2.7, 3.0, 3.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [15779.8, 10502.8, 11138.1, 14441.3, 14435.6, 10156.8, 16873.6]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1548.2, 1027.8, 1454.5, 1218.9, 1300.6, 1440.2, 1619.3]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [154890.4, 128444.6, 160634.8, 131127.1, 92747.6, 91644.8, 150861.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [85427.7, 67633.1, 88323.0, 75304.4, 50982.4, 50983.5, 83011.5]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [239021.5, 215132.1, 252864.3, 233980.3, 154574.8, 158490.5, 250197.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.3, 2.6, 2.3, 2.1, 1.4, 1.6, 2.7]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [12579.7, 10061.1, 11578.2, 12301.5, 7189.3, 7072.1, 13078.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [645.5, 560.0, 667.9, 524.8, 426.5, 419.8, 613.6]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [60973.5, 38031.4, 52376.8, 60401.2, 49832.6, 51735.6, 51377.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [34661.7, 22286.8, 27784.8, 34773.5, 27032.4, 29645.8, 28088.5]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [118514.1, 79511.4, 99478.7, 120244.3, 95518.8, 104134.2, 99447.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 1.7, 2.0, 1.8, 1.8, 1.5, 2.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [11085.7, 7253.2, 10012.1, 11555.7, 9325.5, 10390.8, 7993.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [321.2, 197.5, 272.8, 300.0, 260.6, 266.7, 269.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [14803.3, 14614.1, 16726.1, 12786.5, 14954.0, 7729.6, 9887.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [494.7, 460.2, 556.3, 438.8, 498.1, 270.4, 358.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [24076.5, 20102.2, 26337.7, 16857.9, 22473.3, 10541.9, 16705.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.9, 1.4, 1.4, 1.0, 1.0, 0.5, 1.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [898.5, 738.2, 915.4, 728.4, 913.1, 480.5, 561.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [505.0, 483.9, 570.6, 456.2, 552.6, 282.2, 430.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [9267.5, 7649.3, 8819.0, 7527.5, 4153.5, 4646.2, 8819.3]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [364.9, 363.0, 352.1, 354.9, 214.0, 213.7, 463.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [17186.9, 15138.1, 17133.4, 18196.5, 9183.4, 8959.1, 18698.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 1.3, 1.0, 1.0, 1.0, 1.0, 1.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [900.6, 740.9, 960.9, 914.2, 562.5, 560.3, 953.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [293.1, 268.3, 300.4, 261.4, 176.8, 178.7, 300.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [2903.0, 2205.0, 2099.8, 2974.5, 2556.9, 1658.6, 3736.2]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [235.7, 151.9, 177.1, 197.7, 205.0, 161.7, 260.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [6235.9, 4301.7, 4056.7, 5171.3, 5243.2, 2979.6, 5620.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.7, 0.5, 0.6, 0.7, 0.8, 0.5, 0.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [900.7, 721.7, 726.3, 893.6, 900.0, 463.0, 903.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [129.6, 93.9, 92.8, 117.3, 114.1, 81.1, 163.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [43944.8, 49652.7, 47988.8, 29698.3, 43176.2, 39512.9, 43997.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [24318.3, 29383.2, 27673.1, 16670.2, 31766.8, 21022.8, 25186.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [171957.2, 186039.1, 167310.6, 123295.7, 165354.6, 153649.9, 147582.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.5, 2.4, 1.9, 1.4, 2.6, 2.2, 2.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [55777.6, 53577.7, 50133.5, 39276.8, 46710.4, 50198.8, 47802.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1166.2, 1250.5, 1210.7, 852.8, 1125.1, 1019.6, 1138.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [14223.9, 10112.5, 12562.1, 14156.6, 12318.3, 11792.5, 14027.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [10085.2, 8093.3, 10786.3, 9774.7, 8187.3, 11459.7, 11118.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [61324.7, 43273.8, 49318.3, 59239.5, 50342.9, 54154.3, 60392.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.3, 2.3, 1.3, 1.4, 1.4, 1.4, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [17757.5, 11250.2, 13808.3, 16812.4, 14226.7, 16035.4, 16162.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [402.0, 334.5, 342.0, 409.0, 328.1, 361.3, 413.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [6598.0, 5759.0, 5832.8, 7397.0, 8031.5, 4888.1, 10275.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [5533.0, 4973.6, 4379.8, 5367.7, 5532.3, 4337.6, 7073.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [36821.5, 27186.0, 29297.7, 36840.3, 37324.1, 24323.2, 47497.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.0, 0.8, 1.0, 1.0, 0.9, 1.7, 2.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [8122.5, 6013.4, 6587.9, 8257.8, 8611.3, 5074.6, 11068.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [209.9, 162.9, 178.2, 203.1, 223.5, 169.3, 298.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [43856.4, 30819.5, 39620.1, 46195.7, 34050.9, 38977.4, 38233.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [35272.0, 22316.5, 25958.4, 25272.5, 22521.0, 26364.9, 23086.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [299395.8, 224918.6, 354874.5, 344164.7, 305465.2, 304375.3, 331953.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.0, 2.3, 2.2, 2.1, 2.1, 2.4, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [138828.9, 114442.8, 130389.3, 149022.8, 141442.9, 150773.2, 150513.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1113.1, 1008.7, 1135.0, 1142.7, 938.4, 1127.0, 1018.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [14799.5, 16107.6, 15068.8, 9562.3, 14103.5, 14209.8, 12356.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [9959.0, 11012.2, 12054.0, 5995.1, 10893.4, 8360.6, 10336.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [108575.7, 122392.3, 109901.4, 70803.8, 95278.8, 95619.2, 95390.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.4, 2.3, 1.7, 1.2, 2.3, 1.5, 1.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [54663.7, 53686.1, 49520.9, 35601.7, 50620.8, 46289.8, 42648.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [426.8, 468.9, 421.4, 301.8, 417.1, 381.3, 355.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [9587.3, 8032.4, 8990.0, 8246.6, 6141.7, 5962.4, 10479.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [7363.0, 4577.9, 5476.0, 5199.7, 2955.3, 3418.1, 7079.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [66811.1, 53620.8, 58818.8, 56716.4, 42587.3, 44764.8, 60362.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.0, 2.4, 1.9, 1.3, 1.2, 1.2, 2.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [30611.6, 24331.2, 26350.4, 25439.1, 16851.3, 18430.0, 28016.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [343.8, 275.0, 275.3, 250.5, 178.5, 186.4, 302.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [56918.5, 57816.9, 64861.9, 57298.0, 41668.2, 43647.0, 58372.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [37585.3, 33439.3, 26639.5, 26370.2, 17709.3, 17537.1, 39720.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [299971.8, 290261.6, 275882.9, 246923.8, 188701.7, 180908.2, 281101.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.2, 2.5, 2.6, 2.4, 2.2, 1.9, 2.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [111100.1, 98602.0, 108843.3, 96709.2, 80918.4, 76932.9, 121187.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1695.6, 1492.8, 1554.0, 1321.7, 1121.2, 1058.9, 1614.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [14579.0, 10613.4, 14545.8, 14630.5, 14294.8, 12525.8, 16686.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [11822.7, 8962.3, 10446.4, 10920.2, 12397.9, 9905.6, 12839.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [106981.6, 68152.6, 84031.0, 81943.8, 92461.0, 68658.9, 110621.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.5, 2.0, 1.2, 1.4, 2.6, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [32130.3, 24615.2, 26060.1, 29804.4, 29026.2, 24983.5, 32204.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [444.3, 312.1, 398.7, 366.4, 398.2, 319.4, 436.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [7886.3, 5951.2, 5651.3, 7005.2, 5975.9, 7062.1, 8617.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4741.2, 4034.3, 4349.6, 4621.4, 4139.0, 4123.5, 4313.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [39739.3, 28322.1, 30443.5, 40006.1, 31482.7, 34012.1, 37625.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.9, 1.8, 0.9, 1.2, 1.2, 1.5, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [13505.6, 10554.5, 10764.4, 14004.6, 11660.6, 11870.2, 11718.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [219.7, 209.5, 176.3, 239.2, 181.0, 215.9, 201.7]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [21545.6, 16593.9, 19732.0, 18223.0, 20240.0, 20247.5, 22924.0]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [108357.4, 97604.6, 94554.7, 68774.7, 105463.9, 93079.9, 141371.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [380852.7, 318600.3, 305469.4, 235747.9, 326134.3, 306238.3, 459689.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.6, 2.6, 2.0, 2.1, 2.4, 2.5]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [108117.0, 86268.3, 85563.0, 67830.7, 94100.7, 86092.0, 120225.9]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [58095.6, 47581.7, 53524.2, 41865.2, 55282.8, 53515.4, 75270.1]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [12272.4, 8336.9, 9602.7, 10258.2, 8653.9, 8406.2, 9680.7]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [44369.0, 37505.6, 42657.7, 45583.5, 28770.4, 28986.5, 42367.0]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [167975.4, 156757.3, 178778.4, 177748.5, 126893.5, 113424.6, 181162.3]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.9, 2.2, 2.1, 2.1, 1.7, 1.9, 1.8]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [59586.7, 47559.2, 52936.9, 56323.7, 38112.9, 36462.2, 50783.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [20125.3, 18784.0, 18141.3, 18008.7, 11747.8, 12361.6, 18395.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [7716.5, 5306.9, 5607.2, 6834.3, 6801.6, 4963.2, 7021.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [21813.3, 15408.9, 18680.9, 19246.9, 18054.5, 15531.7, 18377.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [115027.8, 65603.9, 79817.6, 84277.7, 93806.3, 63815.9, 103914.5]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.9, 1.1, 1.8, 1.3, 1.5, 2.1, 1.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [43725.5, 23670.9, 26073.3, 34292.7, 37507.0, 24831.7, 39093.7]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [8434.1, 5180.9, 6439.8, 5700.6, 6849.4, 7715.0, 7453.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [68538.4, 64651.8, 71363.8, 67582.7, 73434.2, 71380.0, 78379.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [30533.7, 18067.7, 24857.5, 26173.7, 23390.4, 24799.6, 23235.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [214046.5, 183672.4, 194654.5, 212861.2, 192775.5, 192873.3, 214554.9]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.7, 2.8, 2.5, 2.4, 2.2, 2.2, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [40959.9, 41895.2, 45104.4, 49642.6, 41875.3, 51074.1, 48188.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [12574.4, 12110.7, 12281.4, 13947.6, 11981.9, 12860.5, 12920.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [25138.0, 29117.1, 26084.3, 27208.0, 22278.1, 23787.1, 29808.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [11042.2, 9049.6, 9356.3, 9991.6, 9867.0, 9457.4, 9871.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [93732.8, 86681.3, 82697.6, 91767.0, 79084.2, 79450.3, 97874.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.4, 2.9, 2.0, 1.6, 1.6, 1.4, 2.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [15319.7, 16098.0, 14467.8, 15851.3, 15552.1, 14989.2, 17287.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2935.6, 4085.6, 3071.7, 3324.2, 3016.4, 2848.0, 3351.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [11385.0, 12950.9, 11111.7, 7729.0, 12240.9, 9202.2, 10284.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4668.4, 5256.4, 5871.1, 3177.0, 5191.4, 4624.1, 4375.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [35454.1, 40535.5, 35093.2, 22790.3, 37201.8, 28456.2, 30374.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.8, 1.7, 1.2, 1.1, 2.1, 1.3, 1.0]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [7724.8, 9185.6, 7616.8, 6113.4, 6830.1, 7611.3, 5970.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1145.7, 1272.3, 1097.5, 826.3, 1385.0, 936.7, 905.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [140397.7, 148326.6, 131611.6, 81796.9, 128068.8, 110792.4, 120091.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [25019.6, 33925.3, 31218.3, 16487.5, 30058.6, 27014.9, 22800.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [373375.2, 386115.4, 369867.2, 235835.5, 339320.5, 315774.3, 298972.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.6, 2.7, 2.1, 1.5, 2.7, 2.6, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [121050.5, 127031.9, 128855.2, 88021.1, 107979.0, 113656.2, 98214.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [15043.8, 16492.8, 13210.1, 9857.1, 13678.4, 12997.9, 12325.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [41078.1, 34277.5, 38519.9, 43347.7, 37716.2, 39812.9, 41452.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [10292.0, 7577.0, 8738.7, 10809.0, 10632.3, 9326.3, 10324.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [127397.4, 84635.3, 108901.3, 131714.8, 109539.2, 116443.4, 129151.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.6, 2.2, 1.8, 1.8, 1.8, 1.6, 2.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [43098.3, 26645.0, 36343.2, 42235.9, 34420.2, 41924.3, 37163.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [3211.8, 2923.8, 3086.8, 3432.1, 3239.7, 3070.4, 3396.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [22636.1, 18106.0, 18715.3, 16105.4, 20259.8, 20051.6, 21434.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [6971.5, 6940.3, 6135.0, 3581.2, 5214.3, 4816.9, 6128.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [70724.6, 62309.9, 61495.9, 50995.3, 70898.9, 62593.0, 68509.7]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.9, 1.0, 1.6, 1.3, 1.7, 1.7, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [21462.4, 18406.4, 17783.9, 14098.3, 19390.3, 20519.7, 19530.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1468.9, 1088.2, 1098.0, 998.7, 1246.2, 1300.2, 1339.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [35492.8, 38602.6, 34853.2, 34503.4, 24137.3, 23042.5, 41104.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [25381.9, 25373.2, 24411.1, 26921.3, 16595.1, 16327.5, 28367.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [109609.2, 119787.4, 107055.1, 109314.0, 70902.7, 70865.9, 118788.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.2, 3.1, 2.5, 1.8, 1.5, 1.4, 2.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [4326.5, 4520.8, 4564.6, 4269.4, 2805.8, 2646.1, 4991.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [14348.5, 15324.6, 15509.0, 13026.3, 10207.1, 10376.6, 17694.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [14055.7, 10898.0, 14228.7, 13100.6, 10595.1, 9615.4, 16129.6]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [9940.6, 12355.7, 14006.6, 13761.2, 7721.3, 7356.6, 12926.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [47881.0, 46492.0, 47396.1, 44780.0, 29172.0, 30652.3, 58713.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.8, 1.7, 1.6, 1.3, 1.3, 1.3, 2.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [2208.7, 1616.4, 2008.0, 1870.3, 1496.1, 1364.1, 2247.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [4892.3, 4018.5, 4929.6, 4478.3, 3532.1, 3350.4, 5681.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [5473.9, 4110.7, 5427.5, 4373.5, 5080.1, 2794.1, 3971.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4287.2, 4624.6, 4364.6, 3852.2, 4096.7, 2347.0, 3052.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [19123.3, 18176.0, 18997.5, 15044.3, 18674.9, 10296.6, 11828.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.9, 1.2, 1.3, 0.7, 0.9, 0.6, 1.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [863.8, 726.5, 899.3, 732.0, 872.4, 451.8, 601.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1391.5, 1238.5, 1467.3, 1201.7, 1425.7, 756.6, 1029.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [35946.3, 27146.4, 29329.0, 24353.0, 34556.2, 32586.3, 33747.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [28235.2, 27816.7, 22586.1, 16003.2, 22804.4, 22148.9, 28127.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [154106.7, 124071.9, 108745.5, 95561.3, 141698.7, 121327.6, 130563.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.4, 1.6, 1.9, 1.6, 1.9, 2.4, 2.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [34056.0, 30224.5, 21788.0, 18348.1, 31071.1, 23273.5, 30383.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [14673.6, 12207.9, 13021.1, 10238.6, 13451.5, 13453.2, 14106.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [17732.3, 15097.1, 15259.6, 16394.6, 10029.1, 10659.1, 17995.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [16897.1, 13038.8, 15023.8, 14164.7, 7750.0, 9261.3, 15435.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [71479.3, 68708.5, 64235.0, 74282.3, 43773.9, 46093.9, 75700.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.2, 2.4, 1.8, 1.9, 1.3, 1.4, 2.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [18561.6, 12725.0, 14855.1, 17039.3, 7377.7, 7528.4, 16405.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [5599.3, 5261.8, 5232.4, 5032.5, 3577.1, 3634.9, 5979.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [5689.1, 5080.1, 4394.3, 3609.1, 5867.0, 4192.7, 5202.2]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [5193.7, 4689.2, 4341.1, 3796.9, 4646.5, 4812.1, 5277.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [26376.9, 24044.1, 20707.4, 16214.0, 24178.2, 19091.1, 22931.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 0.8, 1.2, 1.1, 1.1, 1.4, 1.0]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [6834.0, 6284.3, 4505.0, 3461.8, 6410.6, 4320.5, 5518.6]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1516.4, 1367.4, 1346.2, 1065.7, 1469.7, 1322.9, 1476.4]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 7
    line [12197.4, 14827.2, 11431.8, 11755.4, 10694.2, 9409.2, 12911.1]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [8488.5, 5878.7, 7025.5, 8978.6, 7100.4, 7491.7, 8692.7]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [19992.7, 17445.9, 18918.7, 20856.9, 16661.2, 16224.7, 19953.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [33878.1, 35074.4, 30162.2, 36223.4, 31923.4, 30405.2, 40319.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.9, 1.9, 1.0, 1.2, 1.0, 1.4, 2.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [217.2, 231.3, 192.3, 232.7, 187.9, 203.0, 278.5]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2387.5, 2847.7, 2186.6, 2630.9, 2126.2, 2564.0, 3529.4]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [3280.9, 4437.2, 4088.1, 2196.9, 3941.0, 2700.9, 3426.7]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [7897.4, 8389.0, 8199.7, 4577.1, 7277.8, 5385.1, 7190.2]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [15822.8, 17748.2, 17092.5, 12308.3, 15882.3, 14572.6, 14975.1]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.4, 1.0, 0.7, 1.2, 1.7, 1.1, 0.8]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [189.5, 217.6, 195.6, 129.9, 247.9, 152.7, 175.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1237.9, 1247.6, 1095.5, 832.6, 1525.5, 994.3, 966.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [1527.7, 1183.3, 1470.7, 1150.7, 1461.5, 698.4, 776.7]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [2017.3, 1670.7, 2283.9, 2199.8, 1775.2, 891.8, 1518.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [5005.1, 3727.9, 4751.2, 4012.8, 4772.8, 2439.8, 3036.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [0.6, 0.5, 0.7, 0.6, 0.6, 0.4, 0.6]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [192.2, 151.9, 195.4, 169.3, 193.7, 101.2, 118.4]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [405.5, 357.7, 409.6, 379.3, 410.0, 212.0, 253.8]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 7
    line [1388.4, 1121.1, 1165.5, 1246.5, 744.6, 738.8, 1188.8]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 7
    line [2947.2, 2067.9, 2230.9, 2757.4, 2776.5, 1481.1, 3074.2]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 7
    line [4310.0, 2715.8, 3384.8, 4196.1, 3253.8, 3135.6, 3399.0]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 7
    line [2195.4, 2629.4, 2645.7, 1597.5, 2154.0, 1854.7, 2026.9]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 7
    line [62427.3, 55411.9, 59007.2, 55268.0, 37452.3, 32142.3, 62668.7]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 7
    line [3260.2, 2310.3, 2308.4, 2998.5, 3130.1, 1485.3, 3235.9]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 7
    line [3123.4, 2426.1, 3070.7, 3075.5, 1510.8, 1573.2, 3147.9]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 7
    line [3153.5, 2368.2, 3156.9, 2493.3, 3173.9, 1400.1, 1649.3]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 7
    line [23507.6, 25502.7, 24268.1, 23925.0, 13826.7, 14572.5, 25590.7]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 7
    line [8589.5, 10063.8, 8321.7, 5755.2, 9096.4, 7092.4, 7164.7]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 7
    line [210.1, 255.9, 233.8, 154.5, 199.1, 177.5, 201.3]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 7
    line [12737.8, 7972.3, 14040.4, 8399.4, 13018.7, 5247.9, 6383.3]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 7
    line [1114.2, 1418.0, 1237.9, 833.8, 1092.2, 1052.3, 1089.5]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 7
    line [1383.2, 1315.4, 1053.7, 814.1, 1357.6, 1058.8, 1418.8]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [30587.6, 27153.8, 21618.8, 17819.1, 28569.3, 24469.7, 28649.9]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [10856.9, 10168.8, 11266.7, 7203.0, 9615.5, 9452.7, 11996.0]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [220548.6, 195202.9, 178735.2, 150158.9, 213045.7, 183380.8, 222317.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.5, 2.3, 1.5, 1.8, 2.2, 2.5]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [95344.4, 86399.7, 78517.3, 57748.3, 88680.4, 76654.9, 96394.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1440.2, 1108.3, 1017.0, 945.1, 1329.3, 1011.4, 1375.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [28331.7, 29194.4, 23898.9, 15283.2, 21304.2, 27141.7, 20660.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [5033.3, 5556.1, 7082.4, 4225.2, 5750.3, 4326.7, 5916.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [164944.4, 199293.7, 189399.8, 118589.2, 158304.3, 150997.5, 164263.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.3, 2.2, 1.5, 1.3, 2.2, 1.9, 2.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [78144.2, 91648.4, 90392.9, 57216.1, 74792.3, 67475.3, 75554.7]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1131.9, 1340.4, 1154.4, 679.0, 1138.3, 947.0, 1037.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [23453.3, 21799.1, 18220.6, 12056.4, 18087.1, 17677.8, 21557.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [3916.3, 3552.1, 3471.8, 3619.8, 5195.7, 4532.1, 4205.6]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [157341.3, 144619.5, 120989.0, 101507.4, 150427.7, 121616.2, 159568.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.6, 1.1, 1.6, 1.3, 1.5, 1.9, 1.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [68137.6, 66827.8, 52448.9, 42684.5, 69240.1, 53603.3, 69214.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1127.7, 851.7, 786.2, 667.7, 1018.8, 850.2, 1105.7]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 7
    line [9311.5, 7812.6, 5289.2, 4995.3, 8422.7, 5446.8, 7863.9]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [150273.0, 112911.0, 121416.5, 93176.6, 92457.5, 109726.5, 123348.4]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4.7, 4.1, 5.3, 4.0, 5.0, 4.4, 5.3]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [372778.1, 373769.6, 336406.2, 234608.4, 336859.0, 355456.5, 406289.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.2, 2.0, 2.6, 2.3, 2.3, 2.8, 2.8]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [195514.6, 187714.9, 176753.5, 161930.8, 213758.4, 208260.8, 230123.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2.7, 2.2, 2.6, 2.0, 2.3, 2.7, 3.1]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [47787.7, 38098.6, 35356.9, 27495.4, 40907.3, 39896.1, 65219.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4.7, 3.8, 4.3, 3.0, 4.1, 4.8, 6.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [137328.3, 128306.1, 108640.8, 93306.7, 132590.1, 125910.7, 154603.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.9, 2.1, 1.5, 1.7, 2.2, 2.6]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [73648.7, 75887.3, 69815.8, 56668.8, 76011.0, 71612.1, 78355.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [2.2, 1.9, 2.3, 1.5, 1.8, 2.4, 2.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [11026.1, 16918.2, 15521.5, 9797.7, 9508.7, 9134.8, 13712.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [3.4, 4.1, 3.8, 2.1, 4.3, 2.5, 4.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [38312.0, 43711.1, 41478.9, 27276.0, 35788.9, 36953.9, 35829.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.6, 2.3, 1.4, 1.0, 1.9, 1.1, 1.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [22879.8, 21158.9, 20669.5, 11234.5, 19247.9, 17048.0, 20987.0]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [1.6, 2.2, 1.3, 1.1, 1.7, 1.0, 1.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [144191.5, 140514.2, 134485.0, 130261.5, 89013.0, 82147.5, 141527.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [11248.1, 10707.8, 10302.5, 10359.6, 6592.8, 7093.9, 10933.7]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [260366.7, 236326.5, 235406.5, 250096.9, 168151.4, 169761.0, 242563.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.2, 2.7, 2.7, 1.9, 1.6, 1.4, 2.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [59382.1, 47163.0, 56325.0, 59974.6, 36771.8, 36674.9, 57452.2]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [4749.9, 5546.4, 3865.7, 3720.6, 3017.4, 2854.3, 4670.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [34412.2, 36085.4, 37382.1, 20706.1, 32140.0, 26623.2, 30774.8]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [4669.2, 3198.3, 3252.0, 1930.5, 2902.6, 2928.7, 3946.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [68108.7, 71660.9, 75806.4, 42217.4, 62298.3, 61281.9, 53695.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 1.9, 1.4, 1.1, 2.0, 1.3, 1.7]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [18186.3, 18219.7, 19870.3, 12513.3, 15413.1, 15726.8, 15680.2]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [905.4, 849.6, 808.8, 547.8, 794.9, 654.1, 763.5]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [13158.0, 8429.4, 10848.0, 11569.4, 11911.3, 8539.4, 15125.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [1280.2, 858.7, 1042.4, 1156.7, 1141.5, 851.7, 1395.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [30461.1, 22198.7, 24478.9, 31175.6, 31943.1, 17261.9, 35373.7]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.2, 1.0, 1.5, 0.8, 1.0, 1.1, 2.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [9951.3, 7008.1, 7229.8, 9958.0, 9552.2, 5399.5, 10287.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [295.6, 232.2, 265.3, 275.9, 291.4, 196.9, 362.3]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 7
    line [648.8, 451.0, 532.3, 625.2, 352.1, 353.6, 517.7]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 7
    line [5245.3, 3804.5, 4306.4, 3519.8, 5135.7, 4590.1, 5414.2]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 7
    line [2780.0, 2903.7, 1969.5, 1580.4, 2830.6, 1939.5, 2595.0]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 7
    line [1566.5, 1082.5, 1636.5, 1120.3, 1667.0, 739.3, 863.9]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 7
    line [38.4, 45.2, 34.0, 42.4, 32.4, 36.3, 36.9]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 7
    line [260.3, 256.5, 213.5, 172.8, 258.1, 219.1, 269.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 7
    line [755372.8, 643335.3, 840593.0, 677052.9, 785834.6, 447036.7, 596510.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 7
    line [450019.9, 386255.9, 516199.7, 409422.1, 470173.7, 268513.9, 351133.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 7
    line [1211615.7, 1025435.3, 1382544.8, 1109463.6, 1309554.5, 724338.0, 964863.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 7
    line [2.1, 2.4, 2.5, 2.5, 2.2, 2.3, 3.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 7
    line [13279.0, 8339.0, 11562.3, 8141.6, 13210.6, 6162.0, 8838.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [544.4, 463.4, 584.8, 444.6, 569.7, 331.5, 461.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 7
    line [121470.1, 79686.1, 103625.3, 127661.2, 100448.7, 106251.2, 106137.2]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 7
    line [74703.0, 46699.4, 60701.8, 74330.6, 58665.5, 63669.7, 61809.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 7
    line [217228.4, 134954.8, 180781.0, 223302.7, 178084.1, 192467.5, 181373.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.5, 2.4, 2.2, 1.8, 2.0, 2.2, 2.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 7
    line [13239.5, 6151.5, 9835.8, 11064.6, 7944.4, 9176.7, 8000.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [343.3, 199.6, 274.7, 328.3, 270.9, 279.1, 287.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 7
    line [21378.5, 26026.2, 24174.5, 15497.0, 21738.3, 18653.7, 19957.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 7
    line [10758.2, 12413.2, 12867.8, 7685.3, 9918.1, 9292.0, 9642.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 7
    line [50886.2, 58244.0, 54192.1, 36278.0, 46768.7, 43658.1, 44783.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 7
    line [1.8, 2.2, 1.0, 1.2, 2.3, 1.3, 1.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 7
    line [10427.3, 9883.8, 9577.1, 5530.9, 7339.8, 8018.7, 7521.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 7
    line [178.1, 212.9, 196.0, 127.1, 182.7, 156.4, 173.1]
```
