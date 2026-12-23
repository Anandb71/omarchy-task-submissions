The bar update indicator disappears even when updates are still pending. After
a check that could not finish — for example the network is down or the package
manager is locked — the checker reports that Omarchy is up to date, and the
icon goes away until a later successful check.

Fix `/app/bin/omarchy-update-available` and `/app/shell/SystemUpdate.qml`.

The indicator must not clear when the check itself failed. The checker must
distinguish a failed check from a machine that is actually up to date.
Pending updates that are already known, including extra commits on a
development checkout, must still be reported. When there really are no
updates, the indicator should still go away.

Keep the rest of the check working: list available updates when there are
some, treat a development checkout the same way as today, and still say
Omarchy is up to date when nothing is pending.
