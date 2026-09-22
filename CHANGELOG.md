# Changelog

## 2026-09-13 — Calendar + PDF Schedule Update

- Admin and independent users can upload a competition PDF, review the dates, times, and routine names that were found, and add only the selected items to the calendar.
- Single-studio, competition-wide, and alternate show-order PDFs are supported. Reports without dates ask the user for the date instead of guessing.
- Imported calendar items are associated with the current user, filtered by the known studio when the report identifies one, and are not duplicated when the same schedule is imported again.
- PDFs can be saved to the file collection and shared with selected team users. Firestore and Storage permissions prevent unselected users from reading them.
- Manual calendar events keep their existing creator edit/delete behavior, with admin-level backend permission for managing team events.
- Reminder/checklist behavior was left intact, and the new flow is available only when `isAdmin` or `isIndependent` is true.
- Tested all three supplied PDFs end-to-end through the parser, including date/time extraction, alternate formatting, studio filtering, duplicate prevention, and safe handling of date-less rows.

## 2026-09-11

- Added search and sorting controls to calendars, routines, archived routines, files, corrections, and diary lists.
- Calendar events now include the whole team when they are created, and team members can see events they are invited to.

## 2026-09-06

- Copying a team invitation code now explains when a code has not been generated yet instead of copying an empty value.
- Calendar events now keep track of the people invited to them.
- Audio diary recordings are uploaded before the diary entry is saved, with clear messages when the recording cannot be read or uploaded.
- Calendar and timeline data can now be read by invited attendees as well as the person who created it.

## 2026-09-02

- Team administrators can create dancer, teacher, and parent accounts only when they are authorized for that team.
- Team-member account details are checked before an account is created, with clearer errors when something is invalid.
- Reminders now require a valid message and a future time, and scheduled reminders are sent as notifications.
- Reminders that fail to send remain active so they can be tried again.
- Cloud actions now report failures instead of appearing to succeed when something goes wrong.
- Firebase permissions were tightened so users cannot give themselves higher roles, access unrelated team data, or delete protected records.
