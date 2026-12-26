from django import forms
from django.contrib.auth.models import User
from unfold.forms import ActionForm, BaseDialogForm

from .models import BlogPost


class BlogPostActionForm(ActionForm):
    """Django's changelist ``action_form`` with an extra field — shared by
    every bulk action of ``BlogPostAdmin``, read from ``request.POST``."""

    editor = forms.ModelChoiceField(queryset=User.objects.all(), required=False)


class DraftDialogForm(BaseDialogForm):
    title = forms.CharField(max_length=255)


class SetStatusDialogForm(BaseDialogForm):
    status = forms.ChoiceField(choices=BlogPost.Status.choices)


class AppendNoteDialogForm(BaseDialogForm):
    note = forms.CharField(help_text="Appended to the end of the post body.")


class RescheduleDialogForm(BaseDialogForm):
    starts_at = forms.SplitDateTimeField()


class RotateTokenDialogForm(BaseDialogForm):
    token = forms.CharField(widget=forms.PasswordInput)


class FileDialogForm(BaseDialogForm):
    """Unfold's ``@action`` binds a dialog form without ``files``, so the
    form takes them from the request."""

    def __init__(self, request, *args, **kwargs):
        kwargs.setdefault("files", request.FILES or None)
        super().__init__(request, *args, **kwargs)


class ImportPostDialogForm(FileDialogForm):
    title = forms.CharField(max_length=255)
    attachment = forms.FileField()


class ReplaceBodyDialogForm(FileDialogForm):
    attachment = forms.FileField(required=False)
