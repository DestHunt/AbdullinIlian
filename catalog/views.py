import logging
import sqlite3

from django.conf import settings
from django.shortcuts import render
from django.views.decorators.http import require_safe

from .data import load_products

logger = logging.getLogger(__name__)


@require_safe
def catalog_view(request):
    try:
        products = load_products(settings.CATALOG_DATABASE, settings.CATALOG_REFERENCE_DATE)
    except sqlite3.Error:
        logger.exception('Не удалось прочитать базу каталога')
        return render(request, 'catalog/index.html', {'database_error': True}, status=503)
    return render(request, 'catalog/index.html', {
        'products': products,
        'reference_date': settings.CATALOG_REFERENCE_DATE,
    })
