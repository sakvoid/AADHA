class InviteLink {
  const InviteLink({required this.inviteId, required this.secret});

  final String inviteId;
  final String secret;
}

/// Parses a hosted invite without putting the secret in query parameters or
/// widget state. Callers should pass the returned values directly to the join
/// repository only after showing the separate preview response.
InviteLink? parseInviteLink(String raw, {required String expectedHost}) {
  final uri = Uri.tryParse(raw);
  if (uri == null || uri.scheme != 'https' || uri.host != expectedHost) {
    return null;
  }
  final segments = uri.pathSegments;
  if (segments.length != 2 || segments.first != 'join') return null;
  if (segments[1].isEmpty || uri.fragment.isEmpty) return null;
  return InviteLink(inviteId: segments[1], secret: uri.fragment);
}
