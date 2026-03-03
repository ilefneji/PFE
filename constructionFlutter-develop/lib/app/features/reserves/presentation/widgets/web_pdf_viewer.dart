import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../domain/models/marker_model.dart';
import '../manager/controllers/pdf_view_controller.dart';
import '../manager/controllers/reserve_controller.dart';

class WebPDFViewer extends StatefulWidget {
  final String pdfUrl;
  final List<MarkerModel>? initialMarkers;
  final bool showAppBar;
  final bool enableZoom;
  final Color markerColor;
  final bool enableMarkerEditing;
  final bool showMarkerTooltip;

  const WebPDFViewer({
    required this.pdfUrl,
    super.key,
    this.initialMarkers,
    this.showAppBar = true,
    this.enableZoom = false,
    this.markerColor = Colors.blue,
    this.enableMarkerEditing = true,
    this.showMarkerTooltip = true,
  });

  @override
  State<WebPDFViewer> createState() => _WebPDFViewerState();
}

class _WebPDFViewerState extends State<WebPDFViewer> {
  WebViewController? webViewController;
  final controller = Get.put(PDFViewController());
  bool isLoading = true;
  String? base64PdfData;

  // Convert Flutter color to hex string for JavaScript
  String _colorToHex(Color color) => '#${color.value.toRadixString(16).substring(2, 8)}';

  @override
  void initState() {
    super.initState();
    if (widget.initialMarkers != null) {
      controller.setInitialMarkers(widget.initialMarkers!);
    }
    _initializeWebView();
    _loadPdf();
  }

