import '../models/expertise_category.dart';

class InternshipAnalyzerService {
  static const Map<ExpertiseCategory, List<String>> _keywords = {
    ExpertiseCategory.softwareDevelopment: [
      'developer', 'software', 'engineer', 'programmer', 'frontend',
      'backend', 'fullstack', 'full stack', 'web developer', 'mobile',
      'flutter', 'react', 'angular', 'vue', 'node', 'javascript',
      'typescript', 'python', 'java', 'c#', 'c++', 'ruby', 'php',
      'swift', 'kotlin', 'dart', 'go lang', 'rust', 'spring boot',
      'django', 'flask', 'api', 'rest', 'graphql', 'microservice',
      'sdlc', 'software development', 'coding', 'programming',
      'app developer', 'application developer', 'front end', 'back end',
    ],
    ExpertiseCategory.dataScience: [
      'data science', 'data scientist', 'machine learning', 'ml',
      'deep learning', 'ai', 'artificial intelligence', 'data analyst',
      'data analysis', 'data engineer', 'big data', 'statistics',
      'analytics', 'python', 'r', 'tensorflow', 'pytorch', 'nlp',
      'computer vision', 'predictive', 'data mining', 'data modeling',
      'data pipeline', 'etl', 'data visualization', 'tableau', 'power bi',
      'data processing', 'data warehouse', 'recommendation system',
    ],
    ExpertiseCategory.cybersecurity: [
      'security', 'cyber', 'cybersecurity', 'cyber security',
      'information security', 'infosec', 'penetration testing',
      'pen testing', 'ethical hacking', 'vulnerability',
      'incident response', 'threat', 'malware', 'forensic',
      'cryptography', 'network security', 'application security',
      'appsec', 'soc', 'security analyst', 'security engineer',
      'compliance', 'risk assessment', 'zero trust', 'firewall',
      'intrusion detection', 'siem',
    ],
    ExpertiseCategory.networkAdmin: [
      'network', 'network administrator', 'network admin',
      'network engineer', 'networking', 'cisco', 'router', 'switch',
      'tcp/ip', 'dns', 'dhcp', 'vpn', 'lan', 'wan', 'vlan',
      'network infrastructure', 'network support', 'network technician',
      'ccna', 'ccnp', 'routing', 'switching', 'network topology',
      'network monitoring', 'wireshark', 'sdn',
    ],
    ExpertiseCategory.databaseAdmin: [
      'database', 'dba', 'database administrator', 'database admin',
      'sql', 'mysql', 'postgresql', 'oracle', 'mongodb', 'nosql',
      'data modeling', 'database design', 'query', 'dml', 'ddl',
      'database management', 'data migration', 'database optimization',
      'performance tuning', 'backup', 'recovery', 'indexing',
      'database engineer', 'data architect', 'database developer',
    ],
    ExpertiseCategory.itSupport: [
      'it support', 'help desk', 'helpdesk', 'technical support',
      'tech support', 'desktop support', 'it technician',
      'support engineer', 'service desk', 'it assistant',
      'computer support', 'end user support', 'troubleshooting',
      'hardware', 'software installation', 'it coordinator',
      'it specialist', 'system support', 'level 1', 'level 2',
      'l1 support', 'l2 support', 'pc technician',
    ],
    ExpertiseCategory.uiUxDesign: [
      'ui designer', 'ux designer', 'ui/ux', 'user interface',
      'user experience', 'product design', 'interaction design',
      'visual design', 'wireframe', 'prototype', 'figma', 'sketch',
      'adobe xd', 'user research', 'usability', 'design thinking',
      'information architecture', 'ia', 'design system',
      'interface design', 'ux research', 'ui developer',
      'creative designer', 'graphic design',
    ],
    ExpertiseCategory.qaTesting: [
      'qa', 'quality assurance', 'test', 'tester', 'testing',
      'automation test', 'manual test', 'software test',
      'test engineer', 'qa engineer', 'selenium', 'cypress',
      'junit', 'testng', 'integration test', 'unit test',
      'regression test', 'performance test', 'load test',
      'test plan', 'test case', 'bug tracking', 'test automation',
      'quality engineer', 'sdet',
    ],
    ExpertiseCategory.cloudDevOps: [
      'cloud', 'devops', 'aws', 'azure', 'gcp', 'google cloud',
      'docker', 'kubernetes', 'k8s', 'terraform', 'ansible',
      'jenkins', 'ci/cd', 'continuous integration', 'continuous delivery',
      'container', 'orchestration', 'cloud architect', 'cloud engineer',
      'devops engineer', 'site reliability', 'sre', 'cloud infrastructure',
      'infrastructure as code', 'iac', 'helm', 'istio',
    ],
    ExpertiseCategory.systemsAdmin: [
      'system administrator', 'sysadmin', 'systems admin',
      'systems administrator', 'linux admin', 'windows server',
      'server administration', 'unix', 'shell script', 'bash',
      'active directory', 'ldap', 'virtualization', 'vmware',
      'hyper-v', 'backup', 'system monitoring', 'system engineer',
      'infrastructure engineer', 'server engineer', 'system maintenance',
      'linux system', 'windows system',
    ],
    ExpertiseCategory.technicalWriting: [
      'technical writer', 'technical writing', 'documentation',
      'content writer', 'technical content', 'knowledge base',
      'technical communicator', 'writer', 'editor', 'documentation specialist',
      'api documentation', 'user guide', 'manual', 'technical editor',
      'information developer', 'content developer',
    ],
    ExpertiseCategory.itProjectManagement: [
      'project manager', 'project management', 'scrum master',
      'agile', 'product owner', 'it project', 'program manager',
      'delivery manager', 'tech lead', 'team lead', 'project coordinator',
      'pmp', 'waterfall', 'sprint', 'jira', 'stakeholder',
      'project planning', 'risk management', 'resource management',
      'it manager', 'technical project manager',
    ],
  };

