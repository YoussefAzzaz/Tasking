import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:axis/core/theme.dart';
import 'package:axis/core/widgets.dart';
import 'package:axis/core/l10n/app_localizations.dart';
import 'package:axis/data/task_repository.dart';
import 'package:axis/data/project_repository.dart';
import 'package:axis/data/tag_repository.dart';
import 'package:axis/ui/tasks/widgets/task_form_widgets.dart';
import 'package:axis/ui/tasks/widgets/project_selector_field.dart';
import 'package:axis/ui/tasks/widgets/tag_selector_field.dart';
import 'package:axis/ui/tasks/widgets/task_duration_picker_sheet.dart';
import 'package:axis/ui/tasks/widgets/task_time_picker_sheet.dart';
import 'package:axis/ui/tasks/widgets/task_priority_selector.dart';
import 'package:axis/ui/tasks/widgets/task_description_editor.dart';
import 'package:axis/ui/tasks/widgets/task_date_picker_row.dart';
import 'package:axis/ui/tasks/widgets/task_recurrence_selector.dart';
import 'package:axis/ui/tasks/services/task_form_service.dart';
import 'package:axis/ui/tasks/widgets/share_task_sheet.dart';
import 'package:axis/ui/tasks/widgets/task_collision_dialog.dart';
import 'package:axis/domain/calendar_scheduler.dart';
import 'package:axis/domain/recurrence_engine.dart';

export 'package:axis/ui/tasks/widgets/task_form_widgets.dart';
export 'package:axis/ui/tasks/widgets/project_selector_field.dart';
export 'package:axis/ui/tasks/widgets/tag_selector_field.dart';
export 'package:axis/ui/tasks/widgets/task_duration_picker_sheet.dart';
export 'package:axis/ui/tasks/widgets/task_time_picker_sheet.dart';
export 'package:axis/ui/tasks/widgets/task_priority_selector.dart';
export 'package:axis/ui/tasks/widgets/task_description_editor.dart';
export 'package:axis/ui/tasks/widgets/task_date_picker_row.dart';
export 'package:axis/ui/tasks/widgets/task_recurrence_selector.dart';
export 'package:axis/ui/tasks/services/task_form_service.dart';

/// Modal bottom sheet for structured manual task creation and editing
class CreateTaskSheet extends StatefulWidget {
  const CreateTaskSheet({
    super.key,
    required this.onTaskCreated,
    this.initialProject,
    this.initialDate,
    this.initialTime,
    this.taskToEdit,
    this.onTaskUpdated,
    this.isDesktop = false,
  });

  final VoidCallback onTaskCreated;
  final String? initialProject;
  final DateTime? initialDate;
  final String? initialTime;
  final Task? taskToEdit;
  final ValueChanged<Task>? onTaskUpdated;
  final bool isDesktop;

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _projectController = TextEditingController();
  final _tagInputController = TextEditingController();

  final _titleFocusNode = FocusNode();
  final _descFocusNode = FocusNode();
  final _projectFocusNode = FocusNode();
  final _tagFocusNode = FocusNode();

  bool _showProjectDropdown = false;
  bool _showTagDropdown = false;
  bool _previewDescMode = false;
  bool _isDescExpanded = false;

  int? _priority = 1; // Default to P1
  String? _selectedProject;
  final Set<String> _selectedTags = {};
  DateTime? _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;
  int _estimateMin = 15;
  TaskRepeatMode _repeatMode = TaskRepeatMode.once;
  bool _isRepeatExpanded = false;
  Set<int> _weeklyDays = {};
  DateTime? _recurrenceEndDate;
  String? _otherRecurrenceRule;
  bool _saving = false;
  String? _errorText;

