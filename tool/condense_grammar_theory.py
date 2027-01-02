"""Condense bloated grammar unit theory fields into crisp, scannable maps.

Idempotently updates all 25 `assets/data/grammar/unit_*.json` files:
  - `coreConcept`: <= 380 plain-text chars (3-4 core bullets, retains <b>/<br/>)
  - `formulas`:    each value <= 140 plain-text chars (preserves all keys)
  - `extraGuides`: each value <= 650 plain-text chars (preserves all keys)

Never mutates `exercises`, `microLessons`, `commonTraps`, `contrastMatrix`,
or unit metadata.

Usage:
  python -m tool.condense_grammar_theory
"""

from __future__ import annotations

import html
import json
import re
from pathlib import Path
from typing import Any

DEFAULT_GRAMMAR_DIR = Path("assets/data/grammar")
BASE_KEYS = frozenset(
    {
        "unitId",
        "title",
        "category",
        "level",
        "kind",
        "coreConcept",
        "contrastMatrix",
        "formulas",
        "commonTraps",
        "microLessons",
        "exercises",
    }
)

MAX_CORE_CONCEPT_CHARS = 380
MAX_FORMULA_CHARS = 140
MAX_EXTRA_GUIDE_CHARS = 650

# Hand-crafted 1-screen core maps (<= 380 plain-text chars, zero acronyms).
CORE_CONCEPT_MAPS: dict[str, str] = {
    "unit-01-tenses": (
        "<b>Nguyên lý chọn thì:</b> Xác định mốc thời gian trước khi chia động từ.<br/>"
        "• <b>Quá khứ đơn vs Hiện tại hoàn thành:</b> Có mốc rõ → Quá khứ đơn; kéo dài tới nay → Hiện tại hoàn thành.<br/>"
        "• <b>Mệnh đề thời gian tương lai:</b> Sau <code>when, before, as soon as, until</code> dùng Hiện tại đơn.<br/>"
        "• <b>Động từ trạng thái:</b> <code>be, know, own, like</code> không chia tiếp diễn."
    ),
    "unit-02-passive-voice": (
        "<b>Nguyên lý bị động:</b> Nhìn tân ngữ sau chỗ trống để quyết định Chủ động hay Bị động.<br/>"
        "• <b>Công thức gốc:</b> <code>be + V3/ed</code> (giữ nguyên thì của câu gốc).<br/>"
        "• <b>Mẹo TOEIC:</b> Sau chỗ trống không có tân ngữ hoặc có <code>by</code> → ưu tiên Bị động.<br/>"
        "• <b>Ngoại lệ:</b> Nội động từ (<code>happen, arrive, occur</code>) không chia bị động."
    ),
    "unit-03-nouns-and-demonstratives": (
        "<b>Nguyên lý danh từ:</b> Phân biệt đếm được hay không đếm được trước khi chọn mạo từ và lượng từ.<br/>"
        "• <b>Đếm được số ít:</b> Bắt buộc đi kèm từ hạn định (<code>a/an, the, my, this</code>).<br/>"
        "• <b>Không đếm được:</b> Không thêm <code>s/es</code>, luôn chia động từ số ít.<br/>"
        "• <b>Chỉ định:</b> <code>this/that</code> (+ số ít), <code>these/those</code> (+ số nhiều)."
    ),
    "unit-04-personal-reflexive-pronouns": (
        "<b>Nguyên lý đại từ:</b> Xác định đúng vị trí cú pháp của chỗ trống trong câu.<br/>"
        "• <b>Đứng trước động từ:</b> Dùng đại từ chủ ngữ (<code>he, she, they</code>).<br/>"
        "• <b>Sau động từ / giới từ:</b> Dùng tân ngữ (<code>him, her, them</code>).<br/>"
        "• <b>Trước danh từ:</b> Tính từ sở hữu (<code>my, their</code>); đứng một mình → đại từ sở hữu.<br/>"
        "• <b>Nhấn mạnh / trùng chủ ngữ:</b> Đại từ phản thân (<code>-self/-selves</code>)."
    ),
    "unit-05-quantifiers-and-determiners": (
        "<b>Nguyên lý lượng từ:</b> Nhìn danh từ phía sau để loại nhanh đáp án sai loại.<br/>"
        "• <b>Số ít:</b> <code>each, every, another</code>.<br/>"
        "• <b>Số nhiều:</b> <code>many, few, several, other</code>.<br/>"
        "• <b>Không đếm được:</b> <code>much, little, a great deal of</code>.<br/>"
        "• <b>Dùng chung:</b> <code>some, any, all, most, plenty of</code> (chia động từ theo danh từ sau)."
    ),
    "unit-06-relative-clauses": (
        "<b>Nguyên lý mệnh đề quan hệ:</b> Nối 2 câu bằng cách nhìn danh từ đứng trước và vị trí sau chỗ trống.<br/>"
        "• <b>Người:</b> <code>who</code> (+ động từ), <code>whom</code> (+ chủ ngữ + động từ).<br/>"
        "• <b>Vật / Sở hữu:</b> <code>which</code> cho vật; <code>whose + danh từ</code> cho sở hữu.<br/>"
        "• <b>Rút gọn:</b> Chủ động dùng <code>V-ing</code>, bị động dùng <code>V3/ed</code>."
    ),
    "unit-07-gerunds-and-infinitives": (
        "<b>Nguyên lý dạng động từ:</b> Học thuộc động từ chính phía trước quyết định theo sau là <code>V-ing</code> hay <code>to V0</code>.<br/>"
        "• <b>Sau giới từ / làm chủ ngữ:</b> Luôn dùng <code>V-ing</code>.<br/>"
        "• <b>Chỉ mục đích / sau tính từ:</b> Dùng <code>to V0</code>.<br/>"
        "• <b>Cẩn thận <code>to</code> là giới từ:</b> <code>look forward to, be committed to + V-ing</code>."
    ),
    "unit-08-subject-verb-agreement": (
        "<b>Nguyên lý hòa hợp chủ - vị:</b> Tìm đúng chủ ngữ chính, bỏ qua cụm giới từ xen giữa.<br/>"
        "• <b>Chủ ngữ số ít:</b> Danh từ không đếm được, <code>V-ing</code>, <code>to V0</code>, <code>each/every</code>.<br/>"
        "• <b>Cấu trúc <code>of</code>:</b> <code>A number of</code> (+ số nhiều), <code>The number of</code> (+ số ít).<br/>"
        "• <b>Chủ ngữ kép:</b> <code>either...or / neither...nor</code> chia theo danh từ gần động từ nhất."
    ),
    "unit-09-word-form-nouns": (
        "<b>Nguyên lý từ loại (Danh từ):</b> Chọn danh từ theo dấu hiệu đứng trước và sau chỗ trống.<br/>"
        "• <b>Sau mạo từ, sở hữu, tính từ, giới từ:</b> Ưu tiên danh từ thuần.<br/>"
        "• <b>Khi sau chỗ trống có tân ngữ:</b> Cân nhắc danh động từ (<code>V-ing</code>).<br/>"
        "• <b>Đuôi phổ biến:</b> <code>-tion, -ment, -ness, -ity, -ance, -ence</code>."
    ),
    "unit-10-word-form-verbs-adjectives": (
        "<b>Nguyên lý Động từ & Tính từ:</b> Kiểm tra câu đã có động từ chính chưa.<br/>"
        "• <b>Thiếu động từ chính:</b> Chia động từ đúng thì, chủ động/bị động.<br/>"
        "• <b>Trước danh từ / sau <code>be</code> & động từ trạng thái:</b> Chọn tính từ.<br/>"
        "• <b>Phân từ làm tính từ:</b> <code>V-ing</code> (gây cảm giác), <code>V3/ed</code> (bị tác động)."
    ),
    "unit-11-word-form-adverbs-comparisons": (
        "<b>Nguyên lý Trạng từ & So sánh:</b> Trạng từ bổ nghĩa cho động từ, tính từ hoặc cả câu.<br/>"
        "• <b>Đuôi phổ biến:</b> Đa số trạng từ kết thúc bằng <code>-ly</code> (lưu ý ngoại lệ <code>friendly, costly</code> là tính từ).<br/>"
        "• <b>So sánh hơn:</b> Có <code>than</code> → <code>-er / more</code>.<br/>"
        "• <b>So sánh nhất:</b> Có <code>the</code> + phạm vi → <code>-est / most</code>."
    ),
    "unit-12-prepositions": (
        "<b>Nguyên lý giới từ:</b> Sau giới từ là danh từ, cụm danh từ hoặc <code>V-ing</code> (không là mệnh đề).<br/>"
        "• <b>Thời gian:</b> <code>at</code> (giờ), <code>on</code> (ngày/thứ), <code>in</code> (tháng/năm/mùa).<br/>"
        "• <b>Hạn chót vs khoảng thời gian:</b> <code>by</code> (trước hạn), <code>until</code> (kéo dài tới).<br/>"
        "• <b>Cụm cố định:</b> Học theo cụm (<code>in charge of, due to, prior to</code>)."
    ),
    "unit-13-conjunctions-and-connectors": (
        "<b>Nguyên lý từ nối:</b> Nhìn cấu trúc sau chỗ trống trước, rồi mới xét nghĩa.<br/>"
        "• <b>Liên từ + mệnh đề (S + V):</b> <code>although, because, while, unless</code>.<br/>"
        "• <b>Giới từ + cụm danh từ:</b> <code>despite, because of, during</code>.<br/>"
        "• <b>Trạng từ liên kết:</b> Đứng sau dấu chấm hoặc dấu chấm phẩy, theo sau có dấu phẩy (<code>However,</code>)."
    ),
    "unit-14-conditionals-and-inversion": (
        "<b>Nguyên lý câu điều kiện:</b> Ghép đúng cặp thì giữa mệnh đề <code>If</code> và mệnh đề chính.<br/>"
        "• <b>Loại 1 (có thật):</b> <code>If + Hiện tại đơn, will + V0</code>.<br/>"
        "• <b>Loại 2 (giả định hiện tại):</b> <code>If + Quá khứ đơn/were, would + V0</code>.<br/>"
        "• <b>Loại 3 (trái quá khứ):</b> <code>If + had V3, would have V3</code>.<br/>"
        "• <b>Đảo ngữ bỏ <code>If</code>:</b> Đưa <code>Should / Were / Had</code> lên đầu câu."
    ),
    "unit-15-listening-part-1": (
        "<b>Nguyên lý nghe Part 1:</b> Loại bẫy dựa trên chủ thể và trạng thái trong tranh.<br/>"
        "• <b>Tranh có người:</b> Nghe kỹ động từ hành động (<code>is holding, are looking</code>).<br/>"
        "• <b>Tranh vật / cảnh:</b> Cảnh giác bẫy <code>being + V3</code> nếu không có người tác động.<br/>"
        "• <b>Mẹo:</b> Nắm danh từ chỉ đồ vật xung quanh và giới từ vị trí."
    ),
    "unit-16-listening-part-2": (
        "<b>Nguyên lý nghe Part 2:</b> Bắt buộc nghe 1–2 từ đầu tiên của câu hỏi.<br/>"
        "• <b>Câu hỏi thông tin:</b> <code>Who / When / Where / Why / How</code> → loại ngay đáp án <code>Yes/No</code>.<br/>"
        "• <b>Bẫy phổ biến:</b> Lặp từ hoặc đồng âm gần giống thường là đáp án sai.<br/>"
        "• <b>Đáp án đúng:</b> Thường trả lời gián tiếp hoặc đổi cách diễn đạt."
    ),
    "unit-17-modal-verbs-and-perfect": (
        "<b>Nguyên lý động từ khuyết thiếu:</b> Xác định mốc thời gian để chọn dạng hiện tại hay quá khứ.<br/>"
        "• <b>Hiện tại / Tương lai:</b> <code>modal + V0</code> (chủ động) hoặc <code>modal + be + V3</code> (bị động).<br/>"
        "• <b>Suy đoán / đánh giá quá khứ:</b> <code>modal + have + V3/ed</code>.<br/>"
        "• <b>Lưu ý:</b> Động từ khuyết thiếu không thêm <code>s/es</code> hay <code>to</code>."
    ),
    "unit-18-articles": (
        "<b>Nguyên lý mạo từ:</b> Xác định danh từ đã xác định hay chưa và dựa vào âm đầu.<br/>"
        "• <b><code>a / an</code>:</b> Danh từ đếm được số ít, nhắc lần đầu (chọn theo âm nguyên âm/phụ âm).<br/>"
        "• <b><code>the</code>:</b> Đã nhắc trước, duy nhất hoặc có cụm xác định theo sau.<br/>"
        "• <b>Không mạo từ:</b> Danh từ số nhiều/không đếm được nói chung."
    ),
    "unit-19-noun-clauses": (
        "<b>Nguyên lý mệnh đề danh ngữ:</b> Cả mệnh đề đóng vai trò như 1 danh từ (chủ ngữ hoặc tân ngữ).<br/>"
        "• <b><code>that</code> vs <code>what</code>:</b> Sau <code>that</code> là mệnh đề đủ; sau <code>what</code> thiếu chủ ngữ hoặc tân ngữ.<br/>"
        "• <b>Nghi vấn:</b> <code>whether / if</code> nghĩa là \"liệu rằng\".<br/>"
        "• <b>Trật tự từ:</b> Luôn giữ dạng khẳng định <code>S + V</code>, không đảo trợ động từ."
    ),
    "unit-20-questions-and-tags": (
        "<b>Nguyên lý câu hỏi & câu hỏi đuôi:</b> Phân biệt câu hỏi trực tiếp và mệnh đề lồng ghép.<br/>"
        "• <b>Câu hỏi gián tiếp:</b> Không đảo ngữ ở mệnh đề sau (<code>where he lives</code>).<br/>"
        "• <b>Câu hỏi đuôi:</b> Đảo cực tính (khẳng định ↔ phủ định) theo trợ động từ chính.<br/>"
        "• <b>Bẫy:</b> Từ bán phủ định (<code>seldom, rarely, hardly</code>) → đuôi khẳng định."
    ),
    "unit-21-parallel-structure": (
        "<b>Nguyên lý cấu trúc song song:</b> Các thành phần nối bằng liên từ phải cùng từ loại và cùng dạng.<br/>"
        "• <b>Liên từ đơn:</b> <code>and, but, or</code> nối danh từ với danh từ, động từ với động từ.<br/>"
        "• <b>Liên từ cặp:</b> <code>both...and, either...or, neither...nor, not only...but also</code>.<br/>"
        "• <b>So sánh:</b> Hai vế so sánh phải đồng nhất cấu trúc."
    ),
    "unit-22-causative-verbs": (
        "<b>Nguyên lý thể cầu khiến:</b> Xác định tân ngữ tự làm (chủ động) hay bị tác động (bị động).<br/>"
        "• <b>Chủ động:</b> <code>have / make / let + người + V0</code>; <code>get + người + to V0</code>.<br/>"
        "• <b>Bị động:</b> <code>have / get + vật + V3/ed</code>.<br/>"
        "• <b>Bị động của <code>make</code>:</b> <code>be made to + V0</code>."
    ),
    "unit-23-subjunctive-mood": (
        "<b>Nguyên lý thể giả định:</b> Dùng trong mệnh đề diễn tả yêu cầu, đề xuất hoặc ước muốn trái thực tế.<br/>"
        "• <b>Giả định mệnh lệnh:</b> Sau <code>suggest, require, essential + that + S + V0</code> (luôn nguyên mẫu).<br/>"
        "• <b>Ước / giá như:</b> Lùi 1 thì so với thực tế (hiện tại → quá khứ đơn / <code>were</code>).<br/>"
        "• <b>Cấu trúc hay gặp:</b> <code>It is time + S + V2/ed</code>, <code>would rather + S + V2/ed</code>."
    ),
    "unit-24-inversion-and-cleft": (
        "<b>Nguyên lý đảo ngữ & câu chẻ:</b> Nhấn mạnh bằng cách đưa từ phủ định hoặc thành phần trọng tâm lên đầu.<br/>"
        "• <b>Trạng từ phủ định đầu câu:</b> <code>Never, Rarely, Seldom, Not only + trợ động từ + S + V</code>.<br/>"
        "• <b>Nhóm <code>Only / Not until</code>:</b> Đảo ngữ ở mệnh đề chính phía sau.<br/>"
        "• <b>Câu chẻ:</b> <code>It is/was + [trọng tâm] + that/who + phần còn lại</code>."
    ),
    "unit-25-participles-phrasal-collocations": (
        "<b>Nguyên lý phân từ & cụm cố định:</b> Kết hợp ngữ pháp nhanh và nghĩa thực chiến TOEIC.<br/>"
        "• <b>Phân từ bổ nghĩa:</b> <code>V-ing</code> mang nghĩa chủ động; <code>V3/ed</code> mang nghĩa bị động.<br/>"
        "• <b>Cụm động từ:</b> Lưu ý tân ngữ đại từ luôn đặt giữa động từ và tiểu từ.<br/>"
        "• <b>Cụm hay ra:</b> <code>be committed to, prior to, meet a deadline, place an order</code>."
    ),
}