  static const Map<String, ExpertiseCategory> _titlePrefixOverrides = {
    'software': ExpertiseCategory.softwareDevelopment,
    'frontend': ExpertiseCategory.softwareDevelopment,
    'front-end': ExpertiseCategory.softwareDevelopment,
    'front end': ExpertiseCategory.softwareDevelopment,
    'backend': ExpertiseCategory.softwareDevelopment,
    'back-end': ExpertiseCategory.softwareDevelopment,
    'back end': ExpertiseCategory.softwareDevelopment,
    'fullstack': ExpertiseCategory.softwareDevelopment,
    'full-stack': ExpertiseCategory.softwareDevelopment,
    'full stack': ExpertiseCategory.softwareDevelopment,
    'mobile': ExpertiseCategory.softwareDevelopment,
    'web': ExpertiseCategory.softwareDevelopment,
    'data': ExpertiseCategory.dataScience,
    'security': ExpertiseCategory.cybersecurity,
    'cyber': ExpertiseCategory.cybersecurity,
    'network': ExpertiseCategory.networkAdmin,
    'database': ExpertiseCategory.databaseAdmin,
    'dba': ExpertiseCategory.databaseAdmin,
    'sql': ExpertiseCategory.databaseAdmin,
    'support': ExpertiseCategory.itSupport,
    'helpdesk': ExpertiseCategory.itSupport,
    'help desk': ExpertiseCategory.itSupport,
    'ui': ExpertiseCategory.uiUxDesign,
    'ux': ExpertiseCategory.uiUxDesign,
    'qa': ExpertiseCategory.qaTesting,
    'test': ExpertiseCategory.qaTesting,
    'cloud': ExpertiseCategory.cloudDevOps,
    'devops': ExpertiseCategory.cloudDevOps,
    'system': ExpertiseCategory.systemsAdmin,
    'technical writer': ExpertiseCategory.technicalWriting,
    'project manager': ExpertiseCategory.itProjectManagement,
    'scrum': ExpertiseCategory.itProjectManagement,
  };

  ExpertiseCategory analyze({
    required String title,
    String? description,
    String? requirements,
  }) {
    final text = '$title ${description ?? ''} ${requirements ?? ''}'.toLowerCase();

    for (final entry in _titlePrefixOverrides.entries) {
      if (title.toLowerCase().startsWith(entry.key)) {
        return entry.value;
      }
    }

    final scores = <ExpertiseCategory, int>{};
    for (final category in ExpertiseCategory.all) {
      scores[category] = 0;
    }

    for (final entry in _keywords.entries) {
      final category = entry.key;
      final keywords = entry.value;
      for (final keyword in keywords) {
        final pattern = '\\b${RegExp.escape(keyword)}\\b';
        if (RegExp(pattern, caseSensitive: false).hasMatch(text)) {
          scores[category] = (scores[category] ?? 0) + 1;
        }
      }
    }

    ExpertiseCategory bestCategory = ExpertiseCategory.softwareDevelopment;
    int bestScore = 0;
    for (final entry in scores.entries) {
      if (entry.value > bestScore) {
        bestScore = entry.value;
        bestCategory = entry.key;
      }
    }

    return bestCategory;
  }
}
