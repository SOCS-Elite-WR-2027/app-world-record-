import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/shared_reminder.dart';
import '../providers/auth_provider.dart';
import '../providers/shared_reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/remindme_theme.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/section_header.dart';

/// Shared reminders interface with shareable invitations, explicit ownership
/// badges, and clear collaborative status controls.
class SharedRemindersScreen extends StatelessWidget {
  const SharedRemindersScreen({
    super.key,
    this.sharedProvider,
    this.authProvider,
  });

  final SharedReminderProvider? sharedProvider;
  final AuthProvider? authProvider;

  Future<void> _showInviteDialog(
    BuildContext context,
    SharedReminder item,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.share_rounded, color: AppColors.primaryBlue),
            SizedBox(width: AppSpacing.sm),
            Flexible(child: Text('Shareable Invitation')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share this invite code with family or friends:',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.inviteCode,
                    style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                          color: Theme.of(ctx).colorScheme.onPrimaryContainer,
                          letterSpacing: 1.2,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.shareableInviteText,
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                          color: Theme.of(ctx).colorScheme.onPrimaryContainer,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: item.shareableInviteText),
              );
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Invite ${item.inviteCode} copied to clipboard'),
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy invite'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateInviteSheet(BuildContext context) async {
    final provider = sharedProvider;
    if (provider == null) return;

    final created = await showModalBottomSheet<SharedReminder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CreateSharedInviteSheet(
        provider: provider,
        authProvider: authProvider,
      ),
    );

    if (created != null && context.mounted) {
      await _showInviteDialog(context, created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final provider = sharedProvider;
    final items = provider?.items ?? const <SharedReminder>[];
    final isDemo = provider?.isDemoMode ?? true;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Shared Reminders', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Invite family or friends and track ownership clearly',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (provider != null)
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    boxShadow: AppColors.primaryGlowShadow,
                  ),
                  child: FilledButton.icon(
                    onPressed: () => _showCreateInviteSheet(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                    label: const Text('Invite'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          if (isDemo) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Local Demo Sharing • Configure Firebase Firestore for live cloud sync.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          Container(
            padding: AppSpacing.cardPaddingLarge,
            decoration: RemindMeTheme.heroDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.people_alt_outlined,
                  size: 32,
                  color: AppColors.pureWhite,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Share reminders effortlessly',
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.pureWhite,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Generate an invite code for errands, trips, or team tasks with clear owner and completion status.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.pureWhite.withValues(alpha: 0.85),
                  ),
                ),
                if (provider != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: () => _showCreateInviteSheet(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.pureWhite,
                      foregroundColor: AppColors.primaryBlue,
                    ),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Create shareable invite'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          SectionHeader(title: 'Shared Lists (${items.length})'),
          const SizedBox(height: AppSpacing.sm),

          if (items.isEmpty)
            Container(
              decoration: RemindMeTheme.cardDecoration(context),
              child: EmptyStateView(
                icon: Icons.group_add_outlined,
                title: 'No shared reminders yet',
                subtitle: 'Tap Invite to create a shareable reminder link.',
                action: provider != null
                    ? FilledButton.icon(
                        onPressed: () => _showCreateInviteSheet(context),
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        label: const Text('Invite someone'),
                      )
                    : null,
              ),
            )
          else
            ...items.map(
              (item) => _SharedReminderCard(
                item: item,
                onShareInvite: () => _showInviteDialog(context, item),
                onUpdateStatus: (next) {
                  provider?.updateStatus(item.id, next);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '"${item.title}" marked as ${next.name}',
                      ),
                    ),
                  );
                },
                onDelete: () {
                  provider?.deleteShared(item.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Removed "${item.title}"')),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SharedReminderCard extends StatelessWidget {
  const _SharedReminderCard({
    required this.item,
    required this.onShareInvite,
    required this.onUpdateStatus,
    required this.onDelete,
  });

  final SharedReminder item;
  final VoidCallback onShareInvite;
  final ValueChanged<SharedReminderStatus> onUpdateStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    final (statusLabel, statusColor) = switch (item.status) {
      SharedReminderStatus.pending => ('Pending', AppColors.priorityMedium),
      SharedReminderStatus.accepted => ('Accepted', AppColors.primaryBlue),
      SharedReminderStatus.completed => ('Completed', AppColors.success),
      SharedReminderStatus.declined => ('Declined', AppColors.priorityHigh),
    };

    final ownerLabel =
        item.isOwnedByCurrentUser ? 'Owner: You' : 'Shared by ${item.ownerName}';
    final ownerColor = item.isOwnedByCurrentUser
        ? AppColors.secondaryPurple
        : AppColors.primaryBlue;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: AppSpacing.cardPadding,
      decoration: RemindMeTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ownerColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  item.isOwnedByCurrentUser
                      ? Icons.star_outline_rounded
                      : Icons.group_outlined,
                  color: ownerColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: textTheme.titleMedium),
                    if (item.placeName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              item.placeName,
                              style: textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: onShareInvite,
                icon: const Icon(Icons.share_outlined, size: 20),
                tooltip: 'Share invite',
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: colors.error,
                ),
                tooltip: 'Remove',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _PillBadge(label: ownerLabel, color: ownerColor),
              _PillBadge(label: statusLabel, color: statusColor),
              _PillBadge(
                label: item.inviteCode,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          if (item.collaborators.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'People: ${item.collaborators.join(', ')}',
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              if (item.status == SharedReminderStatus.pending)
                FilledButton.tonalIcon(
                  onPressed: () =>
                      onUpdateStatus(SharedReminderStatus.accepted),
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text('Accept'),
                ),
              if (item.status != SharedReminderStatus.completed)
                OutlinedButton.icon(
                  onPressed: () =>
                      onUpdateStatus(SharedReminderStatus.completed),
                  icon: const Icon(Icons.task_alt_rounded, size: 16),
                  label: const Text('Mark done'),
                )
              else
                OutlinedButton.icon(
                  onPressed: () =>
                      onUpdateStatus(SharedReminderStatus.accepted),
                  icon: const Icon(Icons.restore_rounded, size: 16),
                  label: const Text('Reopen'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CreateSharedInviteSheet extends StatefulWidget {
  const _CreateSharedInviteSheet({
    required this.provider,
    this.authProvider,
  });

  final SharedReminderProvider provider;
  final AuthProvider? authProvider;

  @override
  State<_CreateSharedInviteSheet> createState() =>
      _CreateSharedInviteSheetState();
}

class _CreateSharedInviteSheetState extends State<_CreateSharedInviteSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _placeController = TextEditingController();
  final _inviteeController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
    _inviteeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = widget.authProvider?.user;
    final created = await widget.provider.createAndInvite(
      title: _titleController.text.trim(),
      placeName: _placeController.text.trim(),
      ownerName: user?.fullName ?? 'You',
      ownerEmail: user?.email ?? 'you@remindmethere.local',
      invitee: _inviteeController.text.trim(),
    );
    if (mounted) Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Invite to Shared Reminder',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Reminder title',
                hintText: 'e.g. Weekend grocery run',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _placeController,
              decoration: const InputDecoration(
                labelText: 'Location (optional)',
                hintText: 'e.g. Downtown Market',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _inviteeController,
              decoration: const InputDecoration(
                labelText: 'Family or friend name / email',
                hintText: 'e.g. Maya or maya@example.com',
                prefixIcon: Icon(Icons.person_add_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.share_rounded),
              label: const Text('Create & get invite link'),
            ),
          ],
        ),
      ),
    );
  }
}
