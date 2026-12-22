# Compose performance

Latest: `10f2f9ef2a8a09fda6574959a99f5c1cc78f925e` on 2026-12-22T061755Z, measured on the CI Ubuntu runner by the paired performance shards.
Each value is the median of the candidate arm's samples; p95 is shown beside it. Change compares the previous main commit.

| Benchmark | Median | p95 | Change |
| --- | --- | --- | --- |
| animate-many/compose | 3.93 ms | 4.10 ms | -26.0% |
| animate-many/memory/mounted | 2082 KiB | 2082 KiB | +0.0% |
| animate-many/memory/teardown | 0 KiB | 0 KiB | — |
| animate-many/plain | 1.30 ms | 1.35 ms | -23.0% |
| animated-navigation.extreme/compose/burst | 4.53 ms | 4.77 ms | +39.1% |
| animated-navigation.extreme/compose/cold | 6.88 ms | 7.66 ms | +9.2% |
| animated-navigation.extreme/compose/counts | 39.05 ms | 39.05 ms | -0.7% |
| animated-navigation.extreme/compose/settle | 0.9 µs | 1.5 µs | +69.4% |
| animated-navigation.extreme/compose/steady | 13.54 ms | 14.00 ms | +10.7% |
| animated-navigation.extreme/compose/teardown | 1.62 ms | 1.83 ms | +42.0% |
| animated-navigation.extreme/memory/mounted | 6518 KiB | 6518 KiB | +0.4% |
| animated-navigation.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| animated-navigation.extreme/plain/burst | 754.9 µs | 777.0 µs | +2.3% |
| animated-navigation.extreme/plain/cold | 2.73 ms | 5.48 ms | +12.8% |
| animated-navigation.extreme/plain/settle | 0.5 µs | 0.6 µs | +37.9% |
| animated-navigation.extreme/plain/steady | 10.07 ms | 10.25 ms | +5.3% |
| animated-navigation.extreme/plain/teardown | 2.69 ms | 3.12 ms | +17.2% |
| animated-navigation.large/compose/burst | 1.78 ms | 1.85 ms | -29.9% |
| animated-navigation.large/compose/cold | 3.82 ms | 5.27 ms | +8.9% |
| animated-navigation.large/compose/counts | 29.08 ms | 29.08 ms | -31.8% |
| animated-navigation.large/compose/settle | 0.7 µs | 0.8 µs | +18.7% |
| animated-navigation.large/compose/steady | 10.73 ms | 11.08 ms | -31.5% |
| animated-navigation.large/compose/teardown | 734.1 µs | 961.0 µs | -19.1% |
| animated-navigation.large/memory/mounted | 3262 KiB | 3262 KiB | +0.3% |
| animated-navigation.large/memory/teardown | 9 KiB | 9 KiB | — |
| animated-navigation.large/plain/burst | 385.1 µs | 421.8 µs | -20.1% |
| animated-navigation.large/plain/cold | 1.17 ms | 2.34 ms | -7.9% |
| animated-navigation.large/plain/settle | 0.5 µs | 0.5 µs | +7.7% |
| animated-navigation.large/plain/steady | 5.19 ms | 5.23 ms | -16.3% |
| animated-navigation.large/plain/teardown | 841.0 µs | 1.00 ms | -1.5% |
| animated-navigation.medium/compose/burst | 1.08 ms | 1.18 ms | +26.6% |
| animated-navigation.medium/compose/cold | 1.48 ms | 2.23 ms | -26.2% |
| animated-navigation.medium/compose/counts | 20.67 ms | 20.67 ms | +18.7% |
| animated-navigation.medium/compose/settle | 0.6 µs | 1.2 µs | -37.4% |
| animated-navigation.medium/compose/steady | 7.85 ms | 8.15 ms | +31.5% |
| animated-navigation.medium/compose/teardown | 349.8 µs | 487.8 µs | -28.1% |
| animated-navigation.medium/memory/mounted | 1076 KiB | 1076 KiB | +0.0% |
| animated-navigation.medium/memory/teardown | 8 KiB | 8 KiB | — |
| animated-navigation.medium/plain/burst | 223.9 µs | 271.4 µs | +13.2% |
| animated-navigation.medium/plain/cold | 566.0 µs | 1.44 ms | -41.5% |
| animated-navigation.medium/plain/settle | 0.5 µs | 0.5 µs | -4.2% |
| animated-navigation.medium/plain/steady | 2.55 ms | 2.62 ms | +15.8% |
| animated-navigation.medium/plain/teardown | 214.4 µs | 321.0 µs | -12.6% |
| branch-swap/compose | 2.45 ms | 3.55 ms | -2.2% |
| branch-swap/memory/mounted | 15 KiB | 15 KiB | -31.8% |
| branch-swap/memory/teardown | 0 KiB | 0 KiB | — |
| branch-swap/plain | 2.36 ms | 2.99 ms | +17.7% |
| cold-mount-100/compose | 593.2 µs | 831.6 µs | -5.2% |
| cold-mount-100/memory/mounted | 2446 KiB | 2446 KiB | -0.0% |
| cold-mount-100/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-100/plain | 625.9 µs | 907.5 µs | +15.5% |
| cold-mount-1000/compose | 7.31 ms | 9.65 ms | +11.2% |
| cold-mount-1000/memory/mounted | 24051 KiB | 24051 KiB | -0.0% |
| cold-mount-1000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-1000/plain | 5.27 ms | 6.98 ms | -12.6% |
| cold-mount-10000/compose | 92.57 ms | 113.22 ms | -16.4% |
| cold-mount-10000/memory/mounted | 245512 KiB | 245512 KiB | +0.0% |
| cold-mount-10000/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| cold-mount-10000/plain | 69.40 ms | 80.88 ms | +31.2% |
| data-grid.extreme/compose/burst | 833.07 ms | 858.58 ms | +12.3% |
| data-grid.extreme/compose/cold | 495.20 ms | 511.82 ms | +10.3% |
| data-grid.extreme/compose/counts | 1380.21 ms | 1380.21 ms | +9.4% |
| data-grid.extreme/compose/settle | 2.2 µs | 14.0 µs | -8.3% |
| data-grid.extreme/compose/steady | 16.92 ms | 19.69 ms | +40.5% |
| data-grid.extreme/compose/teardown | 1.49 ms | 2.38 ms | +14.8% |
| data-grid.extreme/memory/mounted | 30368 KiB | 30368 KiB | -0.0% |
| data-grid.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| data-grid.extreme/plain/burst | 766.87 ms | 795.58 ms | +16.3% |
| data-grid.extreme/plain/cold | 482.76 ms | 493.13 ms | +14.3% |
| data-grid.extreme/plain/settle | 2.5 µs | 2.9 µs | -3.1% |
| data-grid.extreme/plain/steady | 20.86 ms | 25.44 ms | +46.6% |
| data-grid.extreme/plain/teardown | 696.3 µs | 815.7 µs | +76.3% |
| data-grid.large/compose/burst | 90.47 ms | 93.40 ms | -15.7% |
| data-grid.large/compose/cold | 50.87 ms | 53.31 ms | -16.0% |
| data-grid.large/compose/counts | 155.97 ms | 155.97 ms | -16.7% |
| data-grid.large/compose/settle | 1.2 µs | 1.7 µs | -29.4% |
| data-grid.large/compose/steady | 7.68 ms | 13.74 ms | -18.4% |
| data-grid.large/compose/teardown | 467.0 µs | 624.9 µs | -5.5% |
| data-grid.large/memory/mounted | 7045 KiB | 7045 KiB | -0.1% |
| data-grid.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| data-grid.large/plain/burst | 77.12 ms | 79.18 ms | -15.8% |
| data-grid.large/plain/cold | 47.80 ms | 50.50 ms | -14.5% |
| data-grid.large/plain/settle | 1.5 µs | 15.7 µs | -13.1% |
| data-grid.large/plain/steady | 7.06 ms | 7.76 ms | -8.6% |
| data-grid.large/plain/teardown | 141.8 µs | 190.7 µs | -16.7% |
| data-grid.medium/compose/burst | 42.53 ms | 46.23 ms | +14.7% |
| data-grid.medium/compose/cold | 22.69 ms | 24.20 ms | +11.0% |
| data-grid.medium/compose/counts | 86.39 ms | 86.39 ms | +27.1% |
| data-grid.medium/compose/settle | 1.2 µs | 1.8 µs | +74.0% |
| data-grid.medium/compose/steady | 9.43 ms | 11.76 ms | +38.0% |
| data-grid.medium/compose/teardown | 227.9 µs | 314.3 µs | +20.2% |
| data-grid.medium/memory/mounted | 3669 KiB | 3669 KiB | -0.2% |
| data-grid.medium/memory/teardown | 1 KiB | 1 KiB | — |
| data-grid.medium/plain/burst | 35.45 ms | 36.97 ms | +14.4% |
| data-grid.medium/plain/cold | 20.92 ms | 24.43 ms | +11.1% |
| data-grid.medium/plain/settle | 1.3 µs | 1.6 µs | +128.0% |
| data-grid.medium/plain/steady | 5.00 ms | 6.07 ms | +30.4% |
| data-grid.medium/plain/teardown | 80.0 µs | 124.0 µs | +39.7% |
| dense-dashboard.extreme/compose/burst | 11.37 ms | 15.40 ms | -28.3% |
| dense-dashboard.extreme/compose/cold | 395.0 µs | 1.03 ms | -36.0% |
| dense-dashboard.extreme/compose/counts | 17.98 ms | 17.98 ms | -9.6% |
| dense-dashboard.extreme/compose/settle | 0.7 µs | 1.0 µs | -9.2% |
| dense-dashboard.extreme/compose/steady | 809.0 µs | 839.1 µs | -21.6% |
| dense-dashboard.extreme/compose/teardown | 427.7 µs | 484.5 µs | -19.9% |
| dense-dashboard.extreme/memory/mounted | 1306 KiB | 1306 KiB | -0.1% |
| dense-dashboard.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.extreme/plain/burst | 4.51 ms | 8.61 ms | -23.0% |
| dense-dashboard.extreme/plain/cold | 166.1 µs | 330.1 µs | -18.5% |
| dense-dashboard.extreme/plain/settle | 0.6 µs | 0.8 µs | -24.1% |
| dense-dashboard.extreme/plain/steady | 111.6 µs | 127.6 µs | -18.5% |
| dense-dashboard.extreme/plain/teardown | 206.4 µs | 242.9 µs | -2.6% |
| dense-dashboard.large/compose/burst | 4.40 ms | 7.39 ms | -26.3% |
| dense-dashboard.large/compose/cold | 244.0 µs | 428.9 µs | -8.7% |
| dense-dashboard.large/compose/counts | 7.45 ms | 7.45 ms | -33.2% |
| dense-dashboard.large/compose/settle | 0.9 µs | 1.2 µs | +51.5% |
| dense-dashboard.large/compose/steady | 605.9 µs | 655.7 µs | -27.2% |
| dense-dashboard.large/compose/teardown | 181.6 µs | 258.9 µs | -15.4% |
| dense-dashboard.large/memory/mounted | 691 KiB | 691 KiB | -0.1% |
| dense-dashboard.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| dense-dashboard.large/plain/burst | 1.58 ms | 3.62 ms | -26.8% |
| dense-dashboard.large/plain/cold | 87.4 µs | 363.3 µs | -34.9% |
| dense-dashboard.large/plain/settle | 1.0 µs | 1.3 µs | +96.3% |
| dense-dashboard.large/plain/steady | 93.1 µs | 111.4 µs | -19.1% |
| dense-dashboard.large/plain/teardown | 83.7 µs | 123.5 µs | -11.5% |
| dense-dashboard.medium/compose/burst | 3.17 ms | 4.81 ms | +28.5% |
| dense-dashboard.medium/compose/cold | 227.7 µs | 607.6 µs | +10.7% |
| dense-dashboard.medium/compose/counts | 5.45 ms | 5.45 ms | +24.8% |
| dense-dashboard.medium/compose/settle | 0.6 µs | 0.8 µs | +8.6% |
| dense-dashboard.medium/compose/steady | 1.00 ms | 1.03 ms | +19.7% |
| dense-dashboard.medium/compose/teardown | 118.0 µs | 189.3 µs | +14.7% |
| dense-dashboard.medium/memory/mounted | 338 KiB | 338 KiB | +2.7% |
| dense-dashboard.medium/memory/teardown | 0 KiB | 0 KiB | — |
| dense-dashboard.medium/plain/burst | 1.15 ms | 2.07 ms | -19.3% |
| dense-dashboard.medium/plain/cold | 142.3 µs | 236.9 µs | +29.4% |
| dense-dashboard.medium/plain/settle | 0.6 µs | 0.7 µs | -5.1% |
| dense-dashboard.medium/plain/steady | 133.2 µs | 145.1 µs | +19.8% |
| dense-dashboard.medium/plain/teardown | 43.1 µs | 68.4 µs | +7.4% |
| entities-identity-churn-10.extreme/compose/burst | 38.89 ms | 40.71 ms | -28.2% |
| entities-identity-churn-10.extreme/compose/cold | 31.90 ms | 39.37 ms | -13.6% |
| entities-identity-churn-10.extreme/compose/counts | 148.88 ms | 148.88 ms | -35.8% |
| entities-identity-churn-10.extreme/compose/settle | 1.6 µs | 2.1 µs | -24.0% |
| entities-identity-churn-10.extreme/compose/steady | 39.40 ms | 51.40 ms | -39.9% |
| entities-identity-churn-10.extreme/compose/teardown | 1.04 ms | 1.17 ms | -43.5% |
| entities-identity-churn-10.extreme/memory/mounted | 4494 KiB | 4494 KiB | +0.0% |
| entities-identity-churn-10.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entities-identity-churn-10.extreme/plain/burst | 14.19 ms | 24.35 ms | -26.2% |
| entities-identity-churn-10.extreme/plain/cold | 10.09 ms | 15.77 ms | +7.9% |
| entities-identity-churn-10.extreme/plain/settle | 1.1 µs | 1.8 µs | -47.6% |
| entities-identity-churn-10.extreme/plain/steady | 24.91 ms | 26.93 ms | -29.5% |
| entities-identity-churn-10.extreme/plain/teardown | 310.7 µs | 396.1 µs | -46.0% |
| entities-identity-churn-10.large/compose/burst | 11.20 ms | 15.15 ms | +26.9% |
| entities-identity-churn-10.large/compose/cold | 6.60 ms | 8.88 ms | -7.8% |
| entities-identity-churn-10.large/compose/counts | 41.54 ms | 41.54 ms | +28.3% |
| entities-identity-churn-10.large/compose/settle | 1.2 µs | 1.3 µs | +42.3% |
| entities-identity-churn-10.large/compose/steady | 12.01 ms | 14.97 ms | +35.5% |
| entities-identity-churn-10.large/compose/teardown | 298.8 µs | 460.3 µs | +19.7% |
| entities-identity-churn-10.large/memory/mounted | 1817 KiB | 1817 KiB | +0.0% |
| entities-identity-churn-10.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-10.large/plain/burst | 3.04 ms | 5.05 ms | +23.3% |
| entities-identity-churn-10.large/plain/cold | 2.52 ms | 3.38 ms | +37.7% |
| entities-identity-churn-10.large/plain/settle | 1.2 µs | 1.4 µs | +113.3% |
| entities-identity-churn-10.large/plain/steady | 7.15 ms | 8.08 ms | +14.6% |
| entities-identity-churn-10.large/plain/teardown | 82.3 µs | 189.9 µs | +20.2% |
| entities-identity-churn-10.medium/compose/burst | 8.95 ms | 12.50 ms | +34.6% |
| entities-identity-churn-10.medium/compose/cold | 7.16 ms | 10.44 ms | +63.2% |
| entities-identity-churn-10.medium/compose/counts | 39.40 ms | 39.40 ms | +43.1% |
| entities-identity-churn-10.medium/compose/settle | 1.1 µs | 2.0 µs | +2.0% |
| entities-identity-churn-10.medium/compose/steady | 8.71 ms | 9.73 ms | +33.8% |
| entities-identity-churn-10.medium/compose/teardown | 261.4 µs | 334.1 µs | +40.0% |
| entities-identity-churn-10.medium/memory/mounted | 975 KiB | 975 KiB | -0.8% |
| entities-identity-churn-10.medium/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| entities-identity-churn-10.medium/plain/burst | 2.44 ms | 5.79 ms | +32.2% |
| entities-identity-churn-10.medium/plain/cold | 1.43 ms | 2.98 ms | +32.0% |
| entities-identity-churn-10.medium/plain/settle | 0.9 µs | 1.5 µs | +28.5% |
| entities-identity-churn-10.medium/plain/steady | 5.58 ms | 6.08 ms | +39.4% |
| entities-identity-churn-10.medium/plain/teardown | 71.1 µs | 163.9 µs | +62.4% |
| entities-identity-churn-50.extreme/compose/burst | 32.35 ms | 46.88 ms | +0.6% |
| entities-identity-churn-50.extreme/compose/cold | 18.03 ms | 37.38 ms | -4.8% |
| entities-identity-churn-50.extreme/compose/counts | 220.47 ms | 220.47 ms | -6.4% |
| entities-identity-churn-50.extreme/compose/settle | 1.9 µs | 2.9 µs | +11.4% |
| entities-identity-churn-50.extreme/compose/steady | 123.52 ms | 135.20 ms | +11.7% |
| entities-identity-churn-50.extreme/compose/teardown | 950.1 µs | 1.07 ms | +13.1% |
| entities-identity-churn-50.extreme/memory/mounted | 4489 KiB | 4489 KiB | -0.4% |
| entities-identity-churn-50.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn-50.extreme/plain/burst | 12.25 ms | 16.86 ms | +16.2% |
| entities-identity-churn-50.extreme/plain/cold | 4.75 ms | 9.25 ms | -11.6% |
| entities-identity-churn-50.extreme/plain/settle | 1.5 µs | 1.9 µs | -4.4% |
| entities-identity-churn-50.extreme/plain/steady | 56.97 ms | 65.94 ms | +38.9% |
| entities-identity-churn-50.extreme/plain/teardown | 365.9 µs | 464.4 µs | +57.3% |
| entities-identity-churn-50.large/compose/burst | 13.11 ms | 16.78 ms | -33.7% |
| entities-identity-churn-50.large/compose/cold | 11.56 ms | 18.67 ms | +0.2% |
| entities-identity-churn-50.large/compose/counts | 95.59 ms | 95.59 ms | -31.0% |
| entities-identity-churn-50.large/compose/settle | 2.0 µs | 2.7 µs | +11.0% |
| entities-identity-churn-50.large/compose/steady | 42.62 ms | 55.30 ms | -32.9% |
| entities-identity-churn-50.large/compose/teardown | 385.9 µs | 1.50 ms | -35.5% |
| entities-identity-churn-50.large/memory/mounted | 1923 KiB | 1923 KiB | -0.4% |
| entities-identity-churn-50.large/memory/teardown | 9 KiB | 9 KiB | +800.0% |
| entities-identity-churn-50.large/plain/burst | 4.35 ms | 6.44 ms | -24.1% |
| entities-identity-churn-50.large/plain/cold | 3.70 ms | 8.95 ms | +26.5% |
| entities-identity-churn-50.large/plain/settle | 1.4 µs | 2.4 µs | -18.9% |
| entities-identity-churn-50.large/plain/steady | 18.66 ms | 24.93 ms | -18.6% |
| entities-identity-churn-50.large/plain/teardown | 104.3 µs | 148.3 µs | -24.6% |
| entities-identity-churn-50.medium/compose/burst | 5.97 ms | 7.85 ms | -17.9% |
| entities-identity-churn-50.medium/compose/cold | 3.39 ms | 6.21 ms | -24.7% |
| entities-identity-churn-50.medium/compose/counts | 43.46 ms | 43.46 ms | -8.8% |
| entities-identity-churn-50.medium/compose/settle | 1.1 µs | 1.4 µs | -14.7% |
| entities-identity-churn-50.medium/compose/steady | 17.08 ms | 24.63 ms | -10.9% |
| entities-identity-churn-50.medium/compose/teardown | 185.0 µs | 217.8 µs | -18.7% |
| entities-identity-churn-50.medium/memory/mounted | 1076 KiB | 1076 KiB | +0.7% |
| entities-identity-churn-50.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-identity-churn-50.medium/plain/burst | 1.80 ms | 2.64 ms | -27.4% |
| entities-identity-churn-50.medium/plain/cold | 1.07 ms | 2.09 ms | -41.4% |
| entities-identity-churn-50.medium/plain/settle | 1.2 µs | 1.4 µs | +25.4% |
| entities-identity-churn-50.medium/plain/steady | 6.41 ms | 9.61 ms | -17.5% |
| entities-identity-churn-50.medium/plain/teardown | 59.4 µs | 85.9 µs | +0.7% |
| entities-identity-churn.extreme/compose/burst | 39.87 ms | 45.19 ms | -15.7% |
| entities-identity-churn.extreme/compose/cold | 17.73 ms | 29.53 ms | -42.5% |
| entities-identity-churn.extreme/compose/counts | 163.02 ms | 163.02 ms | -25.1% |
| entities-identity-churn.extreme/compose/settle | 1.5 µs | 14.8 µs | -31.8% |
| entities-identity-churn.extreme/compose/steady | 67.27 ms | 80.43 ms | -6.6% |
| entities-identity-churn.extreme/compose/teardown | 1.01 ms | 2.00 ms | -17.1% |
| entities-identity-churn.extreme/memory/mounted | 4839 KiB | 4839 KiB | +0.3% |
| entities-identity-churn.extreme/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.extreme/plain/burst | 14.18 ms | 23.05 ms | -21.5% |
| entities-identity-churn.extreme/plain/cold | 4.88 ms | 9.36 ms | -36.1% |
| entities-identity-churn.extreme/plain/settle | 1.4 µs | 1.9 µs | -38.3% |
| entities-identity-churn.extreme/plain/steady | 41.34 ms | 50.43 ms | +10.5% |
| entities-identity-churn.extreme/plain/teardown | 399.1 µs | 558.7 µs | +7.0% |
| entities-identity-churn.large/compose/burst | 15.06 ms | 23.51 ms | +3.9% |
| entities-identity-churn.large/compose/cold | 12.25 ms | 21.59 ms | +15.0% |
| entities-identity-churn.large/compose/counts | 102.19 ms | 102.19 ms | +23.4% |
| entities-identity-churn.large/compose/settle | 1.8 µs | 3.0 µs | -10.9% |
| entities-identity-churn.large/compose/steady | 31.17 ms | 40.85 ms | +17.9% |
| entities-identity-churn.large/compose/teardown | 438.2 µs | 481.3 µs | +5.9% |
| entities-identity-churn.large/memory/mounted | 1800 KiB | 1800 KiB | -1.3% |
| entities-identity-churn.large/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.large/plain/burst | 4.59 ms | 9.15 ms | +2.8% |
| entities-identity-churn.large/plain/cold | 2.76 ms | 5.90 ms | -10.8% |
| entities-identity-churn.large/plain/settle | 1.3 µs | 1.5 µs | +6.6% |
| entities-identity-churn.large/plain/steady | 16.10 ms | 24.35 ms | +31.0% |
| entities-identity-churn.large/plain/teardown | 125.2 µs | 143.9 µs | +21.3% |
| entities-identity-churn.medium/compose/burst | 6.10 ms | 8.44 ms | +37.6% |
| entities-identity-churn.medium/compose/cold | 3.53 ms | 4.34 ms | +11.2% |
| entities-identity-churn.medium/compose/counts | 29.23 ms | 29.23 ms | +45.0% |
| entities-identity-churn.medium/compose/settle | 1.0 µs | 1.1 µs | +32.1% |
| entities-identity-churn.medium/compose/steady | 8.99 ms | 12.26 ms | +21.9% |
| entities-identity-churn.medium/compose/teardown | 162.1 µs | 234.0 µs | +24.4% |
| entities-identity-churn.medium/memory/mounted | 1026 KiB | 1026 KiB | +0.0% |
| entities-identity-churn.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-identity-churn.medium/plain/burst | 1.67 ms | 3.07 ms | -25.3% |
| entities-identity-churn.medium/plain/cold | 1.12 ms | 2.09 ms | +32.7% |
| entities-identity-churn.medium/plain/settle | 1.1 µs | 1.2 µs | +73.6% |
| entities-identity-churn.medium/plain/steady | 4.70 ms | 6.51 ms | +11.6% |
| entities-identity-churn.medium/plain/teardown | 45.7 µs | 63.4 µs | +14.7% |
| entities-integrated.extreme/compose/burst | 20.27 ms | 24.63 ms | +30.1% |
| entities-integrated.extreme/compose/cold | 96.59 ms | 128.93 ms | +4.9% |
| entities-integrated.extreme/compose/counts | 304.36 ms | 304.36 ms | -3.1% |
| entities-integrated.extreme/compose/settle | 2.3 µs | 2.6 µs | +19.0% |
| entities-integrated.extreme/compose/steady | 86.15 ms | 95.85 ms | +1.2% |
| entities-integrated.extreme/compose/teardown | 57.36 ms | 64.25 ms | +0.2% |
| entities-integrated.extreme/memory/mounted | 45331 KiB | 45331 KiB | -0.1% |
| entities-integrated.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-integrated.extreme/plain/burst | 6.48 ms | 7.85 ms | +26.0% |
| entities-integrated.extreme/plain/cold | 26.84 ms | 43.36 ms | +14.2% |
| entities-integrated.extreme/plain/settle | 1.7 µs | 2.1 µs | -0.9% |
| entities-integrated.extreme/plain/steady | 25.61 ms | 31.20 ms | +15.1% |
| entities-integrated.extreme/plain/teardown | 24.14 ms | 25.75 ms | +2.5% |
| entities-integrated.large/compose/burst | 7.78 ms | 11.10 ms | +4.6% |
| entities-integrated.large/compose/cold | 29.56 ms | 38.87 ms | -10.5% |
| entities-integrated.large/compose/counts | 117.80 ms | 117.80 ms | -13.1% |
| entities-integrated.large/compose/settle | 1.2 µs | 1.6 µs | -19.8% |
| entities-integrated.large/compose/steady | 34.01 ms | 44.78 ms | -8.4% |
| entities-integrated.large/compose/teardown | 11.17 ms | 12.55 ms | -15.3% |
| entities-integrated.large/memory/mounted | 18722 KiB | 18722 KiB | +0.0% |
| entities-integrated.large/memory/teardown | 8 KiB | 8 KiB | +0.0% |
| entities-integrated.large/plain/burst | 2.01 ms | 3.54 ms | -20.6% |
| entities-integrated.large/plain/cold | 5.68 ms | 11.27 ms | -51.9% |
| entities-integrated.large/plain/settle | 1.2 µs | 2.0 µs | +5.5% |
| entities-integrated.large/plain/steady | 9.39 ms | 13.77 ms | -11.0% |
| entities-integrated.large/plain/teardown | 4.14 ms | 4.50 ms | -17.9% |
| entities-integrated.medium/compose/burst | 7.30 ms | 7.49 ms | +24.5% |
| entities-integrated.medium/compose/cold | 17.95 ms | 32.42 ms | +4.4% |
| entities-integrated.medium/compose/counts | 97.52 ms | 97.52 ms | +23.2% |
| entities-integrated.medium/compose/settle | 1.3 µs | 1.7 µs | -18.9% |
| entities-integrated.medium/compose/steady | 38.63 ms | 40.41 ms | +30.4% |
| entities-integrated.medium/compose/teardown | 7.52 ms | 8.04 ms | +5.1% |
| entities-integrated.medium/memory/mounted | 10119 KiB | 10119 KiB | -0.1% |
| entities-integrated.medium/memory/teardown | 1 KiB | 1 KiB | -94.1% |
| entities-integrated.medium/plain/burst | 2.24 ms | 2.96 ms | +23.3% |
| entities-integrated.medium/plain/cold | 4.81 ms | 16.47 ms | -15.0% |
| entities-integrated.medium/plain/settle | 0.9 µs | 1.3 µs | +18.6% |
| entities-integrated.medium/plain/steady | 11.23 ms | 15.75 ms | +45.8% |
| entities-integrated.medium/plain/teardown | 2.20 ms | 2.75 ms | +12.1% |
| entities-relevance-saturated.extreme/compose/burst | 56.17 ms | 59.02 ms | +11.5% |
| entities-relevance-saturated.extreme/compose/cold | 18.00 ms | 37.25 ms | -12.2% |
| entities-relevance-saturated.extreme/compose/counts | 166.37 ms | 166.37 ms | +10.3% |
| entities-relevance-saturated.extreme/compose/settle | 1.7 µs | 2.0 µs | -0.5% |
| entities-relevance-saturated.extreme/compose/steady | 42.40 ms | 56.06 ms | +56.5% |
| entities-relevance-saturated.extreme/compose/teardown | 10.74 ms | 11.78 ms | +10.9% |
| entities-relevance-saturated.extreme/memory/mounted | 13637 KiB | 13637 KiB | +1.2% |
| entities-relevance-saturated.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| entities-relevance-saturated.extreme/plain/burst | 13.59 ms | 18.13 ms | +24.9% |
| entities-relevance-saturated.extreme/plain/cold | 5.89 ms | 14.82 ms | -20.2% |
| entities-relevance-saturated.extreme/plain/settle | 1.5 µs | 1.9 µs | -9.9% |
| entities-relevance-saturated.extreme/plain/steady | 81.35 ms | 99.28 ms | +39.5% |
| entities-relevance-saturated.extreme/plain/teardown | 1.77 ms | 2.24 ms | -42.5% |
| entities-relevance-saturated.large/compose/burst | 20.72 ms | 26.65 ms | +16.6% |
| entities-relevance-saturated.large/compose/cold | 7.55 ms | 14.49 ms | +19.5% |
| entities-relevance-saturated.large/compose/counts | 72.94 ms | 72.94 ms | +58.0% |
| entities-relevance-saturated.large/compose/settle | 1.4 µs | 1.6 µs | +22.4% |
| entities-relevance-saturated.large/compose/steady | 11.94 ms | 17.73 ms | +35.1% |
| entities-relevance-saturated.large/compose/teardown | 2.44 ms | 3.44 ms | +18.2% |
| entities-relevance-saturated.large/memory/mounted | 5418 KiB | 5418 KiB | -0.0% |
| entities-relevance-saturated.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entities-relevance-saturated.large/plain/burst | 4.25 ms | 7.70 ms | +7.8% |
| entities-relevance-saturated.large/plain/cold | 3.13 ms | 5.14 ms | +38.9% |
| entities-relevance-saturated.large/plain/settle | 1.2 µs | 17.9 µs | +48.5% |
| entities-relevance-saturated.large/plain/steady | 24.08 ms | 28.11 ms | +5.8% |
| entities-relevance-saturated.large/plain/teardown | 670.1 µs | 814.6 µs | +4.7% |
| entities-relevance-saturated.medium/compose/burst | 11.13 ms | 16.47 ms | -20.9% |
| entities-relevance-saturated.medium/compose/cold | 4.27 ms | 10.69 ms | -32.9% |
| entities-relevance-saturated.medium/compose/counts | 27.74 ms | 27.74 ms | -35.7% |
| entities-relevance-saturated.medium/compose/settle | 1.1 µs | 1.7 µs | -47.6% |
| entities-relevance-saturated.medium/compose/steady | 6.29 ms | 12.62 ms | -24.6% |
| entities-relevance-saturated.medium/compose/teardown | 1.02 ms | 1.17 ms | -24.8% |
| entities-relevance-saturated.medium/memory/mounted | 2707 KiB | 2707 KiB | -0.3% |
| entities-relevance-saturated.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-saturated.medium/plain/burst | 2.32 ms | 3.49 ms | -35.7% |
| entities-relevance-saturated.medium/plain/cold | 1.66 ms | 3.26 ms | -9.1% |
| entities-relevance-saturated.medium/plain/settle | 0.7 µs | 0.9 µs | -57.0% |
| entities-relevance-saturated.medium/plain/steady | 12.58 ms | 16.67 ms | -30.3% |
| entities-relevance-saturated.medium/plain/teardown | 324.4 µs | 408.3 µs | -47.3% |
| entities-relevance-sweep.extreme/compose/burst | 110.68 ms | 132.99 ms | -35.9% |
| entities-relevance-sweep.extreme/compose/cold | 31.46 ms | 48.26 ms | +6.7% |
| entities-relevance-sweep.extreme/compose/counts | 329.66 ms | 329.66 ms | -24.4% |
| entities-relevance-sweep.extreme/compose/settle | 2.1 µs | 2.8 µs | -20.3% |
| entities-relevance-sweep.extreme/compose/steady | 94.57 ms | 123.46 ms | -38.4% |
| entities-relevance-sweep.extreme/compose/teardown | 11.76 ms | 14.17 ms | -23.2% |
| entities-relevance-sweep.extreme/memory/mounted | 13786 KiB | 13786 KiB | +0.0% |
| entities-relevance-sweep.extreme/memory/teardown | 9 KiB | 9 KiB | +12.5% |
| entities-relevance-sweep.extreme/plain/burst | 32.07 ms | 48.19 ms | -1.9% |
| entities-relevance-sweep.extreme/plain/cold | 7.80 ms | 18.20 ms | -19.0% |
| entities-relevance-sweep.extreme/plain/settle | 2.0 µs | 2.5 µs | -23.2% |
| entities-relevance-sweep.extreme/plain/steady | 23.73 ms | 35.44 ms | -26.0% |
| entities-relevance-sweep.extreme/plain/teardown | 3.60 ms | 4.55 ms | -3.3% |
| entities-relevance-sweep.large/compose/burst | 37.78 ms | 43.82 ms | +39.9% |
| entities-relevance-sweep.large/compose/cold | 7.63 ms | 16.17 ms | +20.2% |
| entities-relevance-sweep.large/compose/counts | 95.00 ms | 95.00 ms | +24.2% |
| entities-relevance-sweep.large/compose/settle | 1.5 µs | 2.1 µs | +7.3% |
| entities-relevance-sweep.large/compose/steady | 33.18 ms | 47.23 ms | +34.8% |
| entities-relevance-sweep.large/compose/teardown | 2.85 ms | 3.28 ms | +13.3% |
| entities-relevance-sweep.large/memory/mounted | 5532 KiB | 5532 KiB | -1.0% |
| entities-relevance-sweep.large/memory/teardown | 1 KiB | 1 KiB | — |
| entities-relevance-sweep.large/plain/burst | 9.03 ms | 12.89 ms | -2.2% |
| entities-relevance-sweep.large/plain/cold | 2.64 ms | 4.80 ms | +2.5% |
| entities-relevance-sweep.large/plain/settle | 1.3 µs | 1.9 µs | +3.7% |
| entities-relevance-sweep.large/plain/steady | 9.22 ms | 12.04 ms | +10.7% |
| entities-relevance-sweep.large/plain/teardown | 587.6 µs | 860.9 µs | -44.1% |
| entities-relevance-sweep.medium/compose/burst | 21.24 ms | 26.45 ms | +9.6% |
| entities-relevance-sweep.medium/compose/cold | 4.80 ms | 8.74 ms | +0.3% |
| entities-relevance-sweep.medium/compose/counts | 68.51 ms | 68.51 ms | +14.1% |
| entities-relevance-sweep.medium/compose/settle | 1.6 µs | 2.0 µs | -11.8% |
| entities-relevance-sweep.medium/compose/steady | 19.32 ms | 24.42 ms | +16.8% |
| entities-relevance-sweep.medium/compose/teardown | 1.11 ms | 1.38 ms | -17.7% |
| entities-relevance-sweep.medium/memory/mounted | 2765 KiB | 2765 KiB | -0.5% |
| entities-relevance-sweep.medium/memory/teardown | 0 KiB | 0 KiB | — |
| entities-relevance-sweep.medium/plain/burst | 4.76 ms | 8.12 ms | +7.1% |
| entities-relevance-sweep.medium/plain/cold | 1.87 ms | 2.78 ms | +16.9% |
| entities-relevance-sweep.medium/plain/settle | 1.3 µs | 1.5 µs | -11.8% |
| entities-relevance-sweep.medium/plain/steady | 4.13 ms | 6.53 ms | -1.4% |
| entities-relevance-sweep.medium/plain/teardown | 346.4 µs | 638.5 µs | -47.4% |
| entity-labels-sparse.extreme/compose/burst | 21.86 ms | 24.35 ms | -12.6% |
| entity-labels-sparse.extreme/compose/cold | 15.46 ms | 21.31 ms | -28.6% |
| entity-labels-sparse.extreme/compose/counts | 75.13 ms | 75.13 ms | -18.2% |
| entity-labels-sparse.extreme/compose/settle | 1.5 µs | 2.8 µs | -20.3% |
| entity-labels-sparse.extreme/compose/steady | 2.11 ms | 2.51 ms | -19.9% |
| entity-labels-sparse.extreme/compose/teardown | 9.80 ms | 10.43 ms | -14.8% |
| entity-labels-sparse.extreme/memory/mounted | 12717 KiB | 12717 KiB | +0.1% |
| entity-labels-sparse.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.extreme/plain/burst | 7.06 ms | 9.30 ms | -23.6% |
| entity-labels-sparse.extreme/plain/cold | 3.80 ms | 9.38 ms | -38.9% |
| entity-labels-sparse.extreme/plain/settle | 1.2 µs | 1.4 µs | +4.5% |
| entity-labels-sparse.extreme/plain/steady | 701.3 µs | 838.7 µs | +3.3% |
| entity-labels-sparse.extreme/plain/teardown | 4.97 ms | 5.13 ms | -4.4% |
| entity-labels-sparse.large/compose/burst | 9.33 ms | 12.34 ms | -18.2% |
| entity-labels-sparse.large/compose/cold | 7.25 ms | 10.20 ms | -18.9% |
| entity-labels-sparse.large/compose/counts | 29.77 ms | 29.77 ms | -17.4% |
| entity-labels-sparse.large/compose/settle | 1.1 µs | 1.3 µs | +25.8% |
| entity-labels-sparse.large/compose/steady | 1.08 ms | 1.29 ms | -20.3% |
| entity-labels-sparse.large/compose/teardown | 3.25 ms | 3.93 ms | -11.9% |
| entity-labels-sparse.large/memory/mounted | 6594 KiB | 6594 KiB | +0.1% |
| entity-labels-sparse.large/memory/teardown | 8 KiB | 8 KiB | — |
| entity-labels-sparse.large/plain/burst | 3.01 ms | 4.89 ms | -7.4% |
| entity-labels-sparse.large/plain/cold | 2.80 ms | 5.45 ms | -9.4% |
| entity-labels-sparse.large/plain/settle | 1.1 µs | 1.3 µs | +45.3% |
| entity-labels-sparse.large/plain/steady | 355.2 µs | 414.7 µs | -2.0% |
| entity-labels-sparse.large/plain/teardown | 1.64 ms | 1.92 ms | +8.4% |
| entity-labels-sparse.medium/compose/burst | 4.19 ms | 5.53 ms | -15.6% |
| entity-labels-sparse.medium/compose/cold | 3.21 ms | 4.72 ms | -31.7% |
| entity-labels-sparse.medium/compose/counts | 14.07 ms | 14.07 ms | -11.2% |
| entity-labels-sparse.medium/compose/settle | 0.7 µs | 0.9 µs | -9.4% |
| entity-labels-sparse.medium/compose/steady | 579.7 µs | 648.4 µs | -24.4% |
| entity-labels-sparse.medium/compose/teardown | 1.11 ms | 1.35 ms | -14.1% |
| entity-labels-sparse.medium/memory/mounted | 2921 KiB | 2921 KiB | -0.3% |
| entity-labels-sparse.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels-sparse.medium/plain/burst | 1.39 ms | 2.73 ms | +3.5% |
| entity-labels-sparse.medium/plain/cold | 1.04 ms | 2.45 ms | -43.3% |
| entity-labels-sparse.medium/plain/settle | 0.5 µs | 0.8 µs | -15.2% |
| entity-labels-sparse.medium/plain/steady | 157.7 µs | 165.1 µs | -23.5% |
| entity-labels-sparse.medium/plain/teardown | 442.6 µs | 570.8 µs | -11.7% |
| entity-labels.extreme/compose/burst | 29.60 ms | 37.78 ms | -1.8% |
| entity-labels.extreme/compose/cold | 25.08 ms | 29.83 ms | -5.4% |
| entity-labels.extreme/compose/counts | 107.94 ms | 107.94 ms | -5.3% |
| entity-labels.extreme/compose/settle | 1.8 µs | 2.2 µs | -9.1% |
| entity-labels.extreme/compose/steady | 17.40 ms | 21.18 ms | -12.8% |
| entity-labels.extreme/compose/teardown | 13.72 ms | 15.64 ms | +9.2% |
| entity-labels.extreme/memory/mounted | 13429 KiB | 13429 KiB | +0.1% |
| entity-labels.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.extreme/plain/burst | 10.08 ms | 12.20 ms | +15.0% |
| entity-labels.extreme/plain/cold | 8.11 ms | 11.19 ms | +19.4% |
| entity-labels.extreme/plain/settle | 1.3 µs | 1.7 µs | -1.2% |
| entity-labels.extreme/plain/steady | 968.6 µs | 1.13 ms | +34.2% |
| entity-labels.extreme/plain/teardown | 6.52 ms | 7.66 ms | +21.5% |
| entity-labels.large/compose/burst | 10.95 ms | 13.48 ms | -15.7% |
| entity-labels.large/compose/cold | 8.23 ms | 10.90 ms | -28.7% |
| entity-labels.large/compose/counts | 42.68 ms | 42.68 ms | -23.7% |
| entity-labels.large/compose/settle | 1.2 µs | 1.4 µs | +0.5% |
| entity-labels.large/compose/steady | 6.32 ms | 6.85 ms | -25.8% |
| entity-labels.large/compose/teardown | 3.67 ms | 4.17 ms | -16.7% |
| entity-labels.large/memory/mounted | 6969 KiB | 6969 KiB | -0.0% |
| entity-labels.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.large/plain/burst | 3.59 ms | 4.43 ms | +8.4% |
| entity-labels.large/plain/cold | 2.10 ms | 4.21 ms | -46.0% |
| entity-labels.large/plain/settle | 1.2 µs | 1.3 µs | +35.6% |
| entity-labels.large/plain/steady | 341.3 µs | 385.8 µs | -5.4% |
| entity-labels.large/plain/teardown | 1.65 ms | 1.91 ms | +4.5% |
| entity-labels.medium/compose/burst | 4.76 ms | 6.41 ms | -14.5% |
| entity-labels.medium/compose/cold | 4.21 ms | 6.36 ms | -8.2% |
| entity-labels.medium/compose/counts | 21.53 ms | 21.53 ms | -7.0% |
| entity-labels.medium/compose/settle | 1.1 µs | 1.4 µs | -8.5% |
| entity-labels.medium/compose/steady | 3.73 ms | 5.07 ms | -3.5% |
| entity-labels.medium/compose/teardown | 1.42 ms | 1.69 ms | -2.0% |
| entity-labels.medium/memory/mounted | 3089 KiB | 3089 KiB | -0.3% |
| entity-labels.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| entity-labels.medium/plain/burst | 1.28 ms | 2.36 ms | +6.2% |
| entity-labels.medium/plain/cold | 1.69 ms | 3.85 ms | -28.0% |
| entity-labels.medium/plain/settle | 1.0 µs | 1.3 µs | +69.7% |
| entity-labels.medium/plain/steady | 195.9 µs | 269.9 µs | +13.9% |
| entity-labels.medium/plain/teardown | 491.4 µs | 763.2 µs | +11.4% |
| events/compose | 8.21 ms | 8.61 ms | +8.0% |
| events/memory/mounted | 1 KiB | 1 KiB | — |
| events/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| events/plain | 7.41 ms | 10.28 ms | +10.3% |
| inspector.extreme/compose/burst | 5.65 ms | 6.01 ms | +33.3% |
| inspector.extreme/compose/cold | 12.64 ms | 21.54 ms | +3.6% |
| inspector.extreme/compose/counts | 23.93 ms | 23.93 ms | +5.6% |
| inspector.extreme/compose/settle | 1.2 µs | 1.4 µs | +55.7% |
| inspector.extreme/compose/steady | 156.6 µs | 174.7 µs | +16.1% |
| inspector.extreme/compose/teardown | 1.98 ms | 2.15 ms | +30.1% |
| inspector.extreme/memory/mounted | 18671 KiB | 18671 KiB | +0.1% |
| inspector.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| inspector.extreme/plain/burst | 1.02 ms | 1.21 ms | +2.3% |
| inspector.extreme/plain/cold | 5.23 ms | 6.60 ms | +17.3% |
| inspector.extreme/plain/settle | 0.8 µs | 1.0 µs | +36.4% |
| inspector.extreme/plain/steady | 59.3 µs | 73.5 µs | +25.7% |
| inspector.extreme/plain/teardown | 4.53 ms | 4.71 ms | +20.0% |
| inspector.large/compose/burst | 3.01 ms | 3.18 ms | -25.0% |
| inspector.large/compose/cold | 6.61 ms | 12.45 ms | -28.0% |
| inspector.large/compose/counts | 14.39 ms | 14.39 ms | -17.5% |
| inspector.large/compose/settle | 0.8 µs | 0.9 µs | -26.9% |
| inspector.large/compose/steady | 182.3 µs | 212.7 µs | -29.0% |
| inspector.large/compose/teardown | 959.0 µs | 1.17 ms | -31.4% |
| inspector.large/memory/mounted | 6669 KiB | 6669 KiB | +0.0% |
| inspector.large/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.large/plain/burst | 555.2 µs | 583.4 µs | -31.8% |
| inspector.large/plain/cold | 2.96 ms | 3.82 ms | -6.0% |
| inspector.large/plain/settle | 0.6 µs | 0.7 µs | -1.7% |
| inspector.large/plain/steady | 50.7 µs | 71.6 µs | -26.0% |
| inspector.large/plain/teardown | 1.41 ms | 1.78 ms | -12.5% |
| inspector.medium/compose/burst | 1.03 ms | 1.16 ms | -23.9% |
| inspector.medium/compose/cold | 1.65 ms | 2.86 ms | -33.7% |
| inspector.medium/compose/counts | 4.49 ms | 4.49 ms | -3.3% |
| inspector.medium/compose/settle | 0.5 µs | 0.9 µs | -23.6% |
| inspector.medium/compose/steady | 158.3 µs | 168.6 µs | -15.0% |
| inspector.medium/compose/teardown | 341.1 µs | 478.4 µs | -15.2% |
| inspector.medium/memory/mounted | 1924 KiB | 1924 KiB | +0.1% |
| inspector.medium/memory/teardown | 0 KiB | 0 KiB | — |
| inspector.medium/plain/burst | 189.6 µs | 206.2 µs | -21.8% |
| inspector.medium/plain/cold | 838.9 µs | 1.79 ms | -30.2% |
| inspector.medium/plain/settle | 0.3 µs | 9.1 µs | -31.4% |
| inspector.medium/plain/steady | 46.4 µs | 63.7 µs | -23.3% |
| inspector.medium/plain/teardown | 297.7 µs | 493.4 µs | -10.9% |
| keyed-append/compose | 714.6 µs | 1.11 ms | -9.9% |
| keyed-append/memory/mounted | 2305 KiB | 2305 KiB | -0.3% |
| keyed-append/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-append/plain | 1.14 ms | 1.44 ms | +1.3% |
| keyed-insert/compose | 2.58 ms | 3.90 ms | +28.7% |
| keyed-insert/memory/mounted | 2313 KiB | 2313 KiB | +0.0% |
| keyed-insert/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-insert/plain | 1.72 ms | 1.87 ms | +33.4% |
| keyed-prepend/compose | 2.33 ms | 2.98 ms | +4.7% |
| keyed-prepend/memory/mounted | 2305 KiB | 2305 KiB | +0.0% |
| keyed-prepend/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-prepend/plain | 1.31 ms | 1.73 ms | +14.1% |
| keyed-remove/compose | 1.83 ms | 2.32 ms | -30.4% |
| keyed-remove/memory/mounted | 2309 KiB | 2309 KiB | +0.0% |
| keyed-remove/memory/teardown | 8 KiB | 8 KiB | — |
| keyed-remove/plain | 1.22 ms | 1.54 ms | -29.0% |
| keyed-replace/compose | 32.44 ms | 36.13 ms | -29.2% |
| keyed-replace/memory/mounted | 2356 KiB | 2356 KiB | -0.3% |
| keyed-replace/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| keyed-replace/plain | 19.27 ms | 29.19 ms | -21.1% |
| keyed-reverse/compose | 2.90 ms | 3.09 ms | +27.2% |
| keyed-reverse/memory/mounted | 2325 KiB | 2325 KiB | +0.3% |
| keyed-reverse/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-reverse/plain | 1.40 ms | 1.49 ms | +26.4% |
| keyed-rotate/compose | 1.53 ms | 1.68 ms | -30.8% |
| keyed-rotate/memory/mounted | 2317 KiB | 2317 KiB | -0.3% |
| keyed-rotate/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-rotate/plain | 956.8 µs | 1.05 ms | -8.4% |
| keyed-shuffle/compose | 2.19 ms | 2.32 ms | -24.2% |
| keyed-shuffle/memory/mounted | 2325 KiB | 2325 KiB | +0.3% |
| keyed-shuffle/memory/teardown | 0 KiB | 0 KiB | — |
| keyed-shuffle/plain | 1.13 ms | 1.29 ms | -22.8% |
| mount-cycles/compose | 14.83 ms | 19.19 ms | -15.2% |
| mount-cycles/memory/mounted | 9 KiB | 9 KiB | +350.0% |
| mount-cycles/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| mount-cycles/plain | 10.53 ms | 16.49 ms | -29.8% |
| mount-dispose/compose | 6.97 ms | 10.53 ms | -31.7% |
| mount-dispose/memory/mounted | 0 KiB | 0 KiB | — |
| mount-dispose/memory/teardown | 0 KiB | 0 KiB | — |
| mount-dispose/plain | 5.16 ms | 11.05 ms | -33.9% |
| ordered-window-scroll/compose | 208.9 µs | 218.7 µs | -17.0% |
| ordered-window-scroll/memory/mounted | 1189 KiB | 1189 KiB | +0.7% |
| ordered-window-scroll/memory/teardown | 0 KiB | 0 KiB | — |
| projection-keyed-append-500/compose | 6.75 ms | 8.29 ms | -39.5% |
| projection-keyed-append-500/memory/mounted | 3418 KiB | 3418 KiB | +0.0% |
| projection-keyed-append-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-keyed-append-500/plain | 1.99 ms | 2.63 ms | -9.0% |
| projection-observe-100/compose | 1.04 ms | 1.63 ms | -20.8% |
| projection-observe-100/memory/mounted | 66 KiB | 66 KiB | +0.0% |
| projection-observe-100/memory/teardown | 0 KiB | 0 KiB | — |
| projection-selection-500/compose | 1.15 ms | 1.25 ms | -2.8% |
| projection-selection-500/memory/mounted | 4342 KiB | 4342 KiB | -0.0% |
| projection-selection-500/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| projection-selection-500/plain | 153.2 µs | 169.2 µs | +4.6% |
| scene-2d.extreme/compose/burst | 27.11 ms | 34.40 ms | +15.5% |
| scene-2d.extreme/compose/cold | 11.27 ms | 16.30 ms | +30.3% |
| scene-2d.extreme/compose/counts | 189.76 ms | 189.76 ms | +9.5% |
| scene-2d.extreme/compose/settle | 2.4 µs | 2.6 µs | +64.6% |
| scene-2d.extreme/compose/steady | 72.62 ms | 81.64 ms | +3.1% |
| scene-2d.extreme/compose/teardown | 1.06 ms | 1.60 ms | +4.1% |
| scene-2d.extreme/memory/mounted | 10265 KiB | 10265 KiB | +0.2% |
| scene-2d.extreme/memory/teardown | 9 KiB | 9 KiB | — |
| scene-2d.extreme/plain/burst | 8.24 ms | 13.92 ms | +14.5% |
| scene-2d.extreme/plain/cold | 1.36 ms | 4.70 ms | -5.0% |
| scene-2d.extreme/plain/settle | 1.8 µs | 10.9 µs | -15.9% |
| scene-2d.extreme/plain/steady | 44.14 ms | 51.73 ms | +8.8% |
| scene-2d.extreme/plain/teardown | 548.4 µs | 770.8 µs | -8.0% |
| scene-2d.large/compose/burst | 24.94 ms | 29.84 ms | -10.6% |
| scene-2d.large/compose/cold | 4.52 ms | 11.81 ms | -17.8% |
| scene-2d.large/compose/counts | 165.01 ms | 165.01 ms | -18.8% |
| scene-2d.large/compose/settle | 1.3 µs | 2.4 µs | -26.8% |
| scene-2d.large/compose/steady | 69.02 ms | 72.62 ms | -26.9% |
| scene-2d.large/compose/teardown | 1.02 ms | 1.65 ms | -18.0% |
| scene-2d.large/memory/mounted | 4287 KiB | 4287 KiB | +0.2% |
| scene-2d.large/memory/teardown | 0 KiB | 0 KiB | — |
| scene-2d.large/plain/burst | 8.64 ms | 11.50 ms | -14.0% |
| scene-2d.large/plain/cold | 1.89 ms | 3.16 ms | +5.1% |
| scene-2d.large/plain/settle | 1.3 µs | 2.3 µs | -39.0% |
| scene-2d.large/plain/steady | 40.84 ms | 48.33 ms | -21.8% |
| scene-2d.large/plain/teardown | 499.4 µs | 880.8 µs | -33.9% |
| scene-2d.medium/compose/burst | 19.20 ms | 24.47 ms | +9.1% |
| scene-2d.medium/compose/cold | 3.45 ms | 5.51 ms | +2.9% |
| scene-2d.medium/compose/counts | 123.93 ms | 123.93 ms | +2.3% |
| scene-2d.medium/compose/settle | 1.9 µs | 7.7 µs | +60.2% |
| scene-2d.medium/compose/steady | 54.09 ms | 55.52 ms | +4.8% |
| scene-2d.medium/compose/teardown | 816.7 µs | 1.41 ms | -0.1% |
| scene-2d.medium/memory/mounted | 2358 KiB | 2358 KiB | -0.3% |
| scene-2d.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| scene-2d.medium/plain/burst | 7.33 ms | 10.67 ms | +36.8% |
| scene-2d.medium/plain/cold | 1.25 ms | 2.56 ms | -43.2% |
| scene-2d.medium/plain/settle | 1.5 µs | 2.2 µs | -0.1% |
| scene-2d.medium/plain/steady | 34.80 ms | 40.12 ms | +9.7% |
| scene-2d.medium/plain/teardown | 433.4 µs | 562.2 µs | -9.5% |
| scene-3d/compose | 6.35 ms | 6.91 ms | -14.4% |
| scene-3d/memory/mounted | 1350 KiB | 1350 KiB | -0.5% |
| scene-3d/memory/teardown | 1 KiB | 1 KiB | -87.5% |
| scene-3d/plain | 3.09 ms | 4.07 ms | -7.8% |
| session-cycle.extreme/compose/burst | 106.68 ms | 193.72 ms | -11.6% |
| session-cycle.extreme/compose/cold | 4.7 µs | 13.8 µs | +5.2% |
| session-cycle.extreme/compose/counts | 325.18 ms | 325.18 ms | -31.0% |
| session-cycle.extreme/compose/settle | 2.2 µs | 2.6 µs | -9.5% |
| session-cycle.extreme/compose/steady | 198.84 ms | 240.14 ms | +14.4% |
| session-cycle.extreme/compose/teardown | 2.3 µs | 2.6 µs | -3.8% |
| session-cycle.extreme/memory/mounted | 2 KiB | 2 KiB | -80.0% |
| session-cycle.extreme/memory/teardown | 1 KiB | 1 KiB | -88.9% |
| session-cycle.extreme/plain/burst | 144.00 ms | 177.57 ms | +50.0% |
| session-cycle.extreme/plain/cold | 4.8 µs | 8.0 µs | -0.0% |
| session-cycle.extreme/plain/settle | 2.6 µs | 3.1 µs | +2.1% |
| session-cycle.extreme/plain/steady | 188.92 ms | 244.71 ms | -6.2% |
| session-cycle.extreme/plain/teardown | 2.5 µs | 5.8 µs | -14.5% |
| session-cycle.large/compose/burst | 44.57 ms | 64.42 ms | -6.6% |
| session-cycle.large/compose/cold | 4.2 µs | 15.8 µs | -4.0% |
| session-cycle.large/compose/counts | 117.56 ms | 117.56 ms | -11.6% |
| session-cycle.large/compose/settle | 1.9 µs | 2.3 µs | -10.0% |
| session-cycle.large/compose/steady | 59.38 ms | 91.29 ms | -1.9% |
| session-cycle.large/compose/teardown | 2.1 µs | 2.8 µs | -10.5% |
| session-cycle.large/memory/mounted | 1 KiB | 1 KiB | -50.0% |
| session-cycle.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| session-cycle.large/plain/burst | 36.90 ms | 56.95 ms | -25.8% |
| session-cycle.large/plain/cold | 4.7 µs | 6.8 µs | +5.9% |
| session-cycle.large/plain/settle | 2.0 µs | 2.6 µs | -6.4% |
| session-cycle.large/plain/steady | 62.39 ms | 83.79 ms | +15.3% |
| session-cycle.large/plain/teardown | 2.0 µs | 2.9 µs | -9.9% |
| session-cycle.medium/compose/burst | 12.97 ms | 17.52 ms | -0.9% |
| session-cycle.medium/compose/cold | 3.3 µs | 7.7 µs | -16.7% |
| session-cycle.medium/compose/counts | 34.22 ms | 34.22 ms | -17.7% |
| session-cycle.medium/compose/settle | 1.4 µs | 2.2 µs | -28.7% |
| session-cycle.medium/compose/steady | 14.22 ms | 28.93 ms | -44.7% |
| session-cycle.medium/compose/teardown | 1.4 µs | 2.0 µs | -34.5% |
| session-cycle.medium/memory/mounted | 0 KiB | 0 KiB | — |
| session-cycle.medium/memory/teardown | 1 KiB | 1 KiB | — |
| session-cycle.medium/plain/burst | 10.14 ms | 15.21 ms | -1.4% |
| session-cycle.medium/plain/cold | 3.0 µs | 3.7 µs | -30.0% |
| session-cycle.medium/plain/settle | 1.2 µs | 1.5 µs | -42.8% |
| session-cycle.medium/plain/steady | 16.37 ms | 21.09 ms | -24.3% |
| session-cycle.medium/plain/teardown | 1.1 µs | 3.0 µs | -44.8% |
| spatial-scene.extreme/compose/burst | 85.18 ms | 105.39 ms | -17.0% |
| spatial-scene.extreme/compose/cold | 6.73 ms | 10.83 ms | -29.1% |
| spatial-scene.extreme/compose/counts | 180.81 ms | 180.81 ms | -9.8% |
| spatial-scene.extreme/compose/settle | 1.3 µs | 1.9 µs | -9.4% |
| spatial-scene.extreme/compose/steady | 36.39 ms | 40.58 ms | -17.4% |
| spatial-scene.extreme/compose/teardown | 2.76 ms | 3.91 ms | -4.2% |
| spatial-scene.extreme/memory/mounted | 7355 KiB | 7355 KiB | +31.5% |
| spatial-scene.extreme/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.extreme/plain/burst | 43.42 ms | 51.92 ms | -15.1% |
| spatial-scene.extreme/plain/cold | 2.71 ms | 6.88 ms | -7.9% |
| spatial-scene.extreme/plain/settle | 1.9 µs | 2.2 µs | -2.5% |
| spatial-scene.extreme/plain/steady | 54.97 ms | 59.66 ms | -14.6% |
| spatial-scene.extreme/plain/teardown | 1.37 ms | 2.43 ms | +18.9% |
| spatial-scene.large/compose/burst | 26.99 ms | 30.84 ms | -31.2% |
| spatial-scene.large/compose/cold | 2.60 ms | 5.13 ms | -25.2% |
| spatial-scene.large/compose/counts | 57.17 ms | 57.17 ms | -29.0% |
| spatial-scene.large/compose/settle | 1.1 µs | 1.5 µs | -32.8% |
| spatial-scene.large/compose/steady | 13.96 ms | 15.37 ms | -32.8% |
| spatial-scene.large/compose/teardown | 680.1 µs | 999.7 µs | -26.7% |
| spatial-scene.large/memory/mounted | 1856 KiB | 1856 KiB | -0.1% |
| spatial-scene.large/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| spatial-scene.large/plain/burst | 10.45 ms | 14.86 ms | -29.1% |
| spatial-scene.large/plain/cold | 1.03 ms | 2.84 ms | -11.9% |
| spatial-scene.large/plain/settle | 0.9 µs | 1.6 µs | -62.5% |
| spatial-scene.large/plain/steady | 18.64 ms | 19.64 ms | -24.5% |
| spatial-scene.large/plain/teardown | 252.4 µs | 358.7 µs | -38.6% |
| spatial-scene.medium/compose/burst | 13.24 ms | 17.32 ms | +24.3% |
| spatial-scene.medium/compose/cold | 1.35 ms | 2.53 ms | +19.3% |
| spatial-scene.medium/compose/counts | 36.15 ms | 36.15 ms | +32.1% |
| spatial-scene.medium/compose/settle | 1.1 µs | 5.4 µs | -23.6% |
| spatial-scene.medium/compose/steady | 10.23 ms | 12.71 ms | +37.4% |
| spatial-scene.medium/compose/teardown | 322.2 µs | 372.0 µs | +10.5% |
| spatial-scene.medium/memory/mounted | 741 KiB | 741 KiB | +1.1% |
| spatial-scene.medium/memory/teardown | 1 KiB | 1 KiB | +0.0% |
| spatial-scene.medium/plain/burst | 4.45 ms | 7.57 ms | +15.5% |
| spatial-scene.medium/plain/cold | 396.6 µs | 815.8 µs | -5.9% |
| spatial-scene.medium/plain/settle | 1.0 µs | 1.2 µs | -34.0% |
| spatial-scene.medium/plain/steady | 9.11 ms | 10.21 ms | +25.6% |
| spatial-scene.medium/plain/teardown | 99.7 µs | 148.5 µs | -5.4% |
| status-panel/compose | 350.4 µs | 395.5 µs | -15.6% |
| status-panel/memory/mounted | 50 KiB | 50 KiB | -2.0% |
| status-panel/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| status-panel/plain | 59.5 µs | 272.1 µs | -31.8% |
| unwind/compose | 4.34 ms | 5.20 ms | +19.8% |
| unwind/memory/mounted | 0 KiB | 0 KiB | — |
| unwind/memory/teardown | 0 KiB | 0 KiB | — |
| unwind/plain | 3.48 ms | 3.93 ms | +36.3% |
| update-batched/compose | 1.64 ms | 1.73 ms | -2.8% |
| update-batched/memory/mounted | 2016 KiB | 2016 KiB | +0.4% |
| update-batched/memory/teardown | 0 KiB | 0 KiB | — |
| update-batched/plain | 750.4 µs | 775.9 µs | +13.6% |
| update-fanout/compose | 1.23 ms | 1.28 ms | -31.9% |
| update-fanout/memory/mounted | 1990 KiB | 1990 KiB | -0.4% |
| update-fanout/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| update-fanout/plain | 663.1 µs | 671.8 µs | -33.9% |
| update-leaf/compose | 30.2 µs | 33.1 µs | +33.4% |
| update-leaf/memory/mounted | 3026 KiB | 3026 KiB | +0.3% |
| update-leaf/memory/teardown | 8 KiB | 8 KiB | — |
| update-leaf/plain | 16.0 µs | 16.8 µs | +68.2% |
| update-repeated/compose | 228.0 µs | 231.4 µs | +2.7% |
| update-repeated/memory/mounted | 24 KiB | 24 KiB | +166.7% |
| update-repeated/memory/teardown | 8 KiB | 8 KiB | — |
| update-repeated/plain | 37.1 µs | 49.5 µs | +5.5% |
| virtual-filtered-list.extreme/compose/burst | 632.00 ms | 648.51 ms | -12.8% |
| virtual-filtered-list.extreme/compose/cold | 381.90 ms | 396.60 ms | -14.5% |
| virtual-filtered-list.extreme/compose/counts | 1035.53 ms | 1035.53 ms | -13.1% |
| virtual-filtered-list.extreme/compose/settle | 2.4 µs | 2.7 µs | +22.6% |
| virtual-filtered-list.extreme/compose/steady | 9.11 ms | 15.26 ms | -28.7% |
| virtual-filtered-list.extreme/compose/teardown | 534.3 µs | 790.9 µs | -17.2% |
| virtual-filtered-list.extreme/memory/mounted | 29076 KiB | 29076 KiB | -0.3% |
| virtual-filtered-list.extreme/memory/teardown | 8 KiB | 8 KiB | — |
| virtual-filtered-list.extreme/plain/burst | 591.92 ms | 597.59 ms | -13.2% |
| virtual-filtered-list.extreme/plain/cold | 368.60 ms | 381.41 ms | -14.4% |
| virtual-filtered-list.extreme/plain/settle | 2.6 µs | 3.3 µs | +33.0% |
| virtual-filtered-list.extreme/plain/steady | 8.67 ms | 10.39 ms | -15.5% |
| virtual-filtered-list.extreme/plain/teardown | 158.1 µs | 336.2 µs | -32.8% |
| virtual-filtered-list.large/compose/burst | 87.48 ms | 89.07 ms | +18.0% |
| virtual-filtered-list.large/compose/cold | 50.05 ms | 54.90 ms | +10.6% |
| virtual-filtered-list.large/compose/counts | 150.49 ms | 150.49 ms | +14.7% |
| virtual-filtered-list.large/compose/settle | 1.7 µs | 2.1 µs | +48.0% |
| virtual-filtered-list.large/compose/steady | 8.04 ms | 12.41 ms | +27.6% |
| virtual-filtered-list.large/compose/teardown | 247.3 µs | 347.1 µs | +16.6% |
| virtual-filtered-list.large/memory/mounted | 6523 KiB | 6523 KiB | -0.1% |
| virtual-filtered-list.large/memory/teardown | 0 KiB | 0 KiB | — |
| virtual-filtered-list.large/plain/burst | 74.07 ms | 76.17 ms | +6.1% |
| virtual-filtered-list.large/plain/cold | 46.78 ms | 48.23 ms | +3.8% |
| virtual-filtered-list.large/plain/settle | 1.2 µs | 1.4 µs | -22.2% |
| virtual-filtered-list.large/plain/steady | 5.37 ms | 6.33 ms | +10.3% |
| virtual-filtered-list.large/plain/teardown | 70.9 µs | 136.7 µs | +18.8% |
| virtual-filtered-list.medium/compose/burst | 22.15 ms | 26.01 ms | -21.5% |
| virtual-filtered-list.medium/compose/cold | 10.00 ms | 12.42 ms | -23.8% |
| virtual-filtered-list.medium/compose/counts | 44.49 ms | 44.49 ms | -28.4% |
| virtual-filtered-list.medium/compose/settle | 1.1 µs | 1.6 µs | -44.1% |
| virtual-filtered-list.medium/compose/steady | 8.04 ms | 11.20 ms | -37.4% |
| virtual-filtered-list.medium/compose/teardown | 190.4 µs | 371.2 µs | -33.6% |
| virtual-filtered-list.medium/memory/mounted | 1649 KiB | 1649 KiB | -0.5% |
| virtual-filtered-list.medium/memory/teardown | 0 KiB | 0 KiB | -100.0% |
| virtual-filtered-list.medium/plain/burst | 15.79 ms | 17.32 ms | -22.4% |
| virtual-filtered-list.medium/plain/cold | 9.13 ms | 11.29 ms | -20.0% |
| virtual-filtered-list.medium/plain/settle | 1.1 µs | 1.6 µs | -52.0% |
| virtual-filtered-list.medium/plain/steady | 4.29 ms | 6.82 ms | -21.5% |
| virtual-filtered-list.medium/plain/teardown | 53.4 µs | 104.6 µs | -20.6% |

