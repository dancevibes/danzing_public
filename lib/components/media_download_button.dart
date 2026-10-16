import 'dart:async';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import '/backend/media_download/media_download_service.dart';

export '/backend/media_download/media_download_types.dart'
    show MediaDownloadKind;

class MediaDownloadButton extends StatefulWidget {
  const MediaDownloadButton({
    super.key,
    required this.sourceUrl,
    required this.fileName,
    required this.kind,
    required this.color,
  });

  final String sourceUrl;
  final String fileName;
  final MediaDownloadKind kind;
  final Color color;

  @override
  State<MediaDownloadButton> createState() => _MediaDownloadButtonState();
}

class _MediaDownloadButtonState extends State<MediaDownloadButton> {
  bool _isDownloading = false;
  double? _progress;

  Future<void> _download() async {
    if (_isDownloading || widget.sourceUrl.trim().isEmpty) return;
    setState(() {
      _isDownloading = true;
      _progress = null;
    });

    try {
      final result = await saveMediaDownload(
        sourceUrl: widget.sourceUrl,
        fileName: widget.fileName,
        kind: widget.kind,
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      if (!mounted || result == null) return;
      _showMessage('Saved ${result.fileName}.');
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _progress = null;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _errorMessage(Object error) {
    if (error is MediaDownloadInProgressException) {
      return 'This media is already downloading.';
    }
    if (error is MediaDownloadNetworkException || error is TimeoutException) {
      return 'Network connection failed. Check your connection and try again.';
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'storage/object-not-found':
        case 'object-not-found':
          return 'This media file is no longer available.';
        case 'storage/unauthorized':
        case 'storage/unauthenticated':
        case 'unauthorized':
        case 'unauthenticated':
          return 'This media link may have expired or you may no longer have permission. Reopen it and try again.';
        case 'storage/retry-limit-exceeded':
        case 'storage/canceled':
        case 'retry-limit-exceeded':
        case 'canceled':
          return 'The download was interrupted. Check your connection and try again.';
      }
    }
    if (error.toString().contains('HTTP 401') ||
        error.toString().contains('HTTP 403')) {
      return 'The media link may have expired. Reopen the media and try again.';
    }
    return 'Could not download ${widget.fileName}: $error';
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.kind == MediaDownloadKind.video
        ? 'Download video'
        : 'Download audio';
    return IconButton(
      onPressed: _isDownloading || widget.sourceUrl.trim().isEmpty
          ? null
          : _download,
      tooltip: _isDownloading ? 'Downloading media' : label,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      icon: _isDownloading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                value: _progress,
                strokeWidth: 2,
                color: widget.color,
              ),
            )
          : Icon(Icons.download_rounded, color: widget.color),
    );
  }
}
