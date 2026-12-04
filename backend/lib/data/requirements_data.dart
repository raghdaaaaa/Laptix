import '../models/laptop_requirements.dart';

final Map<String, LaptopRequirements> requirements = {
  'Study': LaptopRequirements(
    cpu: 'Basic',
    ram: 8,
    storage: 256,
    gpu: 'Integrated',
  ),

  'Office / Browsing': LaptopRequirements(
    cpu: 'Basic',
    ram: 8,
    storage: 256,
    gpu: 'Integrated',
  ),

  'Programming': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Integrated',
  ),

  'Web Development': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Integrated',
  ),

  'Android Development': LaptopRequirements(
    cpu: 'High',
    ram: 16,
    storage: 512,
    gpu: 'Integrated',
  ),

  'Graphic Design': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Entry-level Dedicated',
  ),

  'Video Editing': LaptopRequirements(
    cpu: 'High',
    ram: 32,
    storage: 1024,
    gpu: 'Dedicated',
  ),

  'AI / Machine Learning': LaptopRequirements(
    cpu: 'High',
    ram: 32,
    storage: 1024,
    gpu: 'Dedicated',
  ),

  'Gaming': LaptopRequirements(
    cpu: 'High',
    ram: 16,
    storage: 512,
    gpu: 'Dedicated',
  ),

  '3D / CAD': LaptopRequirements(
    cpu: 'High',
    ram: 32,
    storage: 1024,
    gpu: 'Dedicated',
  ),
};

final Map<String, LaptopRequirements> majorMinimums = {
  'Computer Science': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Integrated',
  ),
  'Engineering': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Integrated',
  ),
  'Business': LaptopRequirements(
    cpu: 'Basic',
    ram: 8,
    storage: 256,
    gpu: 'Integrated',
  ),
  'Design': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Entry-level Dedicated',
  ),
  'Media': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Entry-level Dedicated',
  ),
  'Other': LaptopRequirements(
    cpu: 'Basic',
    ram: 8,
    storage: 256,
    gpu: 'Integrated',
  ),
};

final Map<String, LaptopRequirements> budgetCaps = {
  'Under EGP 43,000': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Integrated',
  ),
  'EGP 43,000 - 65,000': LaptopRequirements(
    cpu: 'Medium',
    ram: 16,
    storage: 512,
    gpu: 'Entry-level Dedicated',
  ),
  'EGP 65,000 - 97,000': LaptopRequirements(
    cpu: 'High',
    ram: 32,
    storage: 1024,
    gpu: 'Dedicated',
  ),
  'EGP 97,000+': LaptopRequirements(
    cpu: 'High',
    ram: 32,
    storage: 1024,
    gpu: 'Dedicated',
  ),
};

const List<Map<String, String>> budgetOptions = [
  {'title': 'Entry Level', 'value': r'Under EGP 43,000'},
  {'title': 'Mid-Range', 'value': r'EGP 43,000 - 65,000', 'badge': 'Most Popular'},
  {'title': 'High-End', 'value': r'EGP 65,000 - 97,000'},
  {'title': 'Pro Performance', 'value': r'EGP 97,000+'},
];
