# Changelog

## Unreleased - Verification required

**Review period: 2026-11-23 through 2026-11-29**

<!-- weekly-changelog-review -->
- No pending user-facing updates have been verified for release.

## 2026-11-22

- Added a checklist library with ready-made Competition, Convention, and Class templates, plus tools to create and edit custom templates.
- Event checklists can be customized for everyone or just the current attendee, track personal completion, and be saved as reusable templates.
- Improved calendar layouts with period-based event views and activity-density indicators.
- Standardized page headings and back navigation across the app.

## 2026-11-19

- Unified common controls and page styling with a shared design system, including improved dark-mode colors.
- Improved scrolling behavior and kept visited navigation tabs alive when switching between them.

## 2026-10-16

- Fixed diary note editing so multiple fields do not compete for keyboard focus when a note opens.

## 2026-10-15

- Added cross-platform downloads for audio, recordings, and videos, with progress feedback and clearer error messages.
- Improved audio and video playback, including synchronized audio controls and playback of selected video segments.

## 2026-10-12

- Video uploads can now be selected as MP4 files through the file picker.

## 2026-10-07

- Events can now have an attendee discussion board for questions, replies, announcements, and file or image attachments. Teachers can post announcements, while admins and independent users can manage and pin posts.
- Event-board access is limited to event participants, and deleting an event also removes its board posts and attachments.
- Video and correction-session deletion now offers a choice to keep or delete the linked item, and removes related correction details so deleted records do not leave broken links.
- Uploaded audio and recordings now open directly in the audio player for playback.

## 2026-10-04

- Refreshed the calendar with event types such as rehearsals, competitions, classes, and performances, matching colors, and event countdowns.
- Updated event creation and editing with controls for dates, duration, location, repeat schedules, and reminders that vary to fit the selected event type.
- Video review and correction sessions are now more connected: uploaded videos can be linked to a routine’s existing correction sessions or selected when creating a new session, and the linked video is saved with the session.
- Added a dedicated video player with full-screen and playback-speed controls, video sharing, and tools to create or review timestamped notes and corrections.
- Deleting a video now also clears its linked correction-session references so the app stays consistent.

## 2026-10-02

- Improved the audio and video review experience with dedicated player and waveform support, making it easier to watch and review routine footage.
- Routine media is easier to navigate and use inside the app with smoother playback controls and better video handling.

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