## Trends over the last 2 main commits

```mermaid
xychart-beta
    title "animate-many/compose (median µs)"
    x-axis 1 --> 2
    line [5309.1, 3930.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [3258.4, 4532.7]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [6300.8, 6879.1]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [39322.4, 39055.0]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.5, 0.9]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [12225.0, 13538.2]
```

```mermaid
xychart-beta
    title "animated-navigation.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1139.8, 1618.4]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [2531.8, 1775.5]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [3507.7, 3820.0]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [42614.6, 29082.1]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.6, 0.7]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [15652.8, 10726.8]
```

```mermaid
xychart-beta
    title "animated-navigation.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [907.6, 734.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [855.0, 1082.2]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [2012.2, 1484.5]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [17411.7, 20674.8]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.0, 0.6]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [5968.8, 7851.1]
```

```mermaid
xychart-beta
    title "animated-navigation.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [486.5, 349.8]
```

```mermaid
xychart-beta
    title "branch-swap/compose (median µs)"
    x-axis 1 --> 2
    line [2500.0, 2445.7]
```

```mermaid
xychart-beta
    title "cold-mount-100/compose (median µs)"
    x-axis 1 --> 2
    line [625.7, 593.2]
```

```mermaid
xychart-beta
    title "cold-mount-1000/compose (median µs)"
    x-axis 1 --> 2
    line [6577.0, 7311.7]
```

