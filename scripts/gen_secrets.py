import os, re, sys, binascii
src = 'settings/secrets_template.py'
dst = 'settings/secrets.py'
if not os.path.exists(src):
    sys.exit("Template not found: %s" % src)
with open(src,'r') as f:
    s = f.read()
key = binascii.hexlify(os.urandom(48)).decode()
s = re.sub(r'^(COOKIE_KEY\s*=\s*).*$' , r"\1'%s'"%key, s, flags=re.M)
with open(dst,'w') as f:
    f.write(s)
print("Wrote", dst)
