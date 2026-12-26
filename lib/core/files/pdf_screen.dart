import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../dates/app_dates.dart';
import '../network/providers.dart';
import '../theme/app_colors.dart';

/// Draws PDF pages with the phone's own PDF support (PdfPages.kt on Android, AppDelegate.swift on
/// iOS), so the file never has to leave the app.
class PdfPages {
  static const _channel = MethodChannel('lamaerp/pdf');

  final int id;

  /// Height divided by width, for each page.
  final List<double> shapes;
  const PdfPages._(this.id, this.shapes);

  /// Throws a [PlatformException] when the file is damaged or needs a password.
  static Future<PdfPages> open(Uint8List bytes) async {
    final result = (await _channel.invokeMapMethod<String, Object?>('open', bytes))!;
    return PdfPages._(result['id']! as int, (result['shapes']! as List).cast<double>());
  }

  Future<Uint8List> draw(int page, int width) async =>
      (await _channel.invokeMethod<Uint8List>('draw', {'id': id, 'page': page, 'width': width}))!;

  Future<void> close() => _channel.invokeMethod<void>('close', id);
}

/// A private PDF, page under page. Tapping a page opens it larger, where it can be zoomed.
class PdfScreen extends ConsumerStatefulWidget {
  final String name, url;
  const PdfScreen({super.key, required this.name, required this.url});

  @override
  ConsumerState<PdfScreen> createState() => _PdfScreenState();
}

class _PdfScreenState extends ConsumerState<PdfScreen> {
  PdfPages? _pdf;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final l10n = context.l10n;
    setState(() => _error = null);
    final bytes = await ref.read(apiClientProvider).getBytes(widget.url);
    if (!mounted) return;
    if (bytes == null) {
      setState(() => _error = l10n.loadFileFailed);
      return;
    }
    try {
      final pdf = await PdfPages.open(bytes);
      if (!mounted) {
        pdf.close().ignore();
        return;
      }
      setState(() => _pdf = pdf);
    } on PlatformException {
      if (mounted) setState(() => _error = l10n.pdfUnreadable);
    }
  }

  @override
  void dispose() {
    _pdf?.close().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pdf = _pdf, error = _error;
    final dates = ref.watch(appDatesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, height: 1.4)),
                    const SizedBox(height: 8),
                    TextButton(onPressed: _load, child: Text(l10n.tryAgain)),
                  ],
                ),
              ),
            )
          : pdf == null
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                  itemCount: pdf.shapes.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      children: [
                        Semantics(
                          button: true,
                          label: l10n.pageOf(dates.digits(i + 1), dates.digits(pdf.shapes.length)),
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _ZoomedPage(pdf: pdf, page: i))),
                            child: _Page(pdf: pdf, page: i, detail: 1),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(
                            l10n.pageOf(dates.digits(i + 1), dates.digits(pdf.shapes.length)),
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

/// One page. White in the dark look too: it is a picture of paper.
class _Page extends StatefulWidget {
  final PdfPages pdf;
  final int page;

  /// How many times sharper than the screen it is drawn, for zooming.
  final double detail;
  const _Page({required this.pdf, required this.page, required this.detail});

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  Future<Uint8List>? _picture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context);
    // Kept once drawn, even if the phone is turned: drawing it again would make it blink.
    _picture ??= widget.pdf.draw(widget.page, math.min(screen * widget.detail, 2400).round());
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1 / widget.pdf.shapes[widget.page],
        child: ColoredBox(
          color: Colors.white,
          child: FutureBuilder(
            future: _picture,
            builder: (context, drawn) {
              final data = drawn.data;
              if (data != null) return Image.memory(data, fit: BoxFit.contain);
              if (drawn.hasError) return const Center(child: Icon(Icons.broken_image_outlined, color: Colors.black45));
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      );
}

class _ZoomedPage extends StatelessWidget {
  final PdfPages pdf;
  final int page;
  const _ZoomedPage({required this.pdf, required this.page});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: SizedBox.expand(
          child: InteractiveViewer(maxScale: 6, child: Center(child: _Page(pdf: pdf, page: page, detail: 2.5))),
        ),
      );
}