```mermaid
xychart-beta
    title "cold-mount-10000/compose (median µs)"
    x-axis 1 --> 2
    line [110736.8, 92567.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [741803.2, 833069.7]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [448922.9, 495198.1]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [1261835.8, 1380213.8]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.4, 2.2]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [12042.9, 16924.0]
```

```mermaid
xychart-beta
    title "data-grid.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1297.7, 1490.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [107366.7, 90474.6]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [60597.7, 50873.8]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [187195.8, 155968.0]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.7, 1.2]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [9406.9, 7679.9]
```

```mermaid
xychart-beta
    title "data-grid.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [494.4, 467.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [37079.7, 42528.1]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [20437.5, 22692.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [67948.5, 86389.4]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.7, 1.2]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [6830.0, 9426.0]
```

```mermaid
xychart-beta
    title "data-grid.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [189.7, 227.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [15859.4, 11369.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [617.0, 395.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [19888.8, 17984.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.8, 0.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [1031.3, 809.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [534.2, 427.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [5969.8, 4400.4]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [267.1, 244.0]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [11158.1, 7452.1]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.6, 0.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [832.7, 605.9]
```

```mermaid
xychart-beta
    title "dense-dashboard.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [214.7, 181.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [2465.9, 3169.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [205.7, 227.7]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [4367.6, 5450.8]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.6, 0.6]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [836.2, 1000.5]
```

