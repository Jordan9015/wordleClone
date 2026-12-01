import 'definition.dart';
import 'package:http/http.dart';
import 'dart:convert';
import 'package:flutter/material.dart';

class DefinitionModel {
  Future<DictionaryResponse> getDictionaryDefinition(String word) async {
    final url = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$word');
    final response = await get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonResponse = jsonDecode(response.body);
      if (jsonResponse.isNotEmpty) {
        return DictionaryResponse.fromJson(jsonResponse[0]);
      } else {
        throw Exception('No definitions found for the word: $word');
      }
    } else {
      throw Exception('Failed to load definition for the word: $word');
    }
  }
}

class DefinitionViewModel extends ChangeNotifier {
  final DefinitionModel _definitionModel = DefinitionModel();
  DictionaryResponse? _dictionaryResponse;
  bool _isLoading = false;
  String? _errorMessage;

  DictionaryResponse? get dictionaryResponse => _dictionaryResponse;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDefinition(String word) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dictionaryResponse = await _definitionModel.getDictionaryDefinition(word);

    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  bool wordExists() {
    return _dictionaryResponse != null && _dictionaryResponse!.meanings.isNotEmpty;
  }
  StringBuffer buildDefinitionString(){
    StringBuffer definitionString = StringBuffer();
    if (_dictionaryResponse == null){
      return StringBuffer("No definition found.");
    }

    for (Meaning meaning in _dictionaryResponse!.meanings) {
      definitionString.writeln("DEFINITION: ");
      definitionString.writeln("// ${meaning.partOfSpeech}//");

      int definitionCount = 1;
      for (Definition def in meaning.definitions) {
        definitionString.writeln("\t$definitionCount. ${def.definition}");
        definitionCount++;

      }
      definitionString.writeln("");

    } 
    return definitionString;
  }
}