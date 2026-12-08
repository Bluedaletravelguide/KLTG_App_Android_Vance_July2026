/// An answer from the `appTravelBuddyAI` action.
class TravelBuddyReply {
  const TravelBuddyReply({required this.answer, this.quickReplies = const []});

  final String answer;
  final List<String> quickReplies;
}

/// One message of chat history sent along with a Travel Buddy question.
class TravelBuddyMessage {
  const TravelBuddyMessage.user(this.text) : role = 'user';
  const TravelBuddyMessage.bot(this.text) : role = 'bot';

  final String role;
  final String text;

  Map<String, String> toJson() => {'role': role, 'text': text};
}