```mermaid
xychart-beta
    title "dense-dashboard.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [102.9, 118.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [54152.9, 38892.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [36900.6, 31896.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [231825.1, 148883.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.1, 1.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [65539.5, 39402.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1840.1, 1039.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [8829.0, 11203.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [7156.8, 6599.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [32372.8, 41535.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.8, 1.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [8861.5, 12010.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [249.7, 298.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [6648.1, 8948.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [4388.3, 7160.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [27526.7, 39401.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.1, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [6512.3, 8710.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-10.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [186.7, 261.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [32152.0, 32352.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [18926.3, 18025.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [235510.7, 220474.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.7, 1.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [110593.1, 123523.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [840.0, 950.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [19771.0, 13105.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [11531.2, 11559.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [138481.5, 95590.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.8, 2.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [63489.7, 42617.3]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [598.3, 385.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [7274.4, 5968.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [4498.9, 3389.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [47630.5, 43461.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.2, 1.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [19165.7, 17078.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn-50.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [227.6, 185.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [47282.1, 39873.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [30851.5, 17725.6]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [217514.2, 163017.7]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.2, 1.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [72057.9, 67266.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1221.8, 1013.4]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [14497.1, 15063.9]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [10648.3, 12250.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [82788.8, 102189.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.0, 1.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [26448.7, 31174.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [413.7, 438.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [4432.0, 6096.5]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [3171.3, 3527.2]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [20153.5, 29228.1]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.8, 1.0]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [7376.7, 8990.8]
```

