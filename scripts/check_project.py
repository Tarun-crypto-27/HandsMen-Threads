from pathlib import Path
import xml.etree.ElementTree as ET
import json,re
root=Path(__file__).resolve().parents[1]
d=root/'force-app/main/default'
ns={'m':'http://soap.sforce.com/2006/04/metadata'}
files=list(root.rglob('*.xml'))
for p in files: ET.parse(p)
project=json.loads((root/'sfdx-project.json').read_text())
assert project['packageDirectories'][0]['path']=='force-app'
objects={p.name:p for p in (d/'objects').iterdir() if p.is_dir()}
assert len(objects)==5
fieldnames={o:{p.name.removesuffix('.field-meta.xml') for p in (folder/'fields').glob('*.xml')} for o,folder in objects.items()}
for o,folder in objects.items():
 for p in (folder/'fields').glob('*.xml'):
  r=ET.parse(p).getroot()
  assert r.findtext('m:fullName',namespaces=ns) in fieldnames[o]
  ref=r.findtext('m:referenceTo',namespaces=ns)
  if ref: assert ref in objects
for p in (d/'permissionsets').glob('*.xml'):
 for elem in ET.parse(p).findall('.//m:fieldPermissions/m:field',ns):
  obj,field=elem.text.split('.')
  assert field in fieldnames[obj]
for p in (d/'classes').glob('*.cls'): assert p.with_name(p.name+'-meta.xml').exists()
for p in (d/'triggers').glob('*.trigger'): assert p.with_name(p.name+'-meta.xml').exists()
for p in (d/'email/unfiled$public').glob('*.email'): assert p.with_name(p.name+'-meta.xml').exists()
alerts=set()
for p in (d/'workflows').glob('*.xml'):
 for a in ET.parse(p).findall('m:alerts',ns):
  name=a.findtext('m:fullName',namespaces=ns)
  template=a.findtext('m:template',namespaces=ns)
  assert (d/'email'/(template+'.email')).exists()
  alerts.add(p.name.removesuffix('.workflow-meta.xml')+'.'+name)
for p in (d/'flows').glob('*.xml'):
 r=ET.parse(p)
 assert r.findtext('m:status',namespaces=ns)=='Draft'
 for action in r.findall('m:actionCalls',ns):
  assert action.findtext('m:actionName',namespaces=ns) in alerts
assert len(list((d/'tabs').glob('*.xml')))==5
assert len(list((d/'flows').glob('*.xml')))==4
assert len(list((d/'classes').glob('*Test.cls')))==4
print(f'PASS: {len(files)} well-formed XML files; 5 objects; {sum(map(len,fieldnames.values()))} custom fields; 5 tabs; 4 draft flows; {len(alerts)} linked alerts; 4 Apex test classes; JSON and checked references valid.')
print('NOT RUN: Salesforce metadata schema validation, Apex compilation/test execution, coverage, actual email, org-specific security and scheduling.')
