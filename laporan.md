# Laporan Feature Documentation

This document outlines the changes made to implement the Laporan (Report) feature.

## Files Created

- `lib/models/laporan_model.dart`: Defines the data model for a report.
- `lib/services/laporan_service.dart`: Contains the service for creating reports in Appwrite.
- `lib/providers/laporan_provider.dart`: Provides the `LaporanService` to the application.

## Files Modified

- `lib/screens/cabang/payment_page.dart`: Updated to save order data as a report when the "Proses & Bayar" button is clicked.
- `lib/config/app_constants.dart`: Added a new collection ID for the `laporan` collection.

## Appwrite Setup

A new collection named `laporan` must be created in the Appwrite database.

### Collection Attributes

The `laporan` collection must have the following attributes:

- `productId`: String
- `branchesId`: String
- `jumlahPesanan`: Integer
- `totalHarga`: Float

## Permissions

The `laporan` collection should have the following permissions to allow users to create reports:

- `users`: `create`
