import uuid
from datetime import timedelta

from django.db import models
from django.utils import timezone

from users.models import User

# A token lasts this long from the moment it is created. The migration that
# adds expires_at gives existing rows the same lifetime from migration time.
TOKEN_LIFETIME = timedelta(days=30)


def default_expires_at():
    return timezone.now() + TOKEN_LIFETIME


class AgentToken(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    name = models.CharField(max_length=60)
    token_hash = models.CharField(max_length=64, unique=True)
    created = models.DateTimeField(auto_now_add=True)
    last_used_at = models.DateTimeField(null=True, blank=True)
    revoked_at = models.DateTimeField(null=True, blank=True)
    expires_at = models.DateTimeField(default=default_expires_at)

    def __str__(self):
        return self.name
