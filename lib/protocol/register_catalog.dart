class RegisterDefinition {
  const RegisterDefinition({required this.address, required this.name, required this.access, required this.type, required this.confidence});
  final int address;
  final String name;
  final String access;
  final String type;
  final String confidence;
}

const documentedRegisters = <RegisterDefinition>[
  RegisterDefinition(address: 0x10, name: 'Serial number', access: 'R', type: 'ASCII[14]', confidence: 'high'),
  RegisterDefinition(address: 0x1A, name: 'Dashboard firmware', access: 'R', type: 'uint16', confidence: 'high'),
  RegisterDefinition(address: 0x26, name: 'Current speed', access: 'R', type: 'uint16 / 0.1 km/h', confidence: 'high'),
  RegisterDefinition(address: 0x28, name: 'MCU firmware', access: 'R', type: 'uint16', confidence: 'high'),
  RegisterDefinition(address: 0x48, name: 'Rated max speed', access: 'R', type: 'uint16 / 0.1 km/h', confidence: 'high'),
  RegisterDefinition(address: 0x4C, name: 'ECU firmware', access: 'R', type: 'uint16', confidence: 'medium'),
  RegisterDefinition(address: 0x74, name: 'Riding mode', access: 'R/W', type: 'uint8', confidence: 'medium'),
  RegisterDefinition(address: 0x93, name: 'Speed limit', access: 'R/W', type: 'uint16 / 0.1 km/h', confidence: 'high'),
  RegisterDefinition(address: 0xB5, name: 'Battery percent', access: 'R', type: 'uint16 / %', confidence: 'high'),
  RegisterDefinition(address: 0xB7, name: 'Total mileage', access: 'R', type: 'uint32 / 0.001 km', confidence: 'high'),
  RegisterDefinition(address: 0xB9, name: 'Trip mileage', access: 'R', type: 'uint32 / 0.001 km', confidence: 'high'),
];
