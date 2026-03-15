import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class Api {
final box = GetStorage();
  // GET request
  Future<dynamic> get({required String Url, String? token}) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };
    if (token != null) {
      headers["Authorization"] = "Bearer $token";
    }
    String? cookie = box.read("cookie");
    if (cookie != null) {
      headers['Cookie'] = cookie;
    }

    final response = await http.get(Uri.parse(Url), headers: headers);
    if (response.headers['set-cookie'] != null) {
      await box.write("cookie", response.headers['set-cookie']);
    }

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("There is a problem with ${response.statusCode}");
    }
  }

  // POST request
  Future<http.Response> post({
    required String url,
    required dynamic body,
    String? token,
    bool useJson = true, 
  }) async {
    Map<String, String> headers = {
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    String? cookie = box.read("cookie");
    if (cookie != null) {
      headers['Cookie'] = cookie;
    }

    dynamic finalBody;
    if (useJson) {
      headers['Content-Type'] = 'application/json';
      finalBody = jsonEncode(body);
    } else {
      headers['Content-Type'] = 'application/x-www-form-urlencoded';
      finalBody = body.map((key, value) => MapEntry(key, value.toString()));
    }

    final response = await http.post(
      Uri.parse(url),
      body: finalBody,
      headers: headers,
    );
    if (response.headers['set-cookie'] != null) {
      await box.write("cookie", response.headers['set-cookie']);
    }

    return response;
  }
  // PUT request 
  Future<dynamic> put({
    required String url,
    required dynamic body,
    @required String? token,
  }) async {
    Map<String, String> headers = {
      'Content-Type': 'application/x-www-form-urlencoded',
    };
    if (token != null) {
      headers["Authorization"] = "Bearer $token";
    }

    final response = await http.put(
      Uri.parse(url),
      body: body,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("There is a problem with status code ${response.statusCode} with body: ${response.body}");
    }
  }

  Future<http.Response> postMultipart({
  required String url,
  required Map<String, dynamic> body,
  required String token,
  required String fileKey,
  required File file,
}) async {
  var uri = Uri.parse(url);
  var request = http.MultipartRequest('POST', uri);

  request.headers['Authorization'] = 'Bearer $token';
  request.headers['Accept'] = 'application/json';

  body.forEach((key, value) {
    request.fields[key] = value.toString();
  });

  var multipartFile = await http.MultipartFile.fromPath(fileKey, file.path);
  request.files.add(multipartFile);

  var streamedResponse = await request.send();
  var response = await http.Response.fromStream(streamedResponse);

  return response;
}
}