# Crisp <= 650 plain-text char cheat guides for the 4 units with extraGuides.
EXTRA_GUIDE_MAPS: dict[str, dict[str, str]] = {
    "unit-01-tenses": {
        "irregularVerbsGuide": (
            "<b>Nhóm động từ bất quy tắc hay gặp nhất TOEIC:</b><br/>"
            "• <b>Giữ nguyên 3 cột:</b> cost-cost-cost, cut-cut-cut, put-put-put, set-set-set, shut-shut-shut.<br/>"
            "• <b>Cột 2 = Cột 3:</b> build-built, buy-bought, hold-held, keep-kept, leave-left, lose-lost, make-made, meet-met, pay-paid, send-sent, spend-spent, teach-taught, win-won.<br/>"
            "• <b>Khác 3 cột:</b> begin-began-begun, break-broke-broken, choose-chose-chosen, do-did-done, drive-drove-driven, give-gave-given, go-went-gone, know-knew-known, rise-rose-risen, see-saw-seen, speak-spoke-spoken, take-took-taken, write-wrote-written."
        )
    },
    "unit-07-gerunds-and-infinitives": {
        "gerundsInfinitivesGuide": (
            "<b>Bảng rút gọn V-ing vs to V0 hay gặp TOEIC:</b><br/>"
            "• <b>+ V-ing:</b> avoid, consider, delay, deny, enjoy, finish, keep, mention, mind, postpone, practice, recommend, risk, suggest.<br/>"
            "• <b>+ to V0:</b> afford, agree, arrange, decide, demand, expect, fail, intend, manage, offer, plan, promise, refuse, seem, wish.<br/>"
            "• <b>+ Tân ngữ + to V0:</b> advise, allow, ask, enable, encourage, invite, permit, remind, require, tell, warn.<br/>"
            "• <b>Cụm \"to\" là giới từ (+ V-ing):</b> look forward to, object to, be committed to, be dedicated to, be used to, contribute to."
        )
    },
    "unit-09-word-form-nouns": {
        "nounVerbDualListGuide": (
            "<b>Từ vừa là Danh từ vừa là Động từ (cần xét vị trí):</b><br/>"
            "• <b>Kinh doanh:</b> order, offer, plan, profit, purchase, report, request, return, review, schedule, supply, support, transfer, update, value.<br/>"
            "• <b>Vận hành & nhân sự:</b> access, address, contact, control, cost, damage, delay, design, estimate, exchange, guarantee, increase, decrease, measure, notice, permit, process, record, refund, repair.<br/>"
            "• <b>Mẹo chọn:</b> Sau mạo từ/sở hữu/tính từ/giới từ → danh từ; sau chủ ngữ/trợ động từ/to → động từ."
        )
    },
    "unit-11-word-form-adverbs-comparisons": {
        "adjAdvDualListGuide": (
            "<b>Cặp tính từ / trạng từ dễ nhầm trong TOEIC:</b><br/>"
            "• <b>Tính từ có đuôi -ly:</b> friendly, costly, timely, likely, daily, weekly, monthly, yearly, elderly, orderly.<br/>"
            "• <b>Trạng từ không đổi dạng:</b> fast, hard, late, early, high, near, straight.<br/>"
            "• <b>Đổi nghĩa khi thêm -ly:</b> hard (chăm chỉ) vs hardly (hầu như không); late (trễ) vs lately (gần đây); near (gần) vs nearly (suýt/gần như); high (cao) vs highly (rất/đánh giá cao)."
        )
    },
}

# Hand-crafted <code> formulas for Unit 17-25 (all <= 140 plain-text chars).
FORMULA_OVERRIDES: dict[str, dict[str, str]] = {
    "unit-17-modal-verbs-and-perfect": {
        "modalBaseForms": "<code>S + modal + V0</code> (chủ động) · <code>S + modal + be + V3/ed</code> (bị động) — không thêm s/es/to",
        "obligationAndAbility": "<code>must / have to + V0</code> (bắt buộc) · <code>should / ought to + V0</code> (lời khuyên) · <code>can / could + V0</code> (khả năng)",
        "modalPerfectDeduction": "<code>must have + V3/ed</code> (chắc chắn đã) · <code>might / could have + V3/ed</code> (có thể đã) · <code>can't have + V3/ed</code> (không thể đã)",
        "modalPerfectEvaluation": "<code>should have + V3/ed</code> (đáng lẽ nên) · <code>shouldn't have + V3/ed</code> (lẽ ra không nên) · <code>needn't have + V3/ed</code> (không cần)",
    },
    "unit-18-articles": {
        "aVsAnSoundRule": "<code>a + phụ âm</code> (a university, a year) · <code>an + nguyên âm</code> (an hour, an MBA, an order)",
        "theIdentificationTriggers": "<code>the + N</code> khi đã nhắc trước, duy nhất, so sánh nhất, số thứ tự hoặc có cụm <code>of / mệnh đề quan hệ</code> theo sau",
        "zeroArticlePatterns": "Không dùng mạo từ trước <code>danh từ số nhiều / không đếm được</code> nói chung, bữa ăn, môn thể thao, ngôn ngữ",
        "singularCountableLock": "<code>Danh từ đếm được số ít</code> bắt buộc có <code>a/an, the, my/your/their, this/that</code> đứng trước",
    },
    "unit-19-noun-clauses": {
        "nounClausePositions": "Làm chủ ngữ: <code>[That/What + S + V] + V ít</code> · Làm tân ngữ: <code>S + V + [that/what/whether + S + V]</code>",
        "whatVsThatRule": "<code>that + mệnh đề đủ</code> (S + V + O) · <code>what + mệnh đề thiếu</code> (thiếu S hoặc O)",
        "whetherVsIfRule": "<code>whether + S + V (or not)</code> dùng mọi vị trí (chủ ngữ, sau giới từ, trước to V0) · <code>if</code> chỉ sau động từ",
        "wordOrderAndAgreement": "Trật tự trần thuật <code>từ nối + S + V</code> (không đảo trợ động từ) · Mệnh đề làm chủ ngữ chia động từ số ít",
    },
    "unit-20-questions-and-tags": {
        "directVsIndirectOrder": "Trực tiếp: <code>Wh- + trợ động từ + S + V?</code> · Gián tiếp: <code>Could you tell me + Wh- + S + V?</code>",
        "subjectVsObjectQuestions": "Hỏi chủ ngữ: <code>Who/What + V (số ít) + O?</code> · Hỏi tân ngữ: <code>Who/What + do/does/did + S + V0?</code>",
        "standardTagQuestion": "<code>Khẳng định, phủ định + đại từ?</code> · <code>Phủ định, khẳng định + đại từ?</code> (cùng thì & trợ động từ)",
        "specialTagExceptions": "<code>I am…, aren't I?</code> · <code>Let's…, shall we?</code> · <code>Mệnh lệnh…, will you?</code> · <code>hardly/seldom → đuôi khẳng định</code>",
    },
    "unit-21-parallel-structure": {
        "fanboysParity": "<code>A, B, and/but/or C</code> — cùng từ loại, cùng thì và cùng dạng (<code>V-ing / to V0 / danh từ / tính từ</code>)",
        "correlativeSymmetry": "<code>both A and B</code> · <code>either A or B</code> · <code>neither A nor B</code> · <code>not only A but also B</code> (đối xứng 2 vế)",
        "comparativeParallelism": "<code>more/less A than B</code> · <code>as A as B</code> · <code>the same A as B</code> — so sánh cùng cấp (dùng <code>that/those of</code>)",
        "prepositionAndVoiceParity": "Giữ đồng nhất <code>giới từ + danh từ</code> và đồng nhất <code>chủ động / bị động</code> giữa các vế nối",
    },
    "unit-22-causative-verbs": {
        "activeBareInfinitive": "<code>have / make / let + người + V0</code> (nhờ / bắt / cho phép ai tự làm gì)",
        "activeToInfinitive": "<code>get + người + to V0</code> · <code>help + người + (to) V0</code> (thuyết phục / giúp ai làm gì)",
        "passiveCausative": "<code>have / get + vật + V3/ed</code> (thuê/nhờ dịch vụ làm xong việc gì lên vật)",
        "passiveMakeAndLet": "<code>S + be made to + V0</code> (bị bắt làm gì) · <code>S + be allowed to + V0</code> (được phép; không dùng be let)",
    },
    "unit-23-subjunctive-mood": {
        "mandativeSubjunctive": "<code>suggest / require / insist / essential + that + S + (should) V0</code> (luôn nguyên mẫu, mọi chủ ngữ)",
        "wishAndIfOnly": "Ước hiện tại: <code>wish + S + V2/were</code> · Ước quá khứ: <code>wish + S + had V3</code> · Ước tương lai: <code>would V0</code>",
        "wouldRatherAndTime": "<code>It is (high) time + S + V2/ed</code> · <code>would rather + S + V2/ed</code> (hiện tại) hoặc <code>had V3</code> (quá khứ)",
        "asIfAndAsThough": "<code>as if / as though + S + V2/were</code> (giả định hiện tại) · <code>+ had V3</code> (giả định quá khứ)",
    },
    "unit-24-inversion-and-cleft": {
        "negativeAdverbsInversion": "<code>Never / Rarely / Seldom / Little / Hardly + trợ động từ + S + V</code>",
        "correlativeNegativeInversion": "<code>Not only + trợ động từ + S + V, but also…</code> · <code>No sooner had + S + V3 than + S + V2</code>",
        "onlyAndNotUntilInversion": "<code>Only after/when/by + cụm + trợ động từ + S + V</code> · <code>Not until + mốc/S+V + trợ động từ + S + V</code>",
        "cleftSentences": "<code>It is/was + [trọng tâm] + that/who + phần còn lại</code> · <code>What + S + V + is/was + [trọng tâm]</code>",
    },
    "unit-25-participles-phrasal-collocations": {
        "participleModifiersAndReduction": "<code>V-ing</code> (chủ động, đang diễn ra / gây cảm giác) · <code>V3/ed</code> (bị động, đã hoàn tất / bị tác động)",
        "phrasalVerbPlacement": "<code>V + đại từ tân ngữ + tiểu từ</code> (call it off) · <code>V + tiểu từ + cụm danh từ dài</code> (turn down the offer)",
        "toPrepositionCollocations": "<code>look forward to / be committed to / object to / prior to + V-ing / N</code> (<code>to</code> là giới từ)",
        "coreToeicVerbCollocations": "<code>meet a deadline</code> · <code>place an order</code> · <code>reach an agreement</code> · <code>take effect</code> · <code>make a decision</code>",
    },
}

# Specific Vietnamese titles replacing the 26 generic fallback micro-lesson titles.
MICRO_LESSON_TITLE_OVERRIDES: dict[str, str] = {
    "unit-07-gerunds-and-infinitives-ml-01": "Danh động từ (V-ing) sau động từ & giới từ",
    "unit-07-gerunds-and-infinitives-ml-02": "Động từ nguyên mẫu (to V0) & cấu trúc mục đích",
    "unit-07-gerunds-and-infinitives-ml-03": "Động từ đi kèm tân ngữ + to V0",
    "unit-07-gerunds-and-infinitives-ml-04": "Cụm \"to\" là giới từ bắt buộc + V-ing",
    "unit-07-gerunds-and-infinitives-ml-05": "Động từ đổi nghĩa giữa V-ing và to V0",
    "unit-08-subject-verb-agreement-ml-01": "Hòa hợp chủ - vị với cụm giới từ & \"of\"",
    "unit-08-subject-verb-agreement-ml-04": "Chủ ngữ số ít, V-ing và danh từ không đếm được",
    "unit-15-listening-part-1-ml-03": "Giới từ vị trí & đồ vật quanh tranh",
    "unit-16-listening-part-2-ml-02": "Câu hỏi thông tin (Who / When / Where)",
    "unit-16-listening-part-2-ml-03": "Câu hỏi Why / How & cách trả lời gián tiếp",
    "unit-16-listening-part-2-ml-04": "Câu hỏi Yes/No & câu hỏi lựa chọn (Or)",
    "unit-16-listening-part-2-ml-05": "Câu trần thuật, đề nghị & câu hỏi đuôi",
    "unit-17-modal-verbs-and-perfect-ml-03": "Nghĩa vụ, lời khuyên & khả năng (must / should / can)",
    "unit-17-modal-verbs-and-perfect-ml-04": "Suy đoán & đánh giá quá khứ (have + V3/ed)",
    "unit-18-articles-ml-03": "Quy tắc không dùng mạo từ (Zero Article)",
    "unit-18-articles-ml-04": "Khóa mạo từ cho danh từ đếm được số ít",
    "unit-21-parallel-structure-ml-03": "Liên từ cặp đối xứng (both / either / neither)",
    "unit-21-parallel-structure-ml-04": "Cấu trúc song song trong câu so sánh",
    "unit-22-causative-verbs-ml-03": "Phân biệt have / make / let / get chủ động",
    "unit-22-causative-verbs-ml-04": "Thể bị động cầu khiến & be made to V0",
    "unit-23-subjunctive-mood-ml-03": "Câu ước (Wish) & It is time / Would rather",
    "unit-23-subjunctive-mood-ml-04": "Cấu trúc giả định As if / As though",
    "unit-24-inversion-and-cleft-ml-03": "Đảo ngữ với Only / Not until ở đầu câu",
    "unit-24-inversion-and-cleft-ml-04": "Câu chẻ nhấn mạnh (It is… that / What…)",
    "unit-25-participles-phrasal-collocations-ml-03": "Cụm động từ & vị trí tân ngữ đại từ",
    "unit-25-participles-phrasal-collocations-ml-04": "Cụm cố định (Collocations) trọng tâm TOEIC",
}


def _strip_html(text: str) -> str:
    clean = html.unescape(re.sub(r"<[^>]+>", " ", text or ""))
    return re.sub(r"\s+", " ", clean).strip()


def _truncate_clean(text: str, max_chars: int) -> str:
    plain = _strip_html(text)
    if len(plain) <= max_chars:
        return text.strip()
    cut = plain[: max_chars - 1].rstrip()
    # Try cutting at last sentence/clause separator for readability.
    for sep in (" | ", "; ", ". ", ", ", " "):
        idx = cut.rfind(sep)
        if idx >= max_chars // 2:
            cut = cut[:idx].rstrip(" ,;:-•")
            break
    return cut + "…"


def condense_formula(value: str, max_chars: int = MAX_FORMULA_CHARS) -> str:
    """Shorten a formula entry while preserving core syntax and clean endings."""
    plain = _strip_html(value)
    if len(plain) <= max_chars:
        return value.strip()

    # Keep first concise line/segment before long explanation blocks.
    raw = re.sub(r"<br\s*/?>", "\n", value or "", flags=re.I)
    raw = re.sub(r"<[^>]+>", "", raw)
    raw = html.unescape(raw).strip()
    parts = [p.strip() for p in re.split(r"[\n|•]+", raw) if p.strip()]
    if parts:
        # Remove long Vietnamese example clauses starting with "(VD:" / "VD:" / "Ví dụ:"
        cleaned_parts: list[str] = []
        for p in parts:
            p = re.sub(r"\s*\((?:VD|Ví dụ|e\.g\.|Ex)[:\s][^)]*\)", "", p, flags=re.I)
            p = re.sub(r"\s*(?:VD|Ví dụ):\s.*$", "", p, flags=re.I)
            p = re.sub(r"\s+", " ", p).strip(" .;-–")
            if p:
                cleaned_parts.append(p)
        joined = " · ".join(cleaned_parts)
        if len(joined) <= max_chars:
            return joined
        # Progressively pack segments that fit cleanly within max_chars
        acc: list[str] = []
        for p in cleaned_parts:
            candidate = " · ".join(acc + [p])
            if len(candidate) <= max_chars:
                acc.append(p)
            else:
                break
        if acc:
            return " · ".join(acc)
        return _truncate_clean(cleaned_parts[0], max_chars)
    return _truncate_clean(value, max_chars)


def condense_unit(unit: dict[str, Any]) -> dict[str, Any]:
    """Return a condensed copy of [unit] satisfying all length caps."""
    out = dict(unit)
    uid = str(out.get("unitId") or "")

    if uid in CORE_CONCEPT_MAPS:
        out["coreConcept"] = CORE_CONCEPT_MAPS[uid]
    else:
        plain_cc = _strip_html(str(out.get("coreConcept") or ""))
        if len(plain_cc) > MAX_CORE_CONCEPT_CHARS:
            out["coreConcept"] = f"<b>Ý cốt lõi:</b><br/>{_truncate_clean(plain_cc, MAX_CORE_CONCEPT_CHARS - 12)}"

    formulas = out.get("formulas")
    if isinstance(formulas, dict):
        overrides = FORMULA_OVERRIDES.get(uid, {})
        out["formulas"] = {
            k: overrides.get(k, condense_formula(str(v), MAX_FORMULA_CHARS))
            for k, v in formulas.items()
        }

    micro_lessons = out.get("microLessons")
    if isinstance(micro_lessons, list):
        updated_lessons = []
        for ml in micro_lessons:
            if isinstance(ml, dict) and ml.get("id") in MICRO_LESSON_TITLE_OVERRIDES:
                ml = {**ml, "title": MICRO_LESSON_TITLE_OVERRIDES[ml["id"]]}
            updated_lessons.append(ml)
        out["microLessons"] = updated_lessons

    if uid in EXTRA_GUIDE_MAPS:
        for k, v in EXTRA_GUIDE_MAPS[uid].items():
            if k in out:
                out[k] = v
    else:
        for k in list(out.keys()):
            if k not in BASE_KEYS and isinstance(out[k], str):
                if len(_strip_html(out[k])) > MAX_EXTRA_GUIDE_CHARS:
                    out[k] = _truncate_clean(out[k], MAX_EXTRA_GUIDE_CHARS)

    return out


def main() -> int:
    stats = {"units": 0, "core_before": 0, "core_after": 0, "fm_before": 0, "fm_after": 0, "eg_before": 0, "eg_after": 0}
    for path in sorted(DEFAULT_GRAMMAR_DIR.glob("unit_*.json")):
        data = json.loads(path.read_text(encoding="utf-8"))
        stats["units"] += 1
        stats["core_before"] += len(_strip_html(str(data.get("coreConcept") or "")))
        stats["fm_before"] += sum(len(_strip_html(str(v))) for v in (data.get("formulas") or {}).values())
        stats["eg_before"] += sum(
            len(_strip_html(v)) for k, v in data.items() if k not in BASE_KEYS and isinstance(v, str)
        )

        updated = condense_unit(data)
        stats["core_after"] += len(_strip_html(str(updated.get("coreConcept") or "")))
        stats["fm_after"] += sum(len(_strip_html(str(v))) for v in (updated.get("formulas") or {}).values())
        stats["eg_after"] += sum(
            len(_strip_html(v)) for k, v in updated.items() if k not in BASE_KEYS and isinstance(v, str)
        )

        path.write_text(json.dumps(updated, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(json.dumps(stats, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
