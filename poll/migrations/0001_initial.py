import datetime

from django.conf import settings
from django.db import migrations, models


class Migration(migrations.Migration):

    initial = True

    dependencies = [
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.CreateModel(
            name='Candidate',
            fields=[
                ('id', models.AutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('firstname', models.TextField(null=True)),
                ('lastname', models.TextField(null=True)),
                ('status', models.TextField(choices=[('Active', 'A'), ('Inactive', 'I')], default='A')),
                ('imagefile', models.ImageField(default='default.png', upload_to='candidates')),
            ],
        ),
        migrations.CreateModel(
            name='Poll',
            fields=[
                ('id', models.AutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('title', models.TextField(null=True)),
                ('datecreated', models.DateTimeField(default=datetime.date.today, null=True)),
                ('round', models.IntegerField(default=0, null=True)),
                ('status', models.TextField(choices=[('Active', 'A'), ('Inactive', 'I')], default='I')),
                ('votelimit', models.IntegerField(null=True)),
                ('user', models.ForeignKey(on_delete=models.deletion.CASCADE, to=settings.AUTH_USER_MODEL)),
            ],
        ),
        migrations.CreateModel(
            name='Student',
            fields=[
                ('id', models.AutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('studentID', models.TextField(null=True)),
                ('poll', models.ForeignKey(null=True, on_delete=models.deletion.CASCADE, to='poll.Poll')),
            ],
        ),
        migrations.CreateModel(
            name='Vote',
            fields=[
                ('id', models.AutoField(auto_created=True, primary_key=True, serialize=False, verbose_name='ID')),
                ('round', models.IntegerField(null=True)),
                ('candidate', models.ForeignKey(on_delete=models.deletion.CASCADE, to='poll.Candidate')),
                ('poll', models.ForeignKey(on_delete=models.deletion.CASCADE, to='poll.Poll')),
                ('student', models.ForeignKey(on_delete=models.deletion.CASCADE, to='poll.Student')),
            ],
        ),
        migrations.AddField(
            model_name='candidate',
            name='poll',
            field=models.ForeignKey(on_delete=models.deletion.CASCADE, to='poll.Poll'),
        ),
    ]
