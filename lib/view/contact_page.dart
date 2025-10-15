import 'dart:io';
import 'package:agenda_de_contatos/database/helper/contact_helper.dart';
import 'package:agenda_de_contatos/database/model/contact_model.dart';
import 'package:agenda_de_contatos/service/invertexto_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class ContactPage extends StatefulWidget {
  final Contact? contact;
  const ContactPage({Key? key, this.contact}) : super(key: key);

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  Contact? _editContact;
  bool _userEdited = false;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _imgController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final ContactHelper _helper = ContactHelper();
  final phoneMask = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {"#": RegExp(r'[0-9]')},
  );

  final InvertextoService _emailValidatorService = InvertextoService();
  bool _isLoading = false;
  String? _emailErrorText;
  String? _phoneErrorText;

  @override
  void initState() {
    super.initState();
    if (widget.contact == null) {
      _editContact = Contact(name: "", email: "", phone: "", img: "");
    } else {
      _editContact = widget.contact;
      _nameController.text = _editContact?.name ?? "";
      _emailController.text = _editContact?.email ?? "";
      _phoneController.text = _editContact?.phone ?? "";
      _imgController.text = _editContact?.img ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(_editContact?.name ?? "Novo Contato"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _saveContact,
        backgroundColor: _isLoading ? Colors.grey : Colors.blue,
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.save),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: <Widget>[
            GestureDetector(
              onTap: () => _selectImage(),
              child: Container(
                width: 140.0,
                height: 140.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image:
                        _editContact?.img != null &&
                            _editContact!.img!.isNotEmpty
                        ? FileImage(File(_editContact!.img!))
                        : const AssetImage("assets/imgs/avatar2.jpg")
                              as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nome"),
              onChanged: (text) {
                _userEdited = true;
                setState(() {
                  _editContact?.name = text;
                });
              },
            ),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: "Email",
                errorText: _emailErrorText,
              ),
              onChanged: (text) {
                _userEdited = true;
                _editContact?.email = text;
              },
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: "Telefone",
                errorText: _phoneErrorText,
              ),
              onChanged: (text) {
                _userEdited = true;
                _editContact?.phone = text;
              },
              keyboardType: TextInputType.phone,
              inputFormatters: [phoneMask],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _editContact?.img = image.path;
      });
    }
  }

  Future<void> _saveContact() async {
    if (_editContact?.name == null || _editContact!.name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("O campo Nome é Obrigatório")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _emailErrorText = null;
      _phoneErrorText = null;
    });

    final phoneText = _phoneController.text;
    if (phoneText.isNotEmpty) {
      final unmaskedText = phoneMask.getUnmaskedText();
      if (unmaskedText.length < 10) {
        setState(() {
          _phoneErrorText = "Número de telefone incompleto.";
          _isLoading = false;
        });
        return;
      }
    }

    final email = _emailController.text;
    if (email.isNotEmpty) {
      try {
        final result = await _emailValidatorService.validadorEmail(email);

        final bool isFormatValid = result['valid_format'] ?? false;
        final bool isMxValid = result['valid_mx'] ?? false;
        final bool isEmailValid = isFormatValid && isMxValid;

        if (!isEmailValid) {
          setState(() {
            _emailErrorText = "E-mail inválido";
            _isLoading = false;
          });
          return;
        }
      } catch (e) {
        setState(() {
          _emailErrorText = e.toString().replaceAll("Exception: ", "");
          _isLoading = false;
        });
        return;
      }
    }

    if (_editContact?.img == "") {
      _editContact?.img = null;
    }

    if (_editContact?.id != null) {
      await _helper.updateContact(_editContact!);
    } else {
      await _helper.saveContact(_editContact!);
    }

    setState(() {
      _isLoading = false;
    });

    if (mounted) Navigator.pop(context, _editContact);
  }
}
