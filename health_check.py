# -*- coding: utf-8 -*-
"""部署后自动验证：健康检查 → 登录 → 办公用品列表。

用法：python health_check.py [base_url]
退出码：0 全部通过；1 存在失败项。
"""
import http.cookiejar
import sys
import urllib.parse
import urllib.request

BASE = sys.argv[1] if len(sys.argv) > 1 else 'http://127.0.0.1:5000'
results = []


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def request(opener, method, path, data=None):
    body = urllib.parse.urlencode(data).encode() if data else None
    req = urllib.request.Request(BASE + path, data=body, method=method)
    try:
        resp = opener.open(req, timeout=10)
        return resp.getcode(), resp.headers.get('Location', ''), resp.read().decode('utf-8', 'ignore')
    except urllib.error.HTTPError as e:
        return e.code, e.headers.get('Location', ''), e.read().decode('utf-8', 'ignore')


def check(name, ok, detail=''):
    results.append((name, ok, detail))
    print('[%s] %s %s' % ('PASS' if ok else 'FAIL', name, detail))


opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()),
                                     NoRedirect())

code, _, text = request(opener, 'GET', '/healthz')
if code == 404:
    print('[SKIP] 健康检查 /healthz 未启用（需先应用 healthz.py 中的路由示例）')
else:
    check('健康检查 /healthz', code == 200 and '"status":"ok"' in text.replace(' ', ''), 'HTTP %s' % code)

code, loc, _ = request(opener, 'GET', '/supplies/')
check('未登录被拦截', code == 302 and '/auth/login' in loc, 'HTTP %s -> %s' % (code, loc))

code, loc, _ = request(opener, 'POST', '/auth/login',
                       {'username': 'manager', 'password': 'manager123'})
check('经理登录', code == 302, 'HTTP %s -> %s' % (code, loc))

code, _, text = request(opener, 'GET', '/supplies/')
check('办公用品列表', code == 200 and 'PEN001' in text, 'HTTP %s' % code)

code, _, text = request(opener, 'GET', '/')
check('仪表盘统计', code == 200 and '办公用品种类' in text, 'HTTP %s' % code)

failed = [r for r in results if not r[1]]
print('\n结果：%d 项通过，%d 项失败' % (len(results) - len(failed), len(failed)))
sys.exit(1 if failed else 0)
