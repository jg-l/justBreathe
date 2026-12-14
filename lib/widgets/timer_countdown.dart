import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_breathe/generated/l10n.dart';
import 'package:just_breathe/model/quote.dart';
import 'package:just_breathe/utils/extensions.dart';
import 'package:just_breathe/utils/sound.dart';
import 'package:just_breathe/pages_routes.dart';
import 'package:just_breathe/screens/completion_screen.dart';
import 'package:just_breathe/screens/main_screen.dart';
import 'package:just_breathe/utils/utils.dart';
import 'package:just_breathe/widgets/box_breathe.dart';
import 'package:just_breathe/widgets/nash_breathe.dart';
import 'package:just_breathe/widgets/countdown_circle.dart';
import 'package:styled_widget/styled_widget.dart';

/// This is the class that is responsible for keeping a timer.
/// It can either display a simple breathe animation, if [zenMode] is enabled
/// or traditional countdown timer, or the box breathing guide if
/// [boxSideLength] is given (with the countdown below it unless [zenMode])
/// It can play a gong sounds to mark the beginning and end of the countdown
class TimerCountdown extends ConsumerStatefulWidget {
  /// How many seconds to countdown from
  final Duration duration;
  final bool zenMode;
  final bool playSounds;
  /// How long each phase of box breathing lasts, or null for a free session
  final Duration? boxSideLength;
  TimerCountdown(this.duration,
      {this.zenMode = false,
      this.playSounds = false,
      this.boxSideLength,
      Key? key})
      : super(key: key);

  @override
  _TimerCountdown createState() => _TimerCountdown();
}

class _TimerCountdown extends ConsumerState<TimerCountdown> {
  late Stopwatch _stopwatch;
  // The thing that ticks
  late Timer _timer;
  // Keeps track of how much time has elapsed
  late Duration _elapsedTime;
  // This string that is displayed as the countdown timer
  String _display = 'Be at peace';

  // Play a sound
  void _playSound() {
    if (widget.playSounds) {
      ref.read(gongProvider)();
    }
  }

  @override
  void initState() {
    super.initState();
    _playSound();
    _elapsedTime = widget.duration;
    _stopwatch = Stopwatch();
    // start();
    start();
  }

  @override
  void dispose() {
    super.dispose();
    _timer.cancel();
    _stopwatch.stop();
  }

  // This will start the Timer
  void start() {
    if (!_stopwatch.isRunning) {
      _stopwatch.start();
    }
    // if (_timer != null) {
    //   if (_timer.isActive) return;
    // }
    _timer = Timer.periodic(Duration(milliseconds: 10), (Timer t) {
      // update display
      setState(() {
        var diff = (_elapsedTime - _stopwatch.elapsed);
        _display = diff.clockFmt();
        if (diff.inMilliseconds <= 0) {
          _playSound();
          stop(cancelled: false);
        }
      });
    });
  }

  // This will pause the timer
  void pause() {
    if (!_stopwatch.isRunning) {
      return;
    }
    setState(() {
      _stopwatch.stop();
    });
  }

  // This will stop the timer
  void stop({bool cancelled = true}) {
    if (!_stopwatch.isRunning) {
      return;
    }
    setState(() {
      _timer.cancel();
      _stopwatch.stop();
    });

    if (cancelled) {
      Navigator.of(context).pushReplacement(
          PageRoutes.fade(() => MainScreen(), milliseconds: 450));
    } else {
      Quote _quote = getQuote(context);
      Navigator.of(context).pushReplacement(PageRoutes.fade(
          () => CompletionScreen(
                quote: _quote,
              ),
          milliseconds: 800));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        widget.boxSideLength != null
            ? Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: BoxBreathe(sideLength: widget.boxSideLength!),
                    ),
                    if (!widget.zenMode)
                      Text(
                        _display,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                  ],
                ),
              )
            : widget.zenMode
            ? Expanded(child: CupertinoBreathe())
            : Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox.expand(
                      child: CountdownCircle(
                        duration: widget.duration,
                      ),
                    ),
                    Container(
                      child: Text(
                        _display,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
        Flexible(
          flex: 1,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 21.0),
            child: TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(68.0)),
                backgroundColor: Theme.of(context).disabledColor,
              ),
              onPressed: () => stop(),
              child: Text(
                S.of(context).endButton.toUpperCase(),
                style: GoogleFonts.varelaRound(
                  color: Color(0xFF707073),
                  fontWeight: FontWeight.w600,
                  fontSize: 18.0,
                ),
              ).padding(all: 18.0),
            ),
          ),
        ),
      ],
    );
  }
}
