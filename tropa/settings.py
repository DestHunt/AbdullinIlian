import os
from datetime import date
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
SECRET_KEY = os.getenv('TROPA_SECRET_KEY', 'tropa-local-catalog')
DEBUG = os.getenv('TROPA_DEBUG', '1') == '1'
ALLOWED_HOSTS = ['127.0.0.1', 'localhost', '[::1]']
ALLOWED_HOSTS.extend(host.strip() for host in os.getenv('TROPA_HOSTS', '').split(',') if host.strip())

ROOT_URLCONF = 'tropa.urls'
INSTALLED_APPS = ['django.contrib.staticfiles', 'catalog']
MIDDLEWARE = ['django.middleware.security.SecurityMiddleware', 'django.middleware.common.CommonMiddleware']
TEMPLATES = [{'BACKEND': 'django.template.backends.django.DjangoTemplates', 'APP_DIRS': True}]

LANGUAGE_CODE = 'ru'
STATIC_URL = '/static/'

CATALOG_DATABASE = Path(os.getenv('TROPA_DATABASE', BASE_DIR / 'database' / 'Shop.db'))
CATALOG_REFERENCE_DATE = date.fromisoformat(os.getenv('TROPA_REFERENCE_DATE', '2027-06-01'))