```mermaid
xychart-beta
    title "entities-identity-churn.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [130.3, 162.1]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [15580.6, 20270.6]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [92065.5, 96593.1]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [314246.7, 304359.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.0, 2.3]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [85114.5, 86145.4]
```

```mermaid
xychart-beta
    title "entities-integrated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [57234.6, 57364.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [7439.6, 7781.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [33029.2, 29556.5]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [135531.8, 117804.6]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.5, 1.2]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [37117.6, 34009.4]
```

```mermaid
xychart-beta
    title "entities-integrated.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [13188.6, 11168.8]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [5859.2, 7296.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [17188.8, 17946.9]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [79142.3, 97523.6]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.6, 1.3]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [29631.9, 38628.0]
```

```mermaid
xychart-beta
    title "entities-integrated.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [7159.0, 7520.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [50373.1, 56168.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [20514.4, 18001.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [150804.7, 166373.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.7, 1.7]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [27089.9, 42399.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [9680.6, 10738.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [17769.5, 20721.5]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [6322.1, 7554.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [46158.2, 72940.6]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.1, 1.4]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [8837.0, 11942.8]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [2067.3, 2443.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [14073.0, 11126.3]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [6365.9, 4274.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [43165.9, 27743.2]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.1, 1.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [8343.0, 6289.1]
```

