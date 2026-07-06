# Practical B: SQLite Student Records Answers

**Question:** Explain, in your own words, why `_refresh()` must call `setState()` even though the database already has the new data.

**Answer:** 
While the SQLite database handles long-term storage and persistence on the device, the Flutter UI does not automatically "listen" to changes in the database file. The `_refresh()` function must call `setState()` to actively notify the Flutter framework that the `_students` list in memory has been updated with the latest data from the database. This notification triggers the framework to run the `build()` method again, redraw the screen, and accurately display the new or updated student records to the user.
