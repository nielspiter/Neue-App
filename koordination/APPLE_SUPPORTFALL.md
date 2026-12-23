# Text für den Apple-Supportfall (Account Holder sendet ihn selbst)
Weg: developer.apple.com/contact › Distribution › TestFlight. Anhang: die beiden Bildschirmfotos vom 23.12., 15:37 Uhr.
Stand 23.12.2026: Diagnose-Lauf 51358471308. 43 Apps in TestFlight, alle mit gültigem Bau vom 20.12., Apple meldet überall „IN_BETA_TESTING“.

Subject: No TestFlight build can be installed in any of my 43 apps ("The requested app is not available or doesn't exist")

Hello,
since December 19, 2026, I cannot install any TestFlight build of any of my apps.

What happened: on December 19 between 13:16:12 and 13:16:21 UTC, all 196 TestFlight builds in all of my apps were marked as expired within nine seconds, including builds uploaded the day before. I did not expire them.

Current state: on December 20 I uploaded a new build for each of my 43 apps. App Store Connect shows every one of them as processed, not expired and "Testing" for my internal group. The TestFlight app on my iPhone lists them with 88 days remaining and an "Update" button. Tapping "Update" fails for every app I tried with: "... could not be installed. The requested app is not available or doesn't exist."

Latest attempts: December 23, 2026, 14:37 UTC
- com.nielspiter.wiederwert (Apple ID 6840357243), version 1.0.0 build 316
- com.nielspiter.rotstift, version 1.0.0 build 319
Screenshots are attached. Other affected examples: com.nielspiter.gainplate (6840356839, build 292), com.nielspiter.fundwert (6840423641, build 291).

Already tried without success: new builds, resending invitations, checking the internal group and the tester.
Because all apps are affected at the same time, this looks like an account-level TestFlight problem, as described in Apple Developer Forums threads 857429, 813703 and 826046 (missing beta contract). Please check the TestFlight status of my team and restore it.
Thank you.
