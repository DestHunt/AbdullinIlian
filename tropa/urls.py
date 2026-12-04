from django.urls import path

from catalog.views import catalog_view

urlpatterns = [path('', catalog_view, name='catalog')]
