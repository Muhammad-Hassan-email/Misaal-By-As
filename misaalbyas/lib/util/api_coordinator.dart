// import 'dart:async';
// import 'dart:collection';

// class ApiCoordinator {
//   static ApiCoordinator? _instance;
//   static ApiCoordinator get instance => _instance ??= ApiCoordinator._internal();
  
//   DateTime? _lastRequestTime;
//   static const Duration _minRequestInterval = Duration(seconds: 1);
  
//   // Queue for API requests
//   final Queue<_ApiRequest> _requestQueue = Queue();
//   bool _isProcessingQueue = false;

//   ApiCoordinator._internal();

//   /// Execute an API request with rate limiting
//   Future<T> executeRequest<T>(Future<T> Function() request, {String? requestName}) async {
//     final completer = Completer<T>();
//     final apiRequest = _ApiRequest(
//       request: request,
//       completer: completer,
//       name: requestName ?? 'Unknown',
//     );
    
//     _requestQueue.add(apiRequest);
//     _processQueue();
    
//     return completer.future;
//   }

//   void _processQueue() async {
//     if (_isProcessingQueue || _requestQueue.isEmpty) return;
    
//     _isProcessingQueue = true;
    
//     while (_requestQueue.isNotEmpty) {
//       // Rate limiting
//       if (_lastRequestTime != null) {
//         final timeSinceLastRequest = DateTime.now().difference(_lastRequestTime!);
//         if (timeSinceLastRequest < _minRequestInterval) {
//           final waitTime = _minRequestInterval - timeSinceLastRequest;
//           print("API Coordinator: Waiting ${waitTime.inMilliseconds}ms before next request");
//           await Future.delayed(waitTime);
//         }
//       }
      
//       final apiRequest = _requestQueue.removeFirst();
//       _lastRequestTime = DateTime.now();
      
//       print("API Coordinator: Executing request: ${apiRequest.name}");
      
//       try {
//         final result = await apiRequest.request();
//         apiRequest.completer.complete(result);
//         print("API Coordinator: Request completed successfully: ${apiRequest.name}");
//       } catch (e) {
//         print("API Coordinator: Request failed: ${apiRequest.name} - $e");
//         apiRequest.completer.completeError(e);
//       }
//     }
    
//     _isProcessingQueue = false;
//   }

//   /// Get current queue status
//   int get queueLength => _requestQueue.length;
//   bool get isProcessing => _isProcessingQueue;
  
//   /// Clear the queue (useful for testing)
//   void clearQueue() {
//     while (_requestQueue.isNotEmpty) {
//       final request = _requestQueue.removeFirst();
//       request.completer.completeError('Queue cleared');
//     }
//   }
// }

// class _ApiRequest<T> {
//   final Future<T> Function() request;
//   final Completer<T> completer;
//   final String name;

//   _ApiRequest({
//     required this.request,
//     required this.completer,
//     required this.name,
//   });
// } 