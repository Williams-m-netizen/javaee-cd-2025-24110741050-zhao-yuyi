# -*- coding: utf-8 -*-
"""单号生成公共工具（实验三分层重构产物）。放入仓库 utils/doc_no.py。"""
from datetime import datetime


def generate_doc_no(model, field_name, prefix):
    """生成形如 PR202611260001 的业务单号。

    :param model: 模型类（PurchaseRequest / Requisition）
    :param field_name: 单号字段名（request_no / requisition_no）
    :param prefix: 单号前缀（PR / RQ）
    """
    today = datetime.now().strftime('%Y%m%d')
    field = getattr(model, field_name)
    last = model.query.filter(field.like(f'{prefix}{today}%')) \
                      .order_by(field.desc()).first()
    seq = int(getattr(last, field_name)[-4:]) + 1 if last else 1
    return f'{prefix}{today}{seq:04d}'
