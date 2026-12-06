import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/notifications/notification_service.dart';
import '/backend/push_notifications/push_notifications_util.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'set_reminder_model.dart';
export 'set_reminder_model.dart';

/// Bottom sheet: date title, scrollable list of event cards, add button
class SetReminderWidget extends StatefulWidget {
  const SetReminderWidget({
    super.key,
    required this.eventR,
    this.eventsList,
  });

  final TimelineEventsRecord? eventR;
  final List<DocumentReference>? eventsList;

  @override
  State<SetReminderWidget> createState() => _SetReminderWidgetState();
}

class _SetReminderWidgetState extends State<SetReminderWidget> {
  late SetReminderModel _model;
  bool _reminderStateLoaded = false;
  bool _canConfigureReminders = false;
  Object? _reminderLoadError;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => SetReminderModel());

    final event = widget.eventR;
    if (event != null) {
      _loadReminderOptions(event);
    } else {
      _reminderStateLoaded = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  Future<void> _loadReminderOptions(TimelineEventsRecord event) async {
    const optionNames = {
      'month': 'month',
      'week': 'week',
      'day': 'day',
      'hour': 'hour',
      'start': 'time',
    };
    try {
      final offsets = await getEventCountdownOffsets(event);
      if (!mounted) return;
      setState(() {
        _model.notifTimes
          ..clear()
          ..addAll(offsets.map((offset) => optionNames[offset]).whereType<String>());
        _model.checkboxValue1 = _model.notifTimes.contains('month');
        _model.checkboxValue2 = _model.notifTimes.contains('week');
        _model.checkboxValue3 = _model.notifTimes.contains('day');
        _model.checkboxValue4 = _model.notifTimes.contains('hour');
        _model.checkboxValue5 = _model.notifTimes.contains('time');
        _canConfigureReminders = true;
        _reminderStateLoaded = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _reminderLoadError = error;
        _reminderStateLoaded = true;
      });
    }
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500.0,
      height: 400.0,
      constraints: BoxConstraints(
        maxHeight: 600.0,
      ),
      decoration: BoxDecoration(
        color: FlutterFlowTheme.of(context).secondaryBackground,
        boxShadow: [
          BoxShadow(
            blurRadius: 24.0,
            color: Color(0xFF450061),
            offset: Offset(
              0.0,
              8.0,
            ),
            spreadRadius: 0.0,
          )
        ],
        borderRadius: BorderRadius.circular(12.0),
        shape: BoxShape.rectangle,
        border: Border.all(
          color: FlutterFlowTheme.of(context).secondary,
          width: 2.0,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Container(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Get reminded:',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontSize: 18.0,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              if (widget!.eventsList != null &&
                  (widget!.eventsList)!.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Theme(
                      data: ThemeData(
                        checkboxTheme: CheckboxThemeData(
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                        ),
                        unselectedWidgetColor:
                            FlutterFlowTheme.of(context).primary,
                      ),
                      child: Checkbox(
                        value: _model.notifTimes.contains('month'),
                        onChanged: (newValue) async {
                          safeSetState(() => _model.checkboxValue1 = newValue!);
                          if (newValue!) {
                            _model.addToNotifTimes('month');
                            safeSetState(() {});
                          } else {
                            _model.removeFromNotifTimes('month');
                            safeSetState(() {});
                          }
                        },
                        side: (FlutterFlowTheme.of(context).primary != null)
                            ? BorderSide(
                                width: 2,
                                color: FlutterFlowTheme.of(context).primary!,
                              )
                            : null,
                        activeColor: FlutterFlowTheme.of(context).primary,
                        checkColor:
                            FlutterFlowTheme.of(context).secondaryBackground,
                      ),
                    ),
                    Text(
                      'One month before',
                      style: FlutterFlowTheme.of(context).labelSmall.override(
                            fontFamily: 'Garet',
                            color: FlutterFlowTheme.of(context).primaryText,
                            fontSize: 14.0,
                            letterSpacing: 0.0,
                            fontWeight: FontWeight.w500,
                            lineHeight: 1.4,
                          ),
                    ),
                  ],
                ),
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Theme(
                    data: ThemeData(
                      checkboxTheme: CheckboxThemeData(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      ),
                      unselectedWidgetColor:
                          FlutterFlowTheme.of(context).primary,
                    ),
                    child: Checkbox(
                      value: _model.notifTimes.contains('week'),
                      onChanged: (newValue) async {
                        safeSetState(() => _model.checkboxValue2 = newValue!);
                        if (newValue!) {
                          _model.addToNotifTimes('week');
                          safeSetState(() {});
                        } else {
                          _model.removeFromNotifTimes('week');
                          safeSetState(() {});
                        }
                      },
                      side: (FlutterFlowTheme.of(context).primary != null)
                          ? BorderSide(
                              width: 2,
                              color: FlutterFlowTheme.of(context).primary!,
                            )
                          : null,
                      activeColor: FlutterFlowTheme.of(context).primary,
                      checkColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                  ),
                  Text(
                    'One week before',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontSize: 14.0,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Theme(
                    data: ThemeData(
                      checkboxTheme: CheckboxThemeData(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      ),
                      unselectedWidgetColor:
                          FlutterFlowTheme.of(context).primary,
                    ),
                    child: Checkbox(
                      value: _model.notifTimes.contains('day'),
                      onChanged: (newValue) async {
                        safeSetState(() => _model.checkboxValue3 = newValue!);
                        if (newValue!) {
                          _model.addToNotifTimes('day');
                          safeSetState(() {});
                        } else {
                          _model.removeFromNotifTimes('day');
                          safeSetState(() {});
                        }
                      },
                      side: (FlutterFlowTheme.of(context).primary != null)
                          ? BorderSide(
                              width: 2,
                              color: FlutterFlowTheme.of(context).primary!,
                            )
                          : null,
                      activeColor: FlutterFlowTheme.of(context).primary,
                      checkColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                  ),
                  Text(
                    'One day before',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontSize: 14.0,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Theme(
                    data: ThemeData(
                      checkboxTheme: CheckboxThemeData(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      ),
                      unselectedWidgetColor:
                          FlutterFlowTheme.of(context).primary,
                    ),
                    child: Checkbox(
                      value: _model.notifTimes.contains('hour'),
                      onChanged: (newValue) async {
                        safeSetState(() => _model.checkboxValue4 = newValue!);
                        if (newValue!) {
                          _model.addToNotifTimes('hour');
                          safeSetState(() {});
                        } else {
                          _model.removeFromNotifTimes('hour');
                          safeSetState(() {});
                        }
                      },
                      side: (FlutterFlowTheme.of(context).primary != null)
                          ? BorderSide(
                              width: 2,
                              color: FlutterFlowTheme.of(context).primary!,
                            )
                          : null,
                      activeColor: FlutterFlowTheme.of(context).primary,
                      checkColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                  ),
                  Text(
                    'One hour before',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontSize: 14.0,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Theme(
                    data: ThemeData(
                      checkboxTheme: CheckboxThemeData(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                      ),
                      unselectedWidgetColor:
                          FlutterFlowTheme.of(context).primary,
                    ),
                    child: Checkbox(
                      value: _model.notifTimes.contains('time'),
                      onChanged: (newValue) async {
                        safeSetState(() => _model.checkboxValue5 = newValue!);
                        if (newValue!) {
                          _model.addToNotifTimes('time');
                          safeSetState(() {});
                        } else {
                          _model.removeFromNotifTimes('time');
                          safeSetState(() {});
                        }
                      },
                      side: (FlutterFlowTheme.of(context).primary != null)
                          ? BorderSide(
                              width: 2,
                              color: FlutterFlowTheme.of(context).primary!,
                            )
                          : null,
                      activeColor: FlutterFlowTheme.of(context).primary,
                      checkColor:
                          FlutterFlowTheme.of(context).secondaryBackground,
                    ),
                  ),
                  Text(
                    'At time of event',
                    style: FlutterFlowTheme.of(context).labelSmall.override(
                          fontFamily: 'Garet',
                          color: FlutterFlowTheme.of(context).primaryText,
                          fontSize: 14.0,
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w500,
                          lineHeight: 1.4,
                        ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0.0, 12.0, 0.0, 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 8.0,
                        color: Color(0xFF0B005A),
                        offset: Offset(
                          0.0,
                          4.0,
                        ),
                        spreadRadius: 0.0,
                      )
                    ],
                  ),
                  child: Padding(
                    padding:
                        EdgeInsetsDirectional.fromSTEB(0.0, 10.0, 0.0, 0.0),
                    child: FFButtonWidget(
                      onPressed: () async {
                        if (!_reminderStateLoaded || _reminderLoadError != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _reminderLoadError == null
                                    ? 'Reminder options are still loading.'
                                    : 'Could not load current reminders: $_reminderLoadError',
                              ),
                            ),
                          );
                          return;
                        }
                        if (!_canConfigureReminders) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Only the event creator can configure reminders.',
                              ),
                            ),
                          );
                          return;
                        }
                        final event = widget.eventR;
                        if (event == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Could not set reminders because the event is unavailable.',
                              ),
                            ),
                          );
                          return;
                        }
                        const offsets = {
                          'month': 'month',
                          'week': 'week',
                          'day': 'day',
                          'hour': 'hour',
                          'time': 'start',
                        };
                        try {
                          await scheduleEventCountdowns(
                            event,
                            _model.notifTimes
                                .map((option) => offsets[option]!)
                                .toSet(),
                          );
                        } catch (error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Could not set event reminders: $error',
                              ),
                            ),
                          );
                          return;
                        }

                        if (widget!.eventsList != null &&
                            (widget!.eventsList)!.isNotEmpty) {
                          // eventsList contains recurrence event refs, not
                          // notification recipients. Set this reminder once
                          // for the signed-in user.
                          for (int loop1Index = 0;
                              loop1Index < 1;
                              loop1Index++) {
                            if (_model.notifTimes.contains('week')) {
                              _model.weekNotif = functions
                                  .oneWeekBefore(widget!.eventR!.start!);
                              safeSetState(() {});
                              triggerPushNotification(
                                notificationTitle:
                                    'Upcoming: ${widget!.eventR?.title}',
                                notificationText: 'Starts in a week!',
                                scheduledTime: _model.weekNotif!,
                                notificationSound: 'default',
                                userRefs: [currentUserReference!],
                                initialPageName: 'EventDetails',
                                parameterData: {
                                  'eventR': widget!.eventR,
                                },
                              );
                            }
                            if (_model.notifTimes.contains('month')) {
                              _model.monthNotif = functions
                                  .oneMonthBefore(widget!.eventR!.start!);
                              safeSetState(() {});
                              triggerPushNotification(
                                notificationTitle:
                                    'Upcoming: ${widget!.eventR?.title}',
                                notificationText: 'Starts in a month!',
                                scheduledTime: _model.monthNotif!,
                                notificationSound: 'default',
                                userRefs: [currentUserReference!],
                                initialPageName: 'EventDetails',
                                parameterData: {
                                  'eventR': widget!.eventR,
                                },
                              );
                            }
                            if (_model.notifTimes.contains('hour')) {
                              _model.hourNotif = functions
                                  .oneHourBefore(widget!.eventR!.start!);
                              safeSetState(() {});
                              triggerPushNotification(
                                notificationTitle:
                                    'Upcoming: ${widget!.eventR?.title}',
                                notificationText: 'Starts in an hour!',
                                scheduledTime: _model.hourNotif!,
                                notificationSound: 'default',
                                userRefs: [currentUserReference!],
                                initialPageName: 'EventDetails',
                                parameterData: {
                                  'eventR': widget!.eventR,
                                },
                              );
                            }
                            if (_model.notifTimes.contains('day')) {
                              _model.dayNotif = functions
                                  .oneDayBefore(widget!.eventR!.start!);
                              safeSetState(() {});
                              triggerPushNotification(
                                notificationTitle:
                                    'Upcoming: ${widget!.eventR?.title}',
                                notificationText: 'Starts in a day!',
                                scheduledTime: _model.dayNotif!,
                                notificationSound: 'default',
                                userRefs: [currentUserReference!],
                                initialPageName: 'EventDetails',
                                parameterData: {
                                  'eventR': widget!.eventR,
                                },
                              );
                            }
                            if (_model.notifTimes.contains('time')) {
                              triggerPushNotification(
                                notificationTitle:
                                    widget!.eventR!.start!.toString(),
                                notificationText: 'Starting now!',
                                scheduledTime: widget!.eventR!.start!,
                                notificationSound: 'default',
                                userRefs: [currentUserReference!],
                                initialPageName: 'EventDetails',
                                parameterData: {
                                  'eventR': widget!.eventR,
                                },
                              );
                            }
                          }
                        } else {
                          if (_model.notifTimes.contains('week')) {
                            _model.weekNotif =
                                functions.oneWeekBefore(widget!.eventR!.start!);
                            safeSetState(() {});
                            triggerPushNotification(
                              notificationTitle:
                                  'Upcoming: ${widget!.eventR?.title}',
                              notificationText: 'Starts in a week!',
                              scheduledTime: _model.weekNotif!,
                              notificationSound: 'default',
                              userRefs: [currentUserReference!],
                              initialPageName: 'EventDetails',
                              parameterData: {
                                'eventR': widget!.eventR,
                              },
                            );
                          }
                          if (_model.notifTimes.contains('month')) {
                            _model.monthNotif = functions
                                .oneMonthBefore(widget!.eventR!.start!);
                            safeSetState(() {});
                            triggerPushNotification(
                              notificationTitle:
                                  'Upcoming: ${widget!.eventR?.title}',
                              notificationText: 'Starts in a month!',
                              scheduledTime: _model.monthNotif!,
                              notificationSound: 'default',
                              userRefs: [currentUserReference!],
                              initialPageName: 'EventDetails',
                              parameterData: {
                                'eventR': widget!.eventR,
                              },
                            );
                          }
                          if (_model.notifTimes.contains('hour')) {
                            _model.hourNotif =
                                functions.oneHourBefore(widget!.eventR!.start!);
                            safeSetState(() {});
                            triggerPushNotification(
                              notificationTitle:
                                  'Upcoming: ${widget!.eventR?.title}',
                              notificationText: 'Starts in an hour!',
                              scheduledTime: _model.hourNotif!,
                              notificationSound: 'default',
                              userRefs: [currentUserReference!],
                              initialPageName: 'EventDetails',
                              parameterData: {
                                'eventR': widget!.eventR,
                              },
                            );
                          }
                          if (_model.notifTimes.contains('day')) {
                            _model.dayNotif =
                                functions.oneDayBefore(widget!.eventR!.start!);
                            safeSetState(() {});
                            triggerPushNotification(
                              notificationTitle:
                                  'Upcoming: ${widget!.eventR?.title}',
                              notificationText: 'Starts in a day!',
                              scheduledTime: _model.dayNotif!,
                              notificationSound: 'default',
                              userRefs: [currentUserReference!],
                              initialPageName: 'EventDetails',
                              parameterData: {
                                'eventR': widget!.eventR,
                              },
                            );
                          }
                          if (_model.notifTimes.contains('time')) {
                            triggerPushNotification(
                              notificationTitle:
                                  widget!.eventR!.start!.toString(),
                              notificationText: 'Starting now!',
                              scheduledTime: widget!.eventR!.start!,
                              notificationSound: 'default',
                              userRefs: [currentUserReference!],
                              initialPageName: 'EventDetails',
                              parameterData: {
                                'eventR': widget!.eventR,
                              },
                            );
                          }
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Reminder(s) set!',
                              style: TextStyle(
                                color: FlutterFlowTheme.of(context)
                                    .secondaryBackground,
                              ),
                            ),
                            duration: Duration(milliseconds: 4000),
                            backgroundColor:
                                FlutterFlowTheme.of(context).secondary,
                          ),
                        );
                        Navigator.pop(context);

                        context.pushNamed(CalendarWidget.routeName);
                      },
                      text: 'Set reminder(s)',
                      options: FFButtonOptions(
                        width: 50.0,
                        height: 30.0,
                        padding: EdgeInsetsDirectional.fromSTEB(
                            16.0, 0.0, 16.0, 0.0),
                        iconPadding:
                            EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
                        color: FlutterFlowTheme.of(context).primary,
                        textStyle:
                            FlutterFlowTheme.of(context).titleSmall.override(
                                  fontFamily: 'Garet',
                                  color: Colors.white,
                                  fontSize: 14.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w600,
                                ),
                        elevation: 0.0,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                  ),
                ),
              ),
            ].divide(SizedBox(height: 10.0)),
          ),
        ),
      ),
    );
  }
}