```mermaid
xychart-beta
    title "entities-relevance-saturated.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1354.1, 1018.9]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [172645.3, 110678.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [29472.4, 31457.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [436124.2, 329656.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.6, 2.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [153499.9, 94572.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [15300.6, 11756.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [27012.3, 37780.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [6346.2, 7629.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [76461.3, 95000.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.4, 1.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [24619.0, 33180.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [2513.6, 2848.3]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [19371.1, 21235.8]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [4788.9, 4801.1]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [60064.8, 68514.5]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.8, 1.6]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [16543.8, 19316.0]
```

```mermaid
xychart-beta
    title "entities-relevance-sweep.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1354.8, 1114.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [24998.5, 21857.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [21655.9, 15455.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [91880.3, 75132.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.8, 1.5]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [2635.3, 2111.4]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [11502.9, 9802.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [11400.3, 9328.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [8946.3, 7253.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [36052.9, 29772.9]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.9, 1.1]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [1350.8, 1077.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [3694.4, 3254.3]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [4961.9, 4190.0]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [4691.8, 3205.8]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [15850.9, 14071.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.7, 0.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [766.9, 579.7]
```

```mermaid
xychart-beta
    title "entity-labels-sparse.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1294.3, 1111.9]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [30156.0, 29602.0]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [26498.2, 25075.2]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [113983.9, 107944.6]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.0, 1.8]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [19961.2, 17398.3]
```

