# Practical A: Stateful Widgets Checkpoint Answers

## Checkpoint 1
**Question:** Hot-reload the app — which of the two (`initState()` or `build()`) prints again, and why?
**Answer:** Only `build()` prints again because hot-reloading triggers a rebuild of the widget tree to reflect code changes, but it preserves the existing state object, meaning `initState()` (which only runs once when the State object is initially created) is not called again.

## Section 4: Experiment - Prove You Need `setState()`
**Question:** Change `_change()` so the mutation happens OUTSIDE the callback. Tap the buttons. The data changes but the screen does not. Un-comment the empty `setState(() {})` and it works again. Write one sentence in your report explaining why.
**Answer:** `setState()` is required to notify the Flutter framework that the internal state of the widget has changed, which then triggers a call to the `build()` method to redraw the UI with the updated data.
