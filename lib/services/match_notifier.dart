import 'package:flutter/foundation.dart';

// This is a simple state manager that will notify listeners when the matches are updated.
// We use a ValueNotifier, which is a lightweight way to handle this.
final ValueNotifier<bool> matchDataNotifier = ValueNotifier(false);

// We can create a simple function to call when we update the data.
void notifyMatchDataChanged() {
  // We flip the boolean value. Any widget listening will be triggered by this change.
  matchDataNotifier.value = !matchDataNotifier.value;
}