  List<Project> _existingProjects = [];
  List<String> _existingTags = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusManager.instance.primaryFocus?.unfocus();
    });
    final now = DateTime.now();
    _selectedDate = widget.initialDate ?? now;
    final isToday = _selectedDate!.year == now.year &&
        _selectedDate!.month == now.month &&
        _selectedDate!.day == now.day;

    if (widget.taskToEdit != null) {
      final t = widget.taskToEdit!;
      _titleController.text = t.title;
      _descController.text = t.notes ?? '';
      if ((t.notes ?? '').trim().isNotEmpty) {
        _isDescExpanded = true;
      }
      _priority = t.priority ?? 1;
      _selectedProject = t.projectId;
      if (t.projectId != null) {
        _projectController.text = t.projectId!;
      }
      if (t.tags != null && t.tags!.isNotEmpty) {
        for (final tag in t.tags!.split(',')) {
          final clean = tag.trim().replaceAll('@', '');
          if (clean.isNotEmpty) _selectedTags.add(clean);
        }
      }
      _selectedDate = t.dueDate != null
          ? DateTime.tryParse(t.dueDate!)
          : null;
      if (t.dueTime != null && t.dueTime!.isNotEmpty) {
        final parsed = CalendarScheduler.parseTimeToMinutes(t.dueTime);
        if (parsed != null) {
          _selectedTime = TimeOfDay(hour: parsed ~/ 60, minute: parsed % 60);
        }
      }
      _estimateMin = (t.estimateMin != null && t.estimateMin! > 0)
          ? t.estimateMin!
          : 15;
      if (t.recurrenceRule != null && t.recurrenceRule!.trim().isNotEmpty) {
        _isRepeatExpanded = true;
        if (RecurrenceEngine.isWeeklyRule(t.recurrenceRule)) {
          _repeatMode = TaskRepeatMode.weekly;
          _weeklyDays = RecurrenceEngine.parseWeeklyDays(
            t.recurrenceRule,
            fallbackDate: _selectedDate ?? now,
          );
          _recurrenceEndDate = RecurrenceEngine.parseUntilDate(t.recurrenceRule);
        } else if (RecurrenceEngine.isDailyRule(t.recurrenceRule)) {
          _repeatMode = TaskRepeatMode.daily;
          _recurrenceEndDate = RecurrenceEngine.parseUntilDate(t.recurrenceRule);
        } else {
          _otherRecurrenceRule = t.recurrenceRule!.trim();
        }
      }
    } else if (widget.initialProject != null &&
        widget.initialProject!.trim().isNotEmpty) {
      _selectedProject = widget.initialProject!.trim();
      _projectController.text = widget.initialProject!.trim();
      if (widget.initialTime != null && widget.initialTime!.isNotEmpty) {
        final parsed = CalendarScheduler.parseTimeToMinutes(widget.initialTime);
        if (parsed != null) {
          _selectedTime = TimeOfDay(hour: parsed ~/ 60, minute: parsed % 60);
        }
      } else if (isToday) {
        final defMin = CalendarScheduler.defaultTodayTaskStartMinute(now);
        _selectedTime = TimeOfDay(hour: defMin ~/ 60, minute: defMin % 60);
      }
    } else {
      if (widget.initialTime != null && widget.initialTime!.isNotEmpty) {
        final parsed = CalendarScheduler.parseTimeToMinutes(widget.initialTime);
        if (parsed != null) {
          _selectedTime = TimeOfDay(hour: parsed ~/ 60, minute: parsed % 60);
        }
      } else if (isToday) {
        final defMin = CalendarScheduler.defaultTodayTaskStartMinute(now);
        _selectedTime = TimeOfDay(hour: defMin ~/ 60, minute: defMin % 60);
      }
    }
    _loadExistingData();

    _descFocusNode.addListener(() {
      if (_descFocusNode.hasFocus) {
        if (!_isDescExpanded) {
          setState(() {
            _isDescExpanded = true;
          });
        }
        if (_showProjectDropdown || _showTagDropdown) {
          setState(() {
            _showProjectDropdown = false;
            _showTagDropdown = false;
          });
        }
      }
    });

    _projectFocusNode.addListener(() {
      if (_projectFocusNode.hasFocus) {
        setState(() {
          _showProjectDropdown = true;
          _showTagDropdown = false;
        });
      }
    });

    _tagFocusNode.addListener(() {
      if (_tagFocusNode.hasFocus) {
        setState(() {
          _showTagDropdown = true;
          _showProjectDropdown = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _projectController.dispose();
    _tagInputController.dispose();
    _titleFocusNode.dispose();
    _descFocusNode.dispose();
    _projectFocusNode.dispose();
    _tagFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadExistingData() async {
    try {
      final projects = await ProjectRepository().getProjects();
      final tags = await TagRepository().getTags();
      if (mounted) {
        setState(() {
          _existingProjects = projects;
          _existingTags = tags;
        });
      }
    } catch (_) {}
  }

  void _addTagByName(String rawTag) {
    final raw = rawTag.trim().replaceAll('@', '');
    if (raw.isEmpty) return;
    final existingMatch = _existingTags
        .where((t) => t.toLowerCase() == raw.toLowerCase())
        .firstOrNull;
    final resolved = existingMatch ?? raw;
    setState(() {
      _selectedTags.add(resolved);
      if (!_existingTags.contains(resolved)) {
        _existingTags.add(resolved);
        _existingTags.sort();
      }
    });
  }

  void _addCurrentTag() {
    final raw = _tagInputController.text.trim().replaceAll('@', '');
    if (raw.isNotEmpty) {
      _addTagByName(raw);
      _tagInputController.clear();
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: AxisTheme.dark.copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AxisColors.primary,
              onPrimary: AxisColors.textHigh,
              surface: AxisColors.surfaceHigh,
              onSurface: AxisColors.textHigh,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        if (_recurrenceEndDate != null) {
          final pickedDay = DateTime(picked.year, picked.month, picked.day);
          final endDay = DateTime(
            _recurrenceEndDate!.year,
            _recurrenceEndDate!.month,
            _recurrenceEndDate!.day,
          );
          if (pickedDay.isAfter(endDay)) {
            _recurrenceEndDate = null;
          }
        }
        if (_repeatMode == TaskRepeatMode.weekly && _weeklyDays.isEmpty) {
          _weeklyDays = {picked.weekday};
        }
      });
    }
  }

  Future<void> _pickRecurrenceEndDate() async {
    final now = DateTime.now();
    final startBase = _selectedDate ?? now;
    final firstDate = DateTime(startBase.year, startBase.month, startBase.day);
    final initial = (_recurrenceEndDate != null &&
            !_recurrenceEndDate!.isBefore(firstDate))
        ? _recurrenceEndDate!
        : firstDate.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: AxisTheme.dark.copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AxisColors.primary,
              onPrimary: AxisColors.textHigh,
              surface: AxisColors.surfaceHigh,
              onSurface: AxisColors.textHigh,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _recurrenceEndDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickDuration() async {
    await TaskDurationPickerSheet.show(
      context: context,
      initialEstimateMin: _estimateMin,
      onApplied: (val) =>
          setState(() => _estimateMin = (val > 0) ? val : 15),
      onCleared: () => setState(() => _estimateMin = 15),
    );
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final initial = _selectedTime ??
        TimeOfDay(
          hour: CalendarScheduler.defaultTodayTaskStartMinute(now) ~/ 60,
          minute: CalendarScheduler.defaultTodayTaskStartMinute(now) % 60,
        );
    await TaskTimePickerSheet.show(
      context: context,
      initialTime: initial,
      isDesktop: widget.isDesktop,
      onApplied: (picked) {
        setState(() {
          _selectedTime = picked;
          _selectedDate ??= DateTime.now();
        });
      },
      onCleared: () {
        setState(() => _selectedTime = null);
      },
    );
  }

  void _handleRepeatModeChanged(TaskRepeatMode mode) {
    final now = DateTime.now();
    setState(() {
      _repeatMode = mode;
      if (mode == TaskRepeatMode.once) {
        _recurrenceEndDate = null;
      } else if (mode == TaskRepeatMode.daily) {
        _otherRecurrenceRule = null;
        _selectedDate ??= DateTime(now.year, now.month, now.day);
        _selectedTime ??= const TimeOfDay(hour: 8, minute: 30);
      } else if (mode == TaskRepeatMode.weekly) {
        _otherRecurrenceRule = null;
        final baseDate = _selectedDate ?? now;
        if (_weeklyDays.isEmpty) {
          _weeklyDays = {baseDate.weekday};
        }
        _selectedDate = RecurrenceEngine.nextMatchingWeekdayDate(
          baseDate,
          _weeklyDays,
        );
        _selectedTime ??= const TimeOfDay(hour: 8, minute: 30);
      }
    });
  }

  void _handleToggleWeekday(int weekday) {
    final now = DateTime.now();
    setState(() {
      final next = Set<int>.from(_weeklyDays);
      if (next.contains(weekday)) {
        if (next.length > 1) {
          next.remove(weekday);
        }
      } else {
        next.add(weekday);
      }
      _weeklyDays = next;
      final baseDate = _selectedDate ?? now;
      if (!_weeklyDays.contains(baseDate.weekday)) {
        _selectedDate =
            RecurrenceEngine.nextMatchingWeekdayDate(baseDate, _weeklyDays);
      }
    });
  }

  Future<void> _saveTask() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = context.isArabic ? 'يرجى إدخال اسم المهمة' : 'Please enter a task name');
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      final now = DateTime.now();
      DateTime? effectiveDate = _selectedDate;
      if (_repeatMode == TaskRepeatMode.weekly && _weeklyDays.isNotEmpty) {
        final anchorBase = effectiveDate ?? now;
        if (!_weeklyDays.contains(anchorBase.weekday)) {
          effectiveDate = RecurrenceEngine.nextMatchingWeekdayDate(
            anchorBase,
            _weeklyDays,
          );
        } else {
          effectiveDate = anchorBase;
        }
      } else if (_repeatMode == TaskRepeatMode.daily) {
        effectiveDate ??= DateTime(now.year, now.month, now.day);
      }

      if (_repeatMode != TaskRepeatMode.once &&
          effectiveDate != null &&
          _recurrenceEndDate != null) {
        final startDay = DateTime(
          effectiveDate.year,
          effectiveDate.month,
          effectiveDate.day,
        );
        final endDay = DateTime(
          _recurrenceEndDate!.year,
          _recurrenceEndDate!.month,
          _recurrenceEndDate!.day,
        );
        if (endDay.isBefore(startDay)) {
          setState(() {
            _saving = false;
            _errorText = context.isArabic
                ? 'يجب أن يكون تاريخ النهاية بعد تاريخ البداية أو مساوياً له'
                : 'End date must be on or after the start date';
          });
          return;
        }
      }

      final String? dueDateStr = effectiveDate != null
          ? DateFormat('yyyy-MM-dd').format(effectiveDate)
          : null;
      final todayStr = DateFormat('yyyy-MM-dd').format(now);
      final isToday = dueDateStr != null && dueDateStr == todayStr;

      String? dueTimeStr = (effectiveDate != null && _selectedTime != null)
          ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}'
          : null;

      if (dueTimeStr == null && isToday && widget.taskToEdit == null) {
        dueTimeStr = CalendarScheduler.defaultTodayTaskTimeString(now);
      }

      final String? recurrenceRule = switch (_repeatMode) {
        TaskRepeatMode.weekly => RecurrenceEngine.buildWeeklyRule(
            _weeklyDays,
            untilDate: _recurrenceEndDate,
          ),
        TaskRepeatMode.daily => RecurrenceEngine.buildDailyRule(
            untilDate: _recurrenceEndDate,
          ),
        TaskRepeatMode.once => _otherRecurrenceRule,
      };
      final bool clearRecurrence =
          _repeatMode == TaskRepeatMode.once && _otherRecurrenceRule == null;

      bool displaceConflicting = false;

      // When creating a new task (not editing) that has a scheduled date & time:
      // Strictly check collisions against other tasks ONLY (never habits or prayers).
      if (widget.taskToEdit == null && dueDateStr != null && dueTimeStr != null) {
        final startMin = CalendarScheduler.parseTimeToMinutes(dueTimeStr);
        if (startMin != null) {
          final allTasks = await TaskRepository().getTasks();
          final effectiveDuration = CalendarScheduler.sanitizeDuration(_estimateMin);

          final conflicting = CalendarScheduler.findConflictingTask(
            dateStr: dueDateStr,
            startMinute: startMin,
            durationMin: effectiveDuration,
            existingTasks: allTasks,
          );

          if (conflicting != null && mounted) {
            final nextSlotMin = CalendarScheduler.findNextAvailableMinute(
              dateStr: dueDateStr,
              searchFromMinute: startMin,
              durationMin: effectiveDuration,
              existingTasks: allTasks,
            );
            final nextSlotStr = CalendarScheduler.formatMinutes(nextSlotMin);

            if (!mounted) return;
            final choice = await TaskCollisionDialog.show(
              context: context,
              newTaskTitle: title,
              conflictingTaskTitle: conflicting.title,
              requestedTime: dueTimeStr,
              nextAvailableTime: nextSlotStr,
            );

            if (choice == null || choice == TaskCollisionChoice.cancel) {
              if (mounted) {
                setState(() => _saving = false);
              }
              return;
            } else if (choice == TaskCollisionChoice.moveNewTask) {
              dueTimeStr = nextSlotStr;
              displaceConflicting = false;
            } else if (choice == TaskCollisionChoice.moveExistingTask) {
              displaceConflicting = true;
            }
          }
        }
      }

      final savedTask = await TaskFormService().saveTask(
        taskToEdit: widget.taskToEdit,
        title: title,
        notes: _descController.text.trim(),
        priority: _priority,
        rawProject: _projectController.text.trim().isNotEmpty
            ? _projectController.text.trim()
            : _selectedProject,
        selectedTags: _selectedTags,
        additionalTag: _tagInputController.text,
        selectedDate: effectiveDate,
        estimateMin: _estimateMin,
        existingProjects: _existingProjects,
        dueTime: dueTimeStr,
        recurrenceRule: recurrenceRule,
        recurrenceMode: recurrenceRule != null
            ? (widget.taskToEdit?.recurrenceMode ?? 'fixed')
            : null,
        clearRecurrence: clearRecurrence,
        displaceConflicting: displaceConflicting,
      );

      if (mounted) {
        Navigator.pop(context);
        if (widget.taskToEdit != null) {
          widget.onTaskUpdated?.call(savedTask);
        }
        widget.onTaskCreated();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = context.isArabic ? 'فشل حفظ المهمة: $e' : 'Failed to save task: $e';
        });
      }
    }
  }

  Widget _buildTaskNameField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: context.isArabic ? 'اسم المهمة *' : 'TASK NAME *'),
        AutoDirectionScope(
          controller: _titleController,
          child: TextField(
            controller: _titleController,
            focusNode: _titleFocusNode,
            autofocus: false,
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AxisColors.textHigh,
                  fontWeight: FontWeight.w500,
                ),
            cursorColor: AxisColors.primary,
            decoration: InputDecoration(
              hintText: context.isArabic
                  ? 'مثال: تصميم واجهة المستخدم'
                  : 'e.g., Design user onboarding flow',
              hintStyle: const TextStyle(color: AxisColors.textDim),
              errorText: _errorText,
              filled: true,
              fillColor: AxisColors.surfaceHigh.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AxisColors.borderSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AxisColors.borderSubtle),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AxisColors.primary, width: 1.5),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityField(BuildContext context) {
    return TaskPrioritySelector(
      priority: _priority,
      onPriorityChanged: (p) => setState(() => _priority = p),
    );
  }

  String _repeatButtonLabel(BuildContext context) {
    final isAr = context.isArabic;
    if (_repeatMode == TaskRepeatMode.daily) {
      return isAr ? 'يومياً' : 'Daily';
    }
    if (_repeatMode == TaskRepeatMode.weekly) {
      if (_weeklyDays.isEmpty) return isAr ? 'أسبوعياً' : 'Weekly';
      final sorted = _weeklyDays.toList()..sort();
      final labels = sorted
          .map((d) => RecurrenceEngine.weekdayShortLabel(d, isArabic: isAr))
          .join(isAr ? '، ' : ', ');
      return isAr ? 'كل $labels' : labels;
    }
    if (_otherRecurrenceRule != null && _otherRecurrenceRule!.trim().isNotEmpty) {
      return RecurrenceEngine.formatHumanReadable(
        _otherRecurrenceRule,
        isArabic: isAr,
      );
    }
    return isAr ? 'مرة واحدة' : 'One-time';
  }

  Widget _buildDatePickerRow(BuildContext context) {
    final hasOtherRule = _repeatMode == TaskRepeatMode.once &&
        _otherRecurrenceRule != null &&
        _otherRecurrenceRule!.trim().isNotEmpty;
    final isRepeatActive = _repeatMode != TaskRepeatMode.once || hasOtherRule;

    return TaskDatePickerRow(
      selectedDate: _selectedDate,
      estimateMin: _estimateMin,
      onPickDate: _pickDate,
      onClearDate: () => setState(() {
        _selectedDate = null;
        _selectedTime = null;
        _repeatMode = TaskRepeatMode.once;
        _recurrenceEndDate = null;
        _isRepeatExpanded = false;
      }),
      onPickDuration: _pickDuration,
      onClearDuration: () => setState(() => _estimateMin = 15),
      selectedTime: _selectedTime,
      onPickTime: _pickTime,
      onClearTime: () => setState(() => _selectedTime = null),
      repeatSummaryLabel: _repeatButtonLabel(context),
      isRepeatActive: isRepeatActive,
      isRepeatExpanded: _isRepeatExpanded,
      onToggleRepeatExpanded: () =>
          setState(() => _isRepeatExpanded = !_isRepeatExpanded),
      repeatPanel: _buildRecurrenceField(context),
    );
  }

  Widget _buildRecurrenceField(BuildContext context) {
    return TaskRecurrenceSelector(
      showHeader: false,
      repeatMode: _repeatMode,
      selectedWeekdays: _weeklyDays,
      onRepeatModeChanged: _handleRepeatModeChanged,
      onToggleWeekday: _handleToggleWeekday,
      startDate: _selectedDate,
      endDate: _recurrenceEndDate,
      onPickStartDate: _pickDate,
      onPickEndDate: _pickRecurrenceEndDate,
      onClearEndDate: () => setState(() => _recurrenceEndDate = null),
      otherRecurrenceRule: _otherRecurrenceRule,
      onClearOtherRecurrence: () => setState(() => _otherRecurrenceRule = null),
      selectedTime: _selectedTime,
      estimateMin: _estimateMin,
    );
  }

  Widget _buildProjectAndTagsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildProjectField(context)),
        const SizedBox(width: 8),
        Expanded(child: _buildTagField(context)),
      ],
    );
  }

  Widget _buildProjectField(BuildContext context) {
    return ProjectSelectorField(
      controller: _projectController,
      focusNode: _projectFocusNode,
      selectedProject: _selectedProject,
      existingProjects: _existingProjects,
      isOpen: _showProjectDropdown,
      usePickerSheet: true,
      isDesktop: widget.isDesktop,
      onOpenChanged: (open) {
        setState(() {
          _showProjectDropdown = open;
          if (open) {
            _showTagDropdown = false;
            _projectFocusNode.requestFocus();
          }
        });
      },
      onSelectProject: (proj) {
        // Root cause: unconditionally writing `_projectController.text = proj ?? ''`
        // reset TextSelection/IME composing state; only sync when text actually changed.
        final next = proj ?? '';
        setState(() {
          _selectedProject = proj;
          if (_projectController.text != next) {
            _projectController.value = TextEditingValue(
              text: next,
              selection: TextSelection.collapsed(offset: next.length),
            );
          }
        });
      },
      onClear: () {
        _projectController.clear();
        setState(() => _selectedProject = null);
      },
    );
  }

  Widget _buildTagField(BuildContext context) {
    return TagSelectorField(
      controller: _tagInputController,
      focusNode: _tagFocusNode,
      selectedTags: _selectedTags,
      existingTags: _existingTags,
      isOpen: _showTagDropdown,
      usePickerSheet: true,
      isDesktop: widget.isDesktop,
      onOpenChanged: (open) {
        setState(() {
          _showTagDropdown = open;
          if (open) {
            _showProjectDropdown = false;
            _tagFocusNode.requestFocus();
          }
        });
      },
      onToggleTag: (tag) {
        setState(() {
          if (_selectedTags.contains(tag)) {
            _selectedTags.remove(tag);
          } else {
            _selectedTags.add(tag);
          }
        });
      },
      onAddCurrentTag: _addCurrentTag,
      onAddTag: _addTagByName,
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return TaskSubmitButton(
      isEdit: widget.taskToEdit != null,
      isSaving: _saving,
      onPressed: _saving ? null : _saveTask,
    );
  }

  Widget _buildSettingsPanel(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTaskNameField(context),
          const SizedBox(height: 18),
          _buildPriorityField(context),
          const SizedBox(height: 16),
          _buildDatePickerRow(context),
          const SizedBox(height: 16),
          _buildProjectAndTagsRow(context),
          const SizedBox(height: 24),
          _buildSubmitButton(context),
        ],
      ),
    );
  }

  Widget _buildDescriptionPanel(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: TaskDescriptionEditor(
        controller: _descController,
        focusNode: _descFocusNode,
        isExpanded: true,
        previewMode: _previewDescMode,
        onToggleExpanded: () =>
            setState(() => _isDescExpanded = !_isDescExpanded),
        onTogglePreview: () =>
            setState(() => _previewDescMode = !_previewDescMode),
        onChanged: () => setState(() {}),
        isDesktop: true,
      ),
    );
  }

  Widget _buildDesktopTwoPanels(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 640) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTaskNameField(context),
                const SizedBox(height: 18),
                TaskDescriptionEditor(
                  controller: _descController,
                  focusNode: _descFocusNode,
                  isExpanded: _isDescExpanded,
                  previewMode: _previewDescMode,
                  onToggleExpanded: () =>
                      setState(() => _isDescExpanded = !_isDescExpanded),
                  onTogglePreview: () =>
                      setState(() => _previewDescMode = !_previewDescMode),
                  onChanged: () => setState(() {}),
                  isDesktop: false,
                ),
                const SizedBox(height: 18),
                _buildPriorityField(context),
                const SizedBox(height: 16),
                _buildDatePickerRow(context),
                const SizedBox(height: 16),
                _buildProjectAndTagsRow(context),
                const SizedBox(height: 24),
                _buildSubmitButton(context),
              ],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Panel: Settings and options
            Expanded(
              flex: 1,
              child: _buildSettingsPanel(context),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AxisColors.borderSubtle,
            ),
            // Right Panel: Description tools and description box
            Expanded(
              flex: 1,
              child: _buildDescriptionPanel(context),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isDesktop) {
      return FocusScope(
        autofocus: false,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() {
              _showProjectDropdown = false;
              _showTagDropdown = false;
            });
          },
          child: Container(
            color: const Color(0xF50D1524),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TaskSheetHeader(
                  isEdit: widget.taskToEdit != null,
                  isDesktop: true,
                  onClose: () => Navigator.pop(context),
                  onShare: (widget.taskToEdit != null &&
                          !widget.taskToEdit!.isCompleted)
                      ? () => ShareTaskSheet.show(context, widget.taskToEdit!)
                      : null,
                ),
                const Divider(color: AxisColors.borderSubtle, height: 1),
                Expanded(
                  child: _buildDesktopTwoPanels(context),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final insets = MediaQuery.of(context).viewInsets;

    return FocusScope(
      autofocus: false,
      child: ModalSheetScaffold(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() {
              _showProjectDropdown = false;
              _showTagDropdown = false;
            });
          },
          child: Padding(
            padding: EdgeInsets.only(bottom: insets.bottom),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              decoration: BoxDecoration(
                color: const Color(0xF50D1524),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: AxisColors.borderPrimary, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle and Header (tap to close automatically)
                  ModalSheetTopBar(
                    child: TaskSheetHeader(
                      isEdit: widget.taskToEdit != null,
                      isDesktop: false,
                      onClose: () => Navigator.pop(context),
                      onShare: (widget.taskToEdit != null &&
                              !widget.taskToEdit!.isCompleted)
                          ? () => ShareTaskSheet.show(context, widget.taskToEdit!)
                          : null,
                    ),
                  ),
                  const Divider(color: AxisColors.borderSubtle, height: 1),

                  // Scrollable Form Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTaskNameField(context),
                          const SizedBox(height: 18),

                          // Description / Notes (with Markup & Markdown support)
                          TaskDescriptionEditor(
                            controller: _descController,
                            focusNode: _descFocusNode,
                            isExpanded: _isDescExpanded,
                            previewMode: _previewDescMode,
                            onToggleExpanded: () =>
                                setState(() => _isDescExpanded = !_isDescExpanded),
                            onTogglePreview: () =>
                                setState(() => _previewDescMode = !_previewDescMode),
                            onChanged: () => setState(() {}),
                            isDesktop: false,
                          ),
                          const SizedBox(height: 18),

                          _buildPriorityField(context),
                          const SizedBox(height: 16),
                          _buildDatePickerRow(context),
                          const SizedBox(height: 16),
                          _buildProjectAndTagsRow(context),
                          const SizedBox(height: 24),
                          _buildSubmitButton(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