  void _initializeWebView() {
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'MarkerChannel',
        onMessageReceived: (JavaScriptMessage message) {
          print('Received message: ${message.message}');
          final data = jsonDecode(message.message);
          print('Decoded data: $data');

          switch (data['type']) {
            case 'pageSize':
              final pageNumber = data['pageNumber'] as int;
              final width = (data['width'] as num).toDouble();
              final height = (data['height'] as num).toDouble();
              print('PageSize received: $pageNumber, $width x $height');
              controller.setPageSize(pageNumber, Size(width, height));

              // Add initial markers after page size is set
              if (widget.initialMarkers != null) {
                for (final marker in widget.initialMarkers!) {
                  webViewController?.runJavaScript('''
                    const markerId = '${marker.id}';
                    const pageNumber = ${marker.pageNumber};
                    const x = ${marker.position.dx};
                    const y = ${marker.position.dy};
                    addMarker(markerId, pageNumber, x, y);
                  ''');
                }
              }
              break;
            case 'click':
              final pageNumber = data['pageNumber'] as int;
              final x = (data['x'] as num).toDouble();
              final y = (data['y'] as num).toDouble();
              print('Click received: page=$pageNumber, x=$x, y=$y');
              controller.addMarker(pageNumber, Offset(x, y));
              break;
            case 'markerMoved':
              final id = data['id'];
              final pageNumber = data['pageNumber'] as int;
              final x = (data['x'] as num).toDouble();
              final y = (data['y'] as num).toDouble();
              print('Marker moved: id=$id, page=$pageNumber, x=$x, y=$y');
              controller.updateMarkerPosition(id, pageNumber, Offset(x, y));
              break;
            case 'deleteMarker':
              final id = data['id'];
              print('Marker deleted: id=$id');
              controller.removeMarker(id.toString());
              break;
            case 'error':
              print('PDF Error: ${data['message']}');
              break;
            default:
              print('Unknown message type: ${data['type']}');
              break;
          }
        },
      );
  }

  Future<void> _loadPdf() async {
    try {
      final response = await http.get(Uri.parse(widget.pdfUrl));
      if (response.statusCode == 200) {
        setState(() {
          base64PdfData = base64Encode(response.bodyBytes);
        });

        await webViewController?.loadHtmlString(_getHtmlContent());

        // Add a delay to ensure the HTML content is fully loaded and JavaScript functions are defined
        await Future.delayed(const Duration(milliseconds: 500));

        // Call loadPDF after HTML content is loaded
        await webViewController?.runJavaScript('''
          if (typeof loadPDF === 'function') {
            loadPDF("$base64PdfData");
          } else {
            console.error('loadPDF function not defined yet');
            // Retry after a short delay
            setTimeout(function() {
              if (typeof loadPDF === 'function') {
                loadPDF("$base64PdfData");
              } else {
                console.error('loadPDF function still not defined after delay');
              }
            }, 1000);
          }
          ''');

        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading PDF: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  String _getHtmlContent() {
    // Pass the enableZoom parameter to JavaScript
    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=${widget.enableZoom ? '3.0' : '1.0'}, minimum-scale=1.0, user-scalable=${widget.enableZoom ? 'yes' : 'no'}">
        <script src="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js"></script>
        <style>
          html, body {
            margin: 0;
            padding: 0;
            width: 100%;
            height: 100%;
            overflow: hidden;
            background-color: #404040;
          }
          #viewerContainer {
            width: 100%;
            height: 100%;
            position: fixed;
            top: 0;
            left: 0;
            overflow: hidden;
            background-color: #404040;
            -webkit-overflow-scrolling: touch;
          }
          #pdfContainer {
            position: absolute;
            transform-origin: 0 0;
            will-change: transform;
            background-color: white;
          }
          .page {
            display: block;
            margin: 0 auto;
            background-color: white;
          }
          .marker {
            position: fixed;
            width: 24px;
            height: 24px;
            margin: -12px 0 0 -12px;
            cursor: pointer;
            z-index: 1000;
            pointer-events: auto;
          }
          .marker-icon {
            width: 100%;
            height: 100%;
            background-color: ${_colorToHex(widget.markerColor)};
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            box-shadow: 0 2px 4px rgba(0,0,0,0.2);
            transition: transform 0.2s ease;
            position: relative;
          }
          .marker:hover .marker-icon {
            transform: scale(1.2);
            background-color: ${_colorToHex(widget.markerColor.withOpacity(0.8))};
          }
          
          .marker-number {
            font-size: 12px;
            font-weight: bold;
            color: white;
            position: relative;
            z-index: 2;
          }
          
          .marker-delete {
            position: absolute;
            top: -8px;
            right: -8px;
            width: 18px;
            height: 18px;
            background-color: #f44336;
            border-radius: 50%;
            color: white;
            font-size: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            opacity: 0;
            transition: opacity 0.2s ease;
            z-index: 3;
          }
            
          .marker:hover .marker-delete {
            opacity: 1;
          }
          .marker-tooltip {
            position: absolute;
            bottom: 100%;
            left: 50%;
            transform: translateX(-50%) translateY(-8px);
            background-color: rgba(33, 33, 33, 0.9);
            color: white;
            padding: 6px 12px;
            border-radius: 4px;
            font-size: 12px;
            white-space: nowrap;
            pointer-events: none;
            opacity: 0;
            transition: all 0.2s ease;
            z-index: 1000;
          }
          .marker:hover .marker-tooltip {
            opacity: 1;
            transform: translateX(-50%) translateY(-4px);
          }
          .issue-details {
            position: fixed;
            bottom: 24px;
            right: 24px;
            background: white;
            border-radius: 8px;
            padding: 16px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.15);
            max-width: 300px;
            z-index: 1000;
            animation: slideIn 0.3s ease;
          }
          @keyframes slideIn {
            from {
              opacity: 0;
              transform: translateY(20px);
            }
            to {
              opacity: 1;
              transform: translateY(0);
            }
          }
        </style>
      </head>
      <body>
        <div id="viewerContainer">
          <div id="pdfContainer"></div>
        </div>
        <script>
          // Initialize PDF.js worker
          pdfjsLib.GlobalWorkerOptions.workerSrc = 'https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.worker.min.js';

          // Define loadPDF function globally
          window.loadPDF = async function(base64Data) {
            try {
              const binaryString = atob(base64Data);
              const bytes = new Uint8Array(binaryString.length);
              for (let i = 0; i < binaryString.length; i++) {
                bytes[i] = binaryString.charCodeAt(i);
              }
              const loadingTask = pdfjsLib.getDocument({data: bytes});
              pdfDoc = await loadingTask.promise;
              
              // Load first page
              const page = await pdfDoc.getPage(1);
              
              // Get container dimensions
              const containerWidth = viewerContainer.clientWidth;
              const containerHeight = viewerContainer.clientHeight;
              
              // Calculate scale to fit both width and height
              const viewport = page.getViewport({scale: 1.0});
              const scaleX = containerWidth / viewport.width;
              const scaleY = containerHeight / viewport.height;
              
              // Use the larger scale to ensure PDF fills the screen
              currentScale = Math.max(scaleX, scaleY);
              minScale = Math.min(scaleX, scaleY);
              
              // Apply scale
              const scaledViewport = page.getViewport({scale: currentScale});
              
              // Setup canvas
              const canvas = document.createElement('canvas');
              canvas.width = scaledViewport.width;
              canvas.height = scaledViewport.height;
              
              // Create wrapper div for the page
              const wrapper = document.createElement('div');
              wrapper.className = 'page';
              wrapper.setAttribute('data-page-number', '1');
              wrapper.style.width = scaledViewport.width + 'px';
              wrapper.style.height = scaledViewport.height + 'px';
              wrapper.appendChild(canvas);
              
              // Clear and append
              pdfContainer.innerHTML = '';
              pdfContainer.appendChild(wrapper);
              
              // Render PDF
              const context = canvas.getContext('2d');
              await page.render({
                canvasContext: context,
                viewport: scaledViewport
              }).promise;
              
              // Center the PDF
              currentX = (containerWidth - scaledViewport.width) / 2;
              currentY = (containerHeight - scaledViewport.height) / 2;
              
              // Initial transform
              updateTransform();
              
              // Add click handler for adding markers - more robust implementation
              wrapper.addEventListener('click', function(e) {
                // If marker editing is disabled, don't add markers on click
                if (!${widget.enableMarkerEditing}) {
                  console.log('Marker editing is disabled, ignoring click');
                  return;
                }
                
                if (!isDragging) {
                  console.log('PDF wrapper clicked');
                  
                  // Get the canvas element
                  const canvas = document.querySelector('canvas');
                  if (!canvas) {
                    console.error('Canvas not found');
                    return;
                  }
                  
                  // Get the bounding rectangles
                  const canvasRect = canvas.getBoundingClientRect();
                  const wrapperRect = wrapper.getBoundingClientRect();
                  
                  // Calculate click position relative to the canvas
                  const canvasX = e.clientX - canvasRect.left;
                  const canvasY = e.clientY - canvasRect.top;
                  
                  // Normalize coordinates (0-1)
                  const normalizedX = canvasX / canvasRect.width;
                  const normalizedY = canvasY / canvasRect.height;
                  
                  console.log('Click coordinates:', {
                    clientX: e.clientX,
                    clientY: e.clientY,
                    canvasRect,
                    canvasX,
                    canvasY,
                    normalizedX,
                    normalizedY
                  });
                  
                  // More forgiving bounds check
                  if (normalizedX >= -0.1 && normalizedX <= 1.1 && normalizedY >= -0.1 && normalizedY <= 1.1) {
                    // Clamp values to valid range
                    const clampedX = Math.max(0, Math.min(1, normalizedX));
                    const clampedY = Math.max(0, Math.min(1, normalizedY));
                    
                    const markerId = Date.now();
                    addMarker(markerId, 1, clampedX, clampedY);
                    
                    sendMessage('click', {
                      pageNumber: 1,
                      x: Number(clampedX.toFixed(6)),
                      y: Number(clampedY.toFixed(6))
                    });
                  } else {
                    console.log('Click outside valid bounds');
                  }
                }
              });
              
              // Notify about page size
              sendMessage('pageSize', {
                pageNumber: 1,
                width: scaledViewport.width,
                height: scaledViewport.height
              });
              
            } catch (error) {
              console.error('Error loading PDF:', error);
              sendMessage('error', {
                message: error.toString()
              });
            }
          };

          // Initialize variables
          const viewerContainer = document.getElementById('viewerContainer');
          const pdfContainer = document.getElementById('pdfContainer');
          
          let pdfDoc = null;
          let currentScale = 1.0;
          let minScale = 0.5;
          let maxScale = 3.0;
          let currentX = 0;
          let currentY = 0;
          let startX = 0;
          let startY = 0;
          let isDragging = false;
          let markers = new Map();

          // Safe channel communication
          function sendMessage(type, data) {
            try {
              if (window.MarkerChannel) {
                console.log('Sending message:', { type, ...data });
                window.MarkerChannel.postMessage(JSON.stringify({
                  type: type,
                  ...data
                }));
              }
            } catch (error) {
              console.error('Channel communication error:', error);
            }
          }

          // Optimized pan handling - zoom can be disabled via enableZoom parameter
          viewerContainer.addEventListener('wheel', function(e) {
            e.preventDefault();
            
            // Check if zoom is enabled via Flutter parameter
            if (${widget.enableZoom}) {
              const zoomSpeed = 0.1;
              const delta = e.deltaY < 0 ? zoomSpeed : -zoomSpeed;
              const newScale = Math.min(Math.max(currentScale * (1 + delta), minScale), maxScale);
              
              if (newScale !== currentScale) {
                const rect = pdfContainer.getBoundingClientRect();
                const mouseX = e.clientX - rect.left;
                const mouseY = e.clientY - rect.top;
                
                const scaleChange = newScale / currentScale;
                currentScale = newScale;
                
                currentX = e.clientX - (mouseX * scaleChange + (e.clientX - currentX));
                currentY = e.clientY - (mouseY * scaleChange + (e.clientY - currentY));
                
                updateTransform();
              }
            }
          });

          viewerContainer.addEventListener('mousedown', function(e) {
            if (e.button === 0) {
              isDragging = true;
              startX = e.clientX - currentX;
              startY = e.clientY - currentY;
              viewerContainer.style.cursor = 'grabbing';
            }
          });

          document.addEventListener('mousemove', function(e) {
            if (isDragging) {
              currentX = e.clientX - startX;
              currentY = e.clientY - startY;
              updateTransform();
            }
          });

          document.addEventListener('mouseup', function() {
            isDragging = false;
            viewerContainer.style.cursor = 'default';
          });

          let touchStartX, touchStartY, lastTouchDistance;

          viewerContainer.addEventListener('touchstart', function(e) {
            console.log('Touch start event received');
            e.preventDefault();
            if (e.touches.length === 2) {
              const touch1 = e.touches[0];
              const touch2 = e.touches[1];
              lastTouchDistance = Math.hypot(
                touch2.clientX - touch1.clientX,
                touch2.clientY - touch1.clientY
              );
            } else if (e.touches.length === 1) {
              const touch = e.touches[0];
              touchStartX = touch.clientX - currentX;
              touchStartY = touch.clientY - currentY;
              
              // Initialize long press detection
              initialTouchX = touch.clientX;
              initialTouchY = touch.clientY;
              
              // Clear any existing timer
              clearTimeout(longPressTimer);
              
              // Start long press timer
              longPressTimer = setTimeout(() => {
                console.log('Long press timer triggered');
                longPressActive = true;
                
                // Create visual indicator at touch position
                longPressIndicator = createLongPressIndicator(initialTouchX, initialTouchY);
                
                // Vibrate device if supported
                if (navigator.vibrate) {
                  navigator.vibrate(50);
                }
                
              }, 600); // Increased to 600ms for more reliable detection
            }
          });

          viewerContainer.addEventListener('touchmove', function(e) {
            console.log('Touch move event');
            e.preventDefault();
            if (e.touches.length === 2 && ${widget.enableZoom}) {
              // Only handle pinch zoom if zoom is enabled
              const touch1 = e.touches[0];
              const touch2 = e.touches[1];
              const distance = Math.hypot(
                touch2.clientX - touch1.clientX,
                touch2.clientY - touch1.clientY
              );
              
              const deltaScale = (distance - lastTouchDistance) * 0.005;
              const newScale = Math.min(Math.max(currentScale * (1 + deltaScale), minScale), maxScale);
              
              if (newScale !== currentScale) {
                const centerX = (touch1.clientX + touch2.clientX) / 2;
                const centerY = (touch1.clientY + touch2.clientY) / 2;
                
                currentScale = newScale;
                updateTransform();
              }
              
              lastTouchDistance = distance;
              
              // Cancel long press when using two fingers
              clearTimeout(longPressTimer);
              longPressActive = false;
              removeLongPressIndicator();
              
            } else if (e.touches.length === 1) {
              const touch = e.touches[0];
              
              // If long press is active, update the indicator position
              if (longPressActive && longPressIndicator) {
                longPressIndicator.style.left = touch.clientX + 'px';
                longPressIndicator.style.top = touch.clientY + 'px';
                
                // Update the initial position for marker placement
                initialTouchX = touch.clientX;
                initialTouchY = touch.clientY;
              } else {
                // Check if finger moved too much before long press activated
                const moveX = Math.abs(touch.clientX - initialTouchX);
                const moveY = Math.abs(touch.clientY - initialTouchY);
                
                if (moveX > movementThreshold || moveY > movementThreshold) {
                  clearTimeout(longPressTimer);
                  removeLongPressIndicator();
                }
                
                // Update pan position
                currentX = touch.clientX - touchStartX;
                currentY = touch.clientY - touchStartY;
                updateTransform();
              }
            }
          });

          // Variables for long press functionality
          let longPressTimer;
          let longPressActive = false;
          let longPressIndicator = null;
          let initialTouchX, initialTouchY;
          let movementThreshold = 20; // Increased threshold for movement detection
          
          // Create a long press indicator element
          function createLongPressIndicator(x, y) {
            // Remove any existing indicator first
            removeLongPressIndicator();
            
            const indicator = document.createElement('div');
            indicator.style.position = 'fixed';
            indicator.style.left = x + 'px';
            indicator.style.top = y + 'px';
            indicator.style.width = '60px'; // Larger indicator
            indicator.style.height = '60px';
            indicator.style.borderRadius = '50%';
            indicator.style.backgroundColor = 'rgba(33, 150, 243, 0.3)';
            indicator.style.border = '2px solid rgba(33, 150, 243, 0.8)';
            indicator.style.transform = 'translate(-50%, -50%)';
            indicator.style.zIndex = '2000';
            indicator.style.pointerEvents = 'none';
            indicator.style.transition = 'transform 0.2s ease, opacity 0.2s ease';
            indicator.id = 'long-press-indicator';
            
            // Add animation
            indicator.style.animation = 'pulse 1s infinite';
            
            // Add the animation keyframes
            const style = document.createElement('style');
            style.textContent = `
              @keyframes pulse {
                0% { transform: translate(-50%, -50%) scale(0.8); opacity: 0.7; }
                50% { transform: translate(-50%, -50%) scale(1.2); opacity: 0.9; }
                100% { transform: translate(-50%, -50%) scale(0.8); opacity: 0.7; }
              }
            `;
            document.head.appendChild(style);
            
            // Add a center dot for more precise positioning
            const centerDot = document.createElement('div');
            centerDot.style.position = 'absolute';
            centerDot.style.top = '50%';
            centerDot.style.left = '50%';
            centerDot.style.width = '6px';
            centerDot.style.height = '6px';
            centerDot.style.backgroundColor = 'white';
            centerDot.style.borderRadius = '50%';
            centerDot.style.transform = 'translate(-50%, -50%)';
            indicator.appendChild(centerDot);
            
            document.body.appendChild(indicator);
            return indicator;
          }
          
          // Remove the long press indicator
          function removeLongPressIndicator() {
            if (longPressIndicator) {
              longPressIndicator.remove();
              longPressIndicator = null;
            }
          }
          
          // Note: Long press detection is now handled in the main touchstart event listener

          viewerContainer.addEventListener('touchend', function(e) {
            console.log('Touch end event');
            
            // If long press was active, add marker at the precise location
            if (longPressActive) {
              console.log('Adding marker after long press');
              addMarkerAtPosition(initialTouchX, initialTouchY);
              
              // Prevent normal click events
              e.preventDefault();
              e.stopPropagation();
            }
            
            // Reset long press state
            clearTimeout(longPressTimer);
            longPressActive = false;
            removeLongPressIndicator();
          });

          // Note: Touch move handling for long press is now in the main touchmove event listener

          function updateTransform() {
            pdfContainer.style.transform = 'translate(' + currentX + 'px, ' + currentY + 'px) scale(' + currentScale + ')';
            updateAllMarkers();
          }

          function addMarker(id, pageNumber, x, y) {
            console.log('addMarker called with:', { id, pageNumber, x, y });
            const marker = document.createElement('div');
            marker.className = 'marker';
            marker.setAttribute('data-marker-id', id);
            marker.setAttribute('data-x', x);
            marker.setAttribute('data-y', y);
            marker.setAttribute('data-page', pageNumber);
            
            const icon = document.createElement('div');
            icon.className = 'marker-icon';
            
            // Create a more visually appealing marker with number
            const markerNumber = document.createElement('span');
            markerNumber.className = 'marker-number';
            markerNumber.textContent = markers.size + 1;
            icon.appendChild(markerNumber);
            
            // Add delete button if editing is enabled
            if (${widget.enableMarkerEditing}) {
              const deleteBtn = document.createElement('div');
              deleteBtn.className = 'marker-delete';
              deleteBtn.innerHTML = '&times;';
              deleteBtn.style.visibility = 'visible';
              deleteBtn.style.pointerEvents = 'auto';
              deleteBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                e.preventDefault();
                console.log('Delete button clicked for marker:', id);
                sendMessage('deleteMarker', { id: id });
                marker.remove();
                markers.delete(id);
              });
              icon.appendChild(deleteBtn);
            }
            
            marker.appendChild(icon);

            // Only add tooltip if enabled
            if (${widget.showMarkerTooltip}) {
              const tooltip = document.createElement('div');
              tooltip.className = 'marker-tooltip';
              tooltip.textContent = 'Marker ' + (markers.size + 1);
              marker.appendChild(tooltip);
            }

            let markerIsDragging = false;
            let startX, startY;

            marker.addEventListener('mousedown', (e) => {
              if (e.button === 0) {
                markerIsDragging = true;
                startX = e.clientX;
                startY = e.clientY;
                marker.style.transition = 'none';
                e.stopPropagation();
                
                document.addEventListener('mousemove', onDrag);
                document.addEventListener('mouseup', stopDrag);
              }
            });

            function onDrag(e) {
              if (!markerIsDragging) return;
              
              const rect = viewerContainer.getBoundingClientRect();
              const x = (e.clientX - rect.left) / (rect.width * currentScale);
              const y = (e.clientY - rect.top) / (rect.height * currentScale);
              
              if (x >= 0 && x <= 1 && y >= 0 && y <= 1) {
                marker.setAttribute('data-x', x);
                marker.setAttribute('data-y', y);
                updateMarkerPosition(marker);
              }
            }

            function stopDrag(e) {
              if (!markerIsDragging) return;
              
              markerIsDragging = false;
              marker.style.transition = '';
              
              const x = parseFloat(marker.getAttribute('data-x'));
              const y = parseFloat(marker.getAttribute('data-y'));
              
              sendMessage('markerMoved', {
                id: id,
                pageNumber: pageNumber,
                x: x,
                y: y
              });
              
              document.removeEventListener('mousemove', onDrag);
              document.removeEventListener('mouseup', stopDrag);
            }

            viewerContainer.appendChild(marker);
            markers.set(id, marker);
            updateMarkerPosition(marker);
          }

          function updateMarkerPosition(marker) {
            const x = parseFloat(marker.getAttribute('data-x'));
            const y = parseFloat(marker.getAttribute('data-y'));
            const page = parseInt(marker.getAttribute('data-page'));
            
            // Find the canvas directly for more accurate positioning
            const canvas = document.querySelector('canvas');
            if (canvas) {
              const rect = canvas.getBoundingClientRect();
              
              // Calculate absolute position based on normalized coordinates
              const left = rect.left + (x * rect.width);
              const top = rect.top + (y * rect.height);
              
              // Position the marker
              marker.style.left = left + 'px';
              marker.style.top = top + 'px';
              marker.style.transform = 'translate(-50%, -50%) scale(' + (1/currentScale) + ')';
              marker.style.visibility = 'visible';
              
              console.log('Updated marker position:', { 
                markerId: marker.getAttribute('data-marker-id'),
                x, y, left, top, 
                canvasRect: rect
              });
            } else {
              // Hide marker if canvas is not found
              marker.style.visibility = 'hidden';
            }
          }

          function updateAllMarkers() {
            markers.forEach((marker) => {
              updateMarkerPosition(marker);
            });
          }

          function addMarkerAtPosition(clientX, clientY) {
            console.log('addMarkerAtPosition called with:', { clientX, clientY });
            
            // If marker editing is disabled, don't add markers
            if (!${widget.enableMarkerEditing}) {
              console.log('Marker editing is disabled, ignoring marker placement');
              return null;
            }
            
            // Find the canvas element directly
            const canvas = document.querySelector('canvas');
            if (!canvas) {
              console.error('Canvas not found');
              return null;
            }
            
            // Get the bounding rectangle of the canvas
            const rect = canvas.getBoundingClientRect();
            console.log('Canvas rect:', rect);
            
            // Calculate normalized coordinates (0-1) relative to the canvas
            const normalizedX = (clientX - rect.left) / rect.width;
            const normalizedY = (clientY - rect.top) / rect.height;
            
            console.log('Calculated normalized coordinates:', { normalizedX, normalizedY });
            
            // More forgiving bounds check with larger tolerance
            if (normalizedX >= -0.1 && normalizedX <= 1.1 && normalizedY >= -0.1 && normalizedY <= 1.1) {
              // Clamp values to valid range for storage
              const clampedX = Math.max(0, Math.min(1, normalizedX));
              const clampedY = Math.max(0, Math.min(1, normalizedY));
              
              const markerId = Date.now();
              const marker = addMarker(markerId, 1, clampedX, clampedY);
              
              // Use higher precision when sending coordinates
              sendMessage('click', {
                pageNumber: 1,
                x: Number(clampedX.toFixed(8)),
                y: Number(clampedY.toFixed(8))
              });
              
              // Add visual feedback for successful marker placement
              const feedback = document.createElement('div');
              feedback.style.position = 'fixed';
              feedback.style.left = clientX + 'px';
              feedback.style.top = clientY + 'px';
              feedback.style.width = '50px';
              feedback.style.height = '50px';
              feedback.style.borderRadius = '50%';
              feedback.style.backgroundColor = 'rgba(76, 175, 80, 0.3)';
              feedback.style.transform = 'translate(-50%, -50%) scale(0)';
              feedback.style.zIndex = '1999';
              feedback.style.pointerEvents = 'none';
              feedback.style.animation = 'markerFeedback 0.5s ease-out forwards';
              
              const feedbackStyle = document.createElement('style');
              feedbackStyle.textContent = `
                @keyframes markerFeedback {
                  0% { transform: translate(-50%, -50%) scale(0); opacity: 0.8; }
                  100% { transform: translate(-50%, -50%) scale(2); opacity: 0; }
                }
              `;
              document.head.appendChild(feedbackStyle);
              document.body.appendChild(feedback);
              
              // Remove the feedback element after animation completes
              setTimeout(() => {
                feedback.remove();
              }, 500);
              
              return marker;
            } else {
              console.log('Coordinates out of bounds');
              return null;
            }
          }

          // Regular click to add marker with direct canvas targeting
          viewerContainer.addEventListener('click', function(e) {
            if (!isDragging) {
              e.preventDefault();
              
              // Only handle clicks directly on the viewer container (not on markers)
              if (e.target === viewerContainer || e.target.tagName === 'CANVAS' || e.target.classList.contains('page')) {
                console.log('Valid click target:', e.target);
                const clickX = e.clientX;
                const clickY = e.clientY;
                console.log('Click detected at:', { clickX, clickY, target: e.target });
                addMarkerAtPosition(clickX, clickY);
              } else {
                console.log('Click on non-PDF element, ignoring for marker placement');
              }
            }
          });

          // Right click to add marker with improved targeting
          viewerContainer.addEventListener('contextmenu', function(e) {
            e.preventDefault();
            
            // If marker editing is disabled, don't add markers on right-click
            if (!${widget.enableMarkerEditing}) {
              console.log('Marker editing is disabled, ignoring right-click');
              return;
            }
            
            // Only handle right-clicks directly on the viewer or canvas
            if (e.target === viewerContainer || e.target.tagName === 'CANVAS' || e.target.classList.contains('page')) {
              console.log('Valid right-click target');
              addMarkerAtPosition(e.clientX, e.clientY);
            }
          });

          function showIssueDetails(id) {
            const marker = markers.get(id);
            if (!marker) return;
            
            const details = document.createElement('div');
            details.className = 'issue-details';
            details.innerHTML = `
              <h3 style="margin: 0 0 8px 0; color: #333;">Issue Details</h3>
              <p style="margin: 0; color: #666;">Marker ID: ${1}</p>
              <div style="margin-top: 12px;">
                <button onclick="this.parentElement.parentElement.remove()" 
                        style="background: #f44336; color: white; border: none; 
                               padding: 6px 12px; border-radius: 4px; cursor: pointer;">
                  Close
                </button>
              </div>
            `;
            
            // Remove any existing details
            const existingDetails = document.querySelector('.issue-details');
            if (existingDetails) {
              existingDetails.remove();
            }
            
            document.body.appendChild(details);
          }

          // CSS for new elements
          const style = document.createElement('style');
          style.textContent = `
            .marker-icon {
              font-size: 18px;
              position: absolute;
              top: 50%;
              left: 50%;
              transform: translate(-50%, -50%);
            }
            .marker-tooltip {
              position: absolute;
              bottom: 100%;
              left: 50%;
              transform: translateX(-50%);
              background-color: #333;
              color: #fff;
              padding: 5px;
              border-radius: 3px;
              visibility: hidden;
              white-space: nowrap;
              z-index: 10;
            }
            .issue-details {
              position: fixed;
              bottom: 20px;
              right: 20px;
              background-color: #fff;
              border: 1px solid #ddd;
              padding: 10px;
              box-shadow: 0 2px 5px rgba(0,0,0,0.3);
              z-index: 100;
            }
          `;
          document.head.appendChild(style);
        </script>
      </body>
      </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text('Sélectionner une zone'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Get.back(
                    result: controller.markers.isEmpty
                        ? null
                        : controller.markers),
              ),
              actions: [
                // Clear all markers button
                Obx(() {
                  final markers = controller.markers;
                  return IconButton(
                    icon: const Icon(Icons.delete_sweep),
                    tooltip: 'Effacer tous les marqueurs',
                    onPressed: markers.isEmpty
                        ? null
                        : () => {
                              controller.clearMarkers(),
                              webViewController?.runJavaScript('markers.forEach((_, marker) => marker.remove()); markers.clear();')
                            },
                  );
                }),
                // Confirm button
                Obx(() {
                  final markers = controller.markers;
                  return IconButton(
                    icon: const Icon(Icons.check),
                    tooltip: 'Confirmer la sélection',
                    onPressed: markers.isEmpty
                        ? null
                        : () => {
                              Get.find<ReserveController>()
                                  .markers
                                  .addAll(markers),
                              Get.back()
                            },
                  );
                }),
              ],
            )
          : null,
      body: Stack(
        children: [
          if (webViewController != null)
            WebViewWidget(controller: webViewController!),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
