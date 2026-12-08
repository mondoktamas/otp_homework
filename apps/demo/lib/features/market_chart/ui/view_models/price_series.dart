import 'dart:typed_data';

class PriceSeries {
  new(this.capacity) : _values = Float64List(capacity);

  final int capacity;
  final Float64List _values;
  int _start = 0;
  int _length = 0;
  int _version = 0;

  int get length => _length;

  int get version => _version;

  double operator [](int index) {
    RangeError.checkValidIndex(index, this, 'index', _length);
    return _values[(_start + index) % capacity];
  }

  void add(double price) {
    if (_length < capacity) {
      _values[(_start + _length) % capacity] = price;
      _length++;
    } else {
      _values[_start] = price;
      _start = (_start + 1) % capacity;
    }
    _version++;
  }

  ({double low, double high}) range() {
    var low = double.infinity;
    var high = double.negativeInfinity;
    for (var i = 0; i < _length; i++) {
      final value = this[i];
      if (value < low) {
        low = value;
      }
      if (value > high) {
        high = value;
      }
    }
    return (low: low, high: high);
  }
}