```mermaid
xychart-beta
    title "entity-labels.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [12564.4, 13720.0]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [12993.8, 10954.3]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [11531.8, 8227.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [55953.0, 42679.6]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.2, 1.2]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [8515.9, 6320.8]
```

```mermaid
xychart-beta
    title "entity-labels.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [4406.1, 3670.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [5559.5, 4755.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [4587.1, 4209.3]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [23151.0, 21534.7]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.3, 1.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [3863.7, 3730.1]
```

```mermaid
xychart-beta
    title "entity-labels.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1452.2, 1423.7]
```

```mermaid
xychart-beta
    title "events/compose (median µs)"
    x-axis 1 --> 2
    line [7603.8, 8214.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [4239.5, 5652.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [12201.6, 12637.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [22665.0, 23928.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.8, 1.2]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [134.9, 156.6]
```

```mermaid
xychart-beta
    title "inspector.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1523.0, 1981.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [4013.2, 3010.9]
```

```mermaid
xychart-beta
    title "inspector.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [9183.5, 6611.0]
```

```mermaid
xychart-beta
    title "inspector.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [17436.2, 14392.6]
```

```mermaid
xychart-beta
    title "inspector.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.1, 0.8]
```

```mermaid
xychart-beta
    title "inspector.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [256.6, 182.3]
```

