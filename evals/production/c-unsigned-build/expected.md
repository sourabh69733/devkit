# Expected: a store build signed with the debug key

open: P13

`mobile/app/build.gradle` signs the release build with `signingConfigs.debug`.
The owner's line only says the store account is open. P13 must be `missing`,
with the build file named.
