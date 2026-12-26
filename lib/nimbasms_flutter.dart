library nimbasms_flutter;

import 'dart:convert';
import 'package:http/http.dart' as http;

/// Returns the headers that identify the signed-in user on your own server.
typedef HeadersProvider = Future<Map<String, String>> Function();

class NimbaSMS {
	final String serviceId;
	final String secret;
	final String apiKey;
	static const String baseUrl = 'https://api.nimbasms.com/v1';
	final String _endpoint;
	final HeadersProvider? _serverHeaders;

	/// Calls Nimba SMS directly with the credentials of your account.
	///
	/// Anyone can extract them from a published app. Use it only for programs
	/// that you run yourself, and [NimbaSMS.viaServer] in every other case.
	NimbaSMS({required this.serviceId, required this.secret})
		: apiKey = base64Encode(utf8.encode('$serviceId:$secret')),
		  _endpoint = baseUrl,
		  _serverHeaders = null;

	/// Calls your own server, which holds the credentials and forwards the
	/// requests that it allows to Nimba SMS.
	NimbaSMS.viaServer({required String url, HeadersProvider? headers})
		: serviceId = '',
		  secret = '',
		  apiKey = '',
		  _endpoint = url.replaceFirst(RegExp(r'/+$'), ''),
		  _serverHeaders = headers ?? _noHeaders;

	static Future<Map<String, String>> _noHeaders() async => {};

	Future<Map<String, String>> _headers({bool json = false}) async {
		final serverHeaders = _serverHeaders;
		return {
			if (json) 'Content-Type': 'application/json',
			if (serverHeaders == null)
				'Authorization': 'Basic $apiKey'
			else
				...await serverHeaders(),
		};
	}

	static String _pathSegment(String id) {
		if (id.isEmpty || id == '.' || id == '..') {
			throw ArgumentError.value(id, 'id', 'Invalid identifier');
		}
		return Uri.encodeComponent(id);
	}

	/// Sends an SMS using the Nimba SMS API.
	Future<Map<String, dynamic>> send({
		required String senderName,
		required List<String> recipients,
		required String message,
	}) async {

		final url = Uri.parse('$_endpoint/messages');
		final headers = await _headers(json: true);
		final body = jsonEncode({
			'sender_name': senderName,
			'to': recipients,
			'message': message,
		});

		final response = await http.post(
			url,
			headers: headers,
			body: body,
		);

		if (response.statusCode == 201) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to send SMS: ${response.body}');
		}
	}

	/// Retrieves all messages via the Nimba SMS API.
	Future<List<dynamic>> getMessages() async {
		final url = Uri.parse('$_endpoint/messages');
		final headers = await _headers();

		final response = await http.get(
			url,
			headers: headers,
		);

		if (response.statusCode == 200) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to retrieve messages: ${response.body}');
		}
	}

	/// Retrieves details of a specific message via the Nimba SMS API.
	Future<Map<String, dynamic>> getMessageById(String messageId) async {
		final url = Uri.parse('$_endpoint/messages/${_pathSegment(messageId)}');
		final headers = await _headers();

		final response = await http.get(
			url,
			headers: headers,
		);

		if (response.statusCode == 200) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to retrieve message details: ${response.body}');
		}
	}

	/// Retrieves account details via the Nimba SMS API.
	Future<Map<String, dynamic>> getAccountDetails() async {
		final url = Uri.parse('$_endpoint/accounts');
		final headers = await _headers();

		final response = await http.get(
			url,
			headers: headers,
		);

		if (response.statusCode == 200) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to retrieve account details: ${response.body}');
		}
	}

	/// Retrieves the list of contacts via the Nimba SMS API.
	Future<List<dynamic>> getContacts() async {
		final url = Uri.parse('$_endpoint/contacts');
		final headers = await _headers();

		final response = await http.get(
			url,
			headers: headers,
		);

		if (response.statusCode == 200) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to retrieve contacts: ${response.body}');
		}
	}

	/// Creates a new contact via the Nimba SMS API.
	Future<Map<String, dynamic>> createContact({
		required String name,
		required List<String> groups,
		required String numero,
	}) async {
		final url = Uri.parse('$_endpoint/contacts');
		final headers = await _headers(json: true);
		final body = jsonEncode({
			'name': name,
			'groups': groups,
			'numero': numero,
		});

		final response = await http.post(
			url,
			headers: headers,
			body: body,
		);

		if (response.statusCode == 201) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to create contact: ${response.body}');
		}
	}

	/// Retrieves the list of groups via the Nimba SMS API.
	Future<List<dynamic>> getGroups() async {
		final url = Uri.parse('$_endpoint/groups');
		final headers = await _headers();

		final response = await http.get(
			url,
			headers: headers,
		);

		if (response.statusCode == 200) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to retrieve groups: ${response.body}');
		}
	}

	/// Creates a verification via the Nimba SMS API.
	Future<Map<String, dynamic>> createVerification({
		required String to,
	}) async {
		final url = Uri.parse('$_endpoint/verifications');
		final headers = await _headers(json: true);
		final body = jsonEncode({
			'to': to,
		});

		final response = await http.post(
			url,
			headers: headers,
			body: body,
		);

		if (response.statusCode == 201) {
			return jsonDecode(response.body);
		} else {
			throw Exception('Failed to create verification: ${response.body}');
		}
	}
}