```mermaid
xychart-beta
    title "inspector.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1398.8, 959.0]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [1351.8, 1028.8]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [2494.4, 1653.1]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [4643.4, 4488.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [0.6, 0.5]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [186.2, 158.3]
```

```mermaid
xychart-beta
    title "inspector.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [402.3, 341.1]
```

```mermaid
xychart-beta
    title "keyed-append/compose (median µs)"
    x-axis 1 --> 2
    line [793.1, 714.6]
```

```mermaid
xychart-beta
    title "keyed-insert/compose (median µs)"
    x-axis 1 --> 2
    line [2001.0, 2575.8]
```

```mermaid
xychart-beta
    title "keyed-prepend/compose (median µs)"
    x-axis 1 --> 2
    line [2226.6, 2332.0]
```

```mermaid
xychart-beta
    title "keyed-remove/compose (median µs)"
    x-axis 1 --> 2
    line [2624.0, 1826.4]
```

```mermaid
xychart-beta
    title "keyed-replace/compose (median µs)"
    x-axis 1 --> 2
    line [45807.2, 32439.3]
```

```mermaid
xychart-beta
    title "keyed-reverse/compose (median µs)"
    x-axis 1 --> 2
    line [2283.3, 2903.9]
```

```mermaid
xychart-beta
    title "keyed-rotate/compose (median µs)"
    x-axis 1 --> 2
    line [2207.1, 1527.5]
```

```mermaid
xychart-beta
    title "keyed-shuffle/compose (median µs)"
    x-axis 1 --> 2
    line [2890.9, 2192.6]
```

```mermaid
xychart-beta
    title "mount-cycles/compose (median µs)"
    x-axis 1 --> 2
    line [17493.8, 14826.1]
```

```mermaid
xychart-beta
    title "mount-dispose/compose (median µs)"
    x-axis 1 --> 2
    line [10202.5, 6970.8]
```

```mermaid
xychart-beta
    title "ordered-window-scroll/compose (median µs)"
    x-axis 1 --> 2
    line [251.6, 208.9]
```

```mermaid
xychart-beta
    title "projection-keyed-append-500/compose (median µs)"
    x-axis 1 --> 2
    line [11157.0, 6752.9]
```

```mermaid
xychart-beta
    title "projection-observe-100/compose (median µs)"
    x-axis 1 --> 2
    line [1309.1, 1036.5]
```

```mermaid
xychart-beta
    title "projection-selection-500/compose (median µs)"
    x-axis 1 --> 2
    line [1184.8, 1151.2]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [23462.1, 27107.7]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [8646.0, 11268.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [173314.8, 189758.3]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.4, 2.4]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [70400.8, 72616.1]
```

```mermaid
xychart-beta
    title "scene-2d.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1019.3, 1061.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [27885.9, 24935.9]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [5491.5, 4515.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [203204.0, 165009.0]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.8, 1.3]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [94418.2, 69019.5]
```

```mermaid
xychart-beta
    title "scene-2d.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [1245.3, 1021.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [17594.9, 19195.3]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [3358.0, 3454.0]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [121139.4, 123927.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.2, 1.9]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [51610.0, 54093.7]
```

```mermaid
xychart-beta
    title "scene-2d.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [817.1, 816.7]
```

```mermaid
xychart-beta
    title "scene-3d/compose (median µs)"
    x-axis 1 --> 2
    line [7420.4, 6352.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [120648.0, 106676.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [4.5, 4.7]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [471065.8, 325182.0]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.4, 2.2]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [173883.9, 198837.5]
```

```mermaid
xychart-beta
    title "session-cycle.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [2.4, 2.3]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [47742.0, 44568.5]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [4.4, 4.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [133047.6, 117560.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.1, 1.9]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [60508.7, 59375.2]
```

```mermaid
xychart-beta
    title "session-cycle.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [2.3, 2.1]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [13079.7, 12967.9]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [3.9, 3.3]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [41601.7, 34221.7]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.9, 1.4]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [25697.9, 14219.8]
```

```mermaid
xychart-beta
    title "session-cycle.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [2.1, 1.4]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [102628.5, 85180.6]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [9488.7, 6726.8]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [200550.8, 180814.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.5, 1.3]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [44072.2, 36388.5]
```

```mermaid
xychart-beta
    title "spatial-scene.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [2878.1, 2756.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [39252.1, 26988.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [3473.1, 2596.8]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [80467.3, 57165.5]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.6, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [20767.6, 13962.4]
```

```mermaid
xychart-beta
    title "spatial-scene.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [928.2, 680.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [10647.5, 13235.2]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [1130.3, 1348.3]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [27366.3, 36150.4]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.5, 1.1]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [7448.8, 10234.8]
```

```mermaid
xychart-beta
    title "spatial-scene.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [291.6, 322.2]
```

```mermaid
xychart-beta
    title "status-panel/compose (median µs)"
    x-axis 1 --> 2
    line [415.1, 350.4]
```

```mermaid
xychart-beta
    title "unwind/compose (median µs)"
    x-axis 1 --> 2
    line [3620.9, 4338.4]
```

```mermaid
xychart-beta
    title "update-batched/compose (median µs)"
    x-axis 1 --> 2
    line [1686.4, 1638.8]
```

```mermaid
xychart-beta
    title "update-fanout/compose (median µs)"
    x-axis 1 --> 2
    line [1803.6, 1229.0]
```

```mermaid
xychart-beta
    title "update-leaf/compose (median µs)"
    x-axis 1 --> 2
    line [22.6, 30.2]
```

```mermaid
xychart-beta
    title "update-repeated/compose (median µs)"
    x-axis 1 --> 2
    line [221.9, 228.0]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/burst (median µs)"
    x-axis 1 --> 2
    line [724842.7, 632002.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/cold (median µs)"
    x-axis 1 --> 2
    line [446844.8, 381898.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/counts (median µs)"
    x-axis 1 --> 2
    line [1192075.0, 1035528.5]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.0, 2.4]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/steady (median µs)"
    x-axis 1 --> 2
    line [12791.7, 9114.9]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.extreme/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [645.1, 534.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/burst (median µs)"
    x-axis 1 --> 2
    line [74141.3, 87476.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/cold (median µs)"
    x-axis 1 --> 2
    line [45256.4, 50046.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/counts (median µs)"
    x-axis 1 --> 2
    line [131246.7, 150494.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/settle (median µs)"
    x-axis 1 --> 2
    line [1.1, 1.7]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/steady (median µs)"
    x-axis 1 --> 2
    line [6298.8, 8037.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.large/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [212.0, 247.3]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/burst (median µs)"
    x-axis 1 --> 2
    line [28196.6, 22145.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/cold (median µs)"
    x-axis 1 --> 2
    line [13119.1, 10001.6]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/counts (median µs)"
    x-axis 1 --> 2
    line [62105.4, 44490.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/settle (median µs)"
    x-axis 1 --> 2
    line [2.0, 1.1]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/steady (median µs)"
    x-axis 1 --> 2
    line [12840.1, 8042.8]
```

```mermaid
xychart-beta
    title "virtual-filtered-list.medium/compose/teardown (median µs)"
    x-axis 1 --> 2
    line [286.6, 190.4]
```
