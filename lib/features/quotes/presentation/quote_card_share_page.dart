import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:quotevault/core/models/quote.dart';
import 'package:quotevault/features/quotes/presentation/quote_card.dart';

/// A full-screen page that lets the user preview a quote card in multiple
/// styles, then share or save it as an image.
class QuoteCardSharePage extends StatefulWidget {
  const QuoteCardSharePage({
    super.key,
    required this.quote,
  });

  final Quote quote;

  @override
  State<QuoteCardSharePage> createState() => _QuoteCardSharePageState();
}

class _QuoteCardSharePageState extends State<QuoteCardSharePage> {
  final _repaintKey = GlobalKey();
  QuoteCardStyle _style = QuoteCardStyle.classic;
  bool _isBusy = false;

  Future<Uint8List> _capturePng() async {
    final boundary = _repaintKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _shareCard() async {
    setState(() => _isBusy = true);
    try {
      final bytes = await _capturePng();
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path)..writeAsBytesSync(bytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: '"${widget.quote.text}" — ${widget.quote.author}',
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _saveCard() async {
    setState(() => _isBusy = true);
    try {
      final bytes = await _capturePng();
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path)..writeAsBytesSync(bytes);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved quote card to $path')),
      );

      // If you want the image to appear in the platform gallery,
      // you can integrate image_gallery_saver or similar later.
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Share quote card'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          ToggleButtons(
            isSelected: QuoteCardStyle.values.map((s) => s == _style).toList(),
            onPressed: (index) {
              setState(() {
                _style = QuoteCardStyle.values[index];
              });
            },
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('Classic'),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('Gradient'),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('Minimal'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Center(
              child: RepaintBoundary(
                key: _repaintKey,
                child: SizedBox(
                  width: 400,
                  height: 400,
                  child: QuoteCard(
                    quote: widget.quote,
                    style: _style,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_isBusy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _shareCard,
                    icon: const Icon(Icons.share),
                    label: const Text('Share card'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _saveCard,
                    icon: const Icon(Icons.download),
                    label: const Text('Save image'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
