import '../AppUtils/app_export_file.dart';

class IncomingCallPage extends StatelessWidget {
  final String callerName;
  final String? callerAvatar;
  final String roomName;
  final bool isVideoCall;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const IncomingCallPage({
    super.key,
    required this.callerName,
    this.callerAvatar,
    required this.roomName,
    this.isVideoCall = true,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            // Caller avatar
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey[800],
              backgroundImage: callerAvatar != null && callerAvatar!.isNotEmpty
                  ? NetworkImage(callerAvatar!)
                  : null,
              child: callerAvatar == null || callerAvatar!.isEmpty
                  ? Text(
                      callerName.isNotEmpty ? callerName[0].toUpperCase() : "?",
                      style: const TextStyle(
                        fontSize: 48,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 24),
            // Caller name
            Text(
              callerName,
              style: const TextStyle(
                fontSize: 28,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isVideoCall ? "Incoming video call..." : "Incoming voice call...",
              style: TextStyle(fontSize: 16, color: Colors.grey[400]),
            ),
            const Spacer(flex: 3),
            // Accept / Decline buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Decline
                  Column(
                    children: [
                      GestureDetector(
                        onTap: onDecline,
                        child: const CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.red,
                          child: Icon(Icons.call_end, color: Colors.white, size: 32),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Decline",
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                  // Accept
                  Column(
                    children: [
                      GestureDetector(
                        onTap: onAccept,
                        child: const CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.green,
                          child: Icon(Icons.call, color: Colors.white, size: 32),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Accept",
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
