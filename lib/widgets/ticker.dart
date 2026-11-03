import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/time_format.dart';

/// Reconstrói só o próprio [builder] a cada [interval], para relógios e contadores ao vivo
/// sem redesenhar a tela inteira. O `now` entregue já está no horário de Brasília.
class Ticker extends StatefulWidget {
  final Duration interval; final Widget Function(BuildContext context, DateTime now) builder;
  const Ticker({super.key, required this.builder, this.interval = const Duration(seconds: 1)});
  @override State<Ticker> createState() => _TickerState();
}

class _TickerState extends State<Ticker> {
  late final Timer _timer;
  @override void initState() { super.initState(); _timer = Timer.periodic(widget.interval, (_) => setState(() {})); }
  @override void dispose() { _timer.cancel(); super.dispose(); }
  @override Widget build(BuildContext context) => widget.builder(context, officialNow());
}
