import 'package:demo/features/instruments/domain/models/instrument.dart';

class InstrumentCatalogService {
  new({this.latency = const Duration(milliseconds: 600)});

  final Duration latency;

  static const List<Instrument> catalog = [
    Instrument(
      symbol: 'OTP',
      name: 'OTP Bank Nyrt.',
      type: InstrumentType.stock,
      currency: 'HUF',
      referencePrice: 31250,
      description: 'Largest commercial bank in Hungary, listed on the BSE.',
    ),
    Instrument(
      symbol: 'MOL',
      name: 'MOL Nyrt.',
      type: InstrumentType.stock,
      currency: 'HUF',
      referencePrice: 2915,
      description: 'Integrated oil and gas company headquartered in Budapest.',
    ),
    Instrument(
      symbol: 'RICHTER',
      name: 'Richter Gedeon Nyrt.',
      type: InstrumentType.stock,
      currency: 'HUF',
      referencePrice: 10480,
      description: 'Pharmaceutical company focused on specialty medicines.',
    ),
    Instrument(
      symbol: 'MTELEKOM',
      name: 'Magyar Telekom Nyrt.',
      type: InstrumentType.stock,
      currency: 'HUF',
      referencePrice: 1342,
      description: 'Telecommunications provider for fixed and mobile services.',
    ),
    Instrument(
      symbol: 'AAPL',
      name: 'Apple Inc.',
      type: InstrumentType.stock,
      currency: 'USD',
      referencePrice: 231.4,
      description: 'Consumer electronics, software and services.',
    ),
    Instrument(
      symbol: 'EURHUF',
      name: 'Euro / Hungarian Forint',
      type: InstrumentType.currency,
      currency: 'HUF',
      referencePrice: 404.6,
      description: 'Spot exchange rate of one euro in forints.',
    ),
    Instrument(
      symbol: 'EURUSD',
      name: 'Euro / US Dollar',
      type: InstrumentType.currency,
      currency: 'USD',
      referencePrice: 1.0852,
      description: 'Spot exchange rate of one euro in US dollars.',
    ),
    Instrument(
      symbol: 'USDHUF',
      name: 'US Dollar / Hungarian Forint',
      type: InstrumentType.currency,
      currency: 'HUF',
      referencePrice: 372.8,
      description: 'Spot exchange rate of one US dollar in forints.',
    ),
    Instrument(
      symbol: 'XAU',
      name: 'Gold',
      type: InstrumentType.commodity,
      currency: 'USD',
      referencePrice: 2650.5,
      description: 'Spot price of one troy ounce of gold.',
    ),
    Instrument(
      symbol: 'BRENT',
      name: 'Brent Crude Oil',
      type: InstrumentType.commodity,
      currency: 'USD',
      referencePrice: 74.2,
      description: 'Price of one barrel of Brent crude oil.',
    ),
    Instrument(
      symbol: 'BUX',
      name: 'BUX Index',
      type: InstrumentType.marketIndex,
      currency: 'HUF',
      referencePrice: 78520,
      description: 'Blue-chip index of the Budapest Stock Exchange.',
    ),
    Instrument(
      symbol: 'DAX',
      name: 'DAX 40',
      type: InstrumentType.marketIndex,
      currency: 'EUR',
      referencePrice: 19850,
      description: 'Index of the 40 largest companies listed in Frankfurt.',
    ),
  ];

  Future<List<Instrument>> fetchInstruments() async {
    await Future<void>.delayed(latency);
    return catalog;
  }
}
