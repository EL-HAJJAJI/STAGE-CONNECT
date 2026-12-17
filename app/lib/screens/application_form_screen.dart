import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/application.dart';
import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common/common_widgets.dart';

class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({
    super.key,
    this.initialOfferId,
    this.applicationId,
  });

  final String? initialOfferId;
  final String? applicationId;

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String? _offerId;
  DateTime? _followUpDate;
  DateTime? _interviewDate;
  DateTime? _originalFollowUpDate;
  DateTime? _originalInterviewDate;
  late DateTime _submissionDate;
  bool _initialized = false;

  bool get _isEditing => widget.applicationId != null;

  @override
  void initState() {
    super.initState();
    _offerId = widget.initialOfferId;
    _submissionDate = _day(DateTime.now());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized || widget.applicationId == null) return;
    final state = context.read<AppState>();
    InternshipApplication? application;
    for (final item in state.applications) {
      if (item.id == widget.applicationId) {
        application = item;
        break;
      }
    }
    if (application != null) {
      _offerId = application.offerId;
      _notesController.text = application.notes;
      _followUpDate = application.followUpDate;
      _interviewDate = application.interviewDate;
      _originalFollowUpDate = application.followUpDate;
      _originalInterviewDate = application.interviewDate;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final offer = _offerId == null ? null : state.offerById(_offerId!);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Modifier la candidature' : 'Nouvelle candidature',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            if (!_isEditing)
              DropdownButtonFormField<String>(
                initialValue: _offerId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Offre sélectionnée',
                  prefixIcon: Icon(Icons.work_outline_rounded),
                ),
                items: state.offers
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text(
                          '${item.company} · ${item.title}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                validator: (value) {
                  if (value == null || state.offerById(value) == null) {
                    return 'Sélectionnez une offre existante.';
                  }
                  return null;
                },
                onChanged: (value) => setState(() => _offerId = value),
              )
            else if (offer != null) ...[
              const SectionHeading(title: 'Offre'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.work_outline_rounded),
                  title: Text(offer.title),
                  subtitle: Text(offer.company),
                ),
              ),
            ],
            if (offer != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${offer.company} · ${offer.location} · ${offer.durationMonths} mois',
                        style: const TextStyle(color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_isEditing)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Date de candidature'),
                  subtitle: Text(_formatDate(_submissionDate)),
                ),
              )
            else ...[
              const SectionHeading(title: 'Date d’envoi'),
              _DateField(
                label: 'Date de candidature',
                value: _submissionDate,
                canClear: false,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _submissionDate = _day(value));
                  }
                },
                validator: (value) {
                  if (value == null) return 'Choisissez une date d’envoi.';
                  if (_day(value).isAfter(_day(DateTime.now()))) {
                    return 'La date d’envoi ne peut pas être dans le futur.';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 20),
            const SectionHeading(title: 'Informations complémentaires'),
            TextFormField(
              controller: _notesController,
              minLines: 4,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes personnelles (facultatif)',
                hintText: 'Suivi, préparation ou informations utiles…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            _DateField(
              label: 'Rappel de suivi (facultatif)',
              value: _followUpDate,
              onChanged: (value) => setState(() => _followUpDate = value),
              validator: (value) {
                if (value != null &&
                    value.isBefore(_day(DateTime.now())) &&
                    value != _originalFollowUpDate) {
                  return 'La date de rappel ne peut pas être passée.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _DateField(
              label: 'Date d’entretien (facultatif)',
              value: _interviewDate,
              onChanged: (value) => setState(() => _interviewDate = value),
              validator: (value) {
                if (value != null &&
                    offer != null &&
                    value != _originalInterviewDate &&
                    value.isBefore(
                      DateTime(
                        DateTime.now().year,
                        DateTime.now().month,
                        DateTime.now().day,
                      ),
                    )) {
                  return 'Vérifiez la date de l’entretien.';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _save(context, state),
              icon: Icon(_isEditing ? Icons.save_outlined : Icons.send_rounded),
              label: Text(
                _isEditing
                    ? 'Enregistrer les modifications'
                    : 'Créer la candidature',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _save(BuildContext context, AppState state) {
    if (!_formKey.currentState!.validate()) return;
    if (_offerId == null) return;
    final error = _isEditing
        ? state.editApplication(
            widget.applicationId!,
            notes: _notesController.text,
            followUpDate: _followUpDate,
            interviewDate: _interviewDate,
            clearFollowUpDate: _followUpDate == null,
            clearInterviewDate: _interviewDate == null,
          )
        : state.createApplication(
            offerId: _offerId!,
            notes: _notesController.text,
            submittedAt: _submissionDate,
            followUpDate: _followUpDate,
            interviewDate: _interviewDate,
          );
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing ? 'Candidature mise à jour' : 'Candidature créée',
        ),
      ),
    );
  }

  DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

  String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.validator,
    this.canClear = true,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final FormFieldValidator<DateTime> validator;
  final bool canClear;

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: value,
      validator: validator,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: () async {
              final now = DateTime.now();
              final selected = await showDatePicker(
                context: context,
                initialDate: value ?? now,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (selected != null) {
                field.didChange(selected);
                onChanged(selected);
              }
            },
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              value == null ? label : '$label : ${_date(value!)}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (value != null && canClear)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  field.didChange(null);
                  onChanged(null);
                },
                child: const Text('Effacer la date'),
              ),
            ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(
                field.errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _date(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}
