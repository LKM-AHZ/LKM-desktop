import 'package:flutter_test/flutter_test.dart';
import 'package:island/chat/models/redirect_data.dart';

void main() {
  test('a built history redirect parses into the card model', () {
    final payload = buildHistorySegmentRedirect(
      sourceRoomId: 'grp1',
      sourceRoom: {'id': 'grp1', 'name': 'Source room'},
      redirectedBy: {
        'id': 'usr1',
        'nick': 'Alice',
        'account': {'id': 'usr1', 'nick': 'Alice'},
      },
      redirectedToRoom: {'id': 'grp2', 'name': 'Destination'},
      messages: [
        {
          'id': 'grp1:1',
          'sender_id': 'usr2',
          'content': 'hello',
          'type': 'text',
          'created_at': 1000,
        },
        {
          'id': 'grp1:2',
          'sender_id': 'usr2',
          'content': 'world',
          'type': 'text',
          'created_at': 2000,
        },
      ],
      senderMap: {
        'usr2': {
          'id': 'usr2',
          'account': {'id': 'usr2', 'nick': 'Bob'},
        },
      },
    );

    final data = SnRedirectData.fromJson(payload);
    expect(data.version, 2);
    expect(data.sourceRoomName, 'Source room');
    expect(data.messageCount, 2);
    expect(data.historyMessageContent(0), 'hello');
    expect(data.historyMessageSenderName(1), 'Bob');
    expect(data.redirectedByName, 'Alice');
  });
}
