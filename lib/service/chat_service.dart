import 'package:socket_io_client/socket_io_client.dart' as IO;

class ChatService {
  late IO.Socket socket;

  void initSocket(int userId) {
    socket = IO.io('http://localhost:5000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.connect();

    socket.onConnect((_) {
      print('Socket connected');
      
      // Emit user identification with userId
      socket.emit('identify', {'userId': userId});
    });

    socket.onDisconnect((_) {
      print('Socket disconnected');
    });
  }

  void sendMessage(int chatId, String text) {
    socket.emit('send_message', {
      'chatId': chatId,
      'text': text,
    });
  }

  void onNewMessage(Function(dynamic) callback) {
    socket.on('new_message', (data) {
      callback(data);
    });
  }

  void dispose() {
    socket.disconnect();
  }
}
