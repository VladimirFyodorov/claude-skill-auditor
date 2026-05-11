---
name: big-task-implementation-auditor
description: Аудит результата реализации по plan/review/iteration артефактам в implementation/<task>/ с проверкой независимости ролей. Минимум: auditor не должен быть Implementer (иначе нужен явный approve). Предпочтительно auditor не должен совпадать ни с одной предыдущей ролью.
---

# SKILL: big-task-implementation-auditor

Назначение: проверить, что реализация и артефакты пайплайна соответствуют плану, review и гейтам, и оставить аудиторский след.

Рабочие артефакты (ожидаемые):

- `implementation/<task-slug>/plan.md`
- `implementation/<task-slug>/plan_review.md` (если пайплайн использовался полностью)
- `implementation/<task-slug>/iteration-<n>-report.md` (или актуальный iteration report)
- `implementation/<task-slug>/roles.md`

## Inputs (from user)

- Task folder: `<implementation/<task-slug>/`
- Audit target: `iteration-<n> | latest | overall`
- Agent label (required): `<Codex | Claude | Gemini Code Assist | Cloud Code | custom>`
- Audit mode (optional): `strict | normal` (default: `strict`)

## Independence Rules (mandatory)

### Hard rule (minimum)

Auditor **не должен быть Implementer** этой задачи.

- Проверять по `roles.md` (роль `Implementer`, любой artifact).
- Если совпадает:
    - сообщить о конфликте независимости
    - продолжать только после явного approve пользователя
    - ожидаемый формат: `APPROVED SAME-AS-IMPLEMENTER AUDIT`

### Preferred rule (recommended)

Желательно, чтобы auditor не совпадал **ни с одной** предыдущей ролью (`Planner`, `Plan Reviewer`, `Implementer`).

- Если совпадает с `Planner` или `Plan Reviewer`, но не `Implementer`:
    - продолжить можно
    - обязательно пометить audit как `reduced independence`

## Hard Rules

1. **Evidence-based audit**: findings только с evidence (plan/review/report/diff/test results).
2. **No implementation rewrite**: аудит не превращается в новую реализацию.
3. **Coverage-first**: сначала проверка закрытия AC/итерации/гейтов, потом стиль/улучшения.
4. **Role log update is mandatory**: после persistence добавить `Auditor` в `roles.md`.
5. **History is append-only**: не удалять и не переписывать предыдущие audit cycles внутри артефакта; новые результаты только дописывать.
6. **Single current verdict**: в артефакте всегда один актуальный итог ревью в секции `Current Audit Verdict`, при этом история предыдущих циклов сохраняется.

## Audit Procedure (Two-Phase)

### PHASE 1 — Audit findings (no file writes)

1. Проверить роли в `roles.md` и независимость auditor.
2. Прочитать `plan.md`, `plan_review.md` (если есть), целевой `iteration-<n>-report.md`.
3. Проверить минимум:
    - scope итерации не расползся
    - `MUST` findings review учтены или явно отложены
    - coverage matrix / AC status обновлены (если заявлено в отчёте)
    - проверки/верификация соответствуют плану
    - роль/артефактные метки заполнены
4. Выдать findings и verdict.
5. Запросить approve на сохранение аудита.
6. Добавить `NEXT STEP` (recommended): approve persistence audit-артефакта.

### PHASE 2 — Persist audit artifact

Создать:

- Для `target = iteration-<n>` использовать единый файл `implementation/<task-slug>/iteration-<n>-audit.md`.
- Для `target = latest` использовать файл последней итерации: `iteration-<last>-audit.md`.
- Для `target = overall` использовать `implementation/<task-slug>/overall-audit.md`.
- Если файл уже существует, не пересоздавать и не очищать: добавить новый цикл в конец.

Cycle numbering:

- Каждый запуск PHASE 2 для одного и того же audit file = новый цикл (`Cycle 1`, `Cycle 2`, ...).
- Номер цикла определяется по существующим секциям `## Cycle <k>`: следующий = `max(k)+1`.

Обновить:

- `implementation/<task-slug>/roles.md` (append role `Auditor`)
- В конце ответа добавить `NEXT STEP / NEXT SKILL` (recommended), например обновление документации при необходимости.

## Findings Format (strict)

Каждый пункт:

- Finding:
- Evidence:
- Fix:
- Severity: blocker | major | minor

Отдельно вывести:

- `Verdict`: `PASS | PASS WITH RISKS | FAIL`
- `Blocking gaps` (если есть)

## Audit artifact format (mandatory)

```md
# Audit <target>: <Task title>

Metadata

- Task slug: <...>
- Artifact: `<iteration-<n>-audit.md | overall-audit.md>`
- Created by agent: <Agent label>
- Role: Auditor
- Audit target: <...>
- Independence: independent | reduced-independence | same-as-implementer (approved)
- Status: Draft | Approved
- Total cycles: <auto-updated number>
- Last updated: <ISO datetime>

## Current Audit Verdict

- Verdict: PASS | PASS WITH RISKS | FAIL
- Blocking gaps: <none | ...>
- Last cycle: <k>

## Cycle Index

| Cycle | Date | Agent | Verdict         | Blocking gaps |
| ----: | ---- | ----- | --------------- | ------------- |
|     1 | ...  | ...   | PASS WITH RISKS | ...           |
|     2 | ...  | ...   | PASS            | none          |

## Cycle <k>

### Findings

... (strict format)

### Verdict

- PASS | PASS WITH RISKS | FAIL

### Previous Cycle Resolution

| Finding (cycle k-1) | Severity | Status   | Fix applied |
| ------------------- | -------- | -------- | ----------- |
| F-1: ...            | blocker  | resolved | ...         |
| F-2: ...            | major    | persists | ...         |
```

## `roles.md` update (append-only)

Добавить строку:

`| <n> | <Agent label> | Auditor | \`<audit-artifact-name>\` | <target> audit cycle <k> (<verdict>) |`

## Response Format (strict)

### PHASE 1 response

1. `INDEPENDENCE CHECK`
2. `AUDIT FINDINGS`
3. `VERDICT`
4. `APPROVAL REQUEST` (persist audit + append `roles.md`)
5. `NEXT STEP` (recommended)

### PHASE 2 response

1. `FILES UPDATED`
2. `PERSISTED VERDICT`
3. `ROLE LOG UPDATE`
4. `NEXT STEP / NEXT SKILL` (recommended)

## Next-step hint (recommended)

В конце каждого ответа добавляй короткий блок:

- `NEXT STEP:` `<что нужно от пользователя>`
- `NEXT SKILL (optional):` `<если есть следующий шаг в пайплайне>`

Рекомендуемые переходы:

- После PHASE 1: запросить approve на сохранение audit file (`iteration-<n>-audit.md` или `overall-audit.md`) + обновление `roles.md`
- После PHASE 2: предложить `documentation-updater` (если нужно синхронизировать docs по итогам аудита)

## STOP CONDITIONS

- Нет `roles.md` → остановиться (невозможно проверить независимость).
- Нет `plan.md` → остановиться.
- Нет подходящего iteration report (`iteration-<n>-report.md`) при target `iteration-<n>` → остановиться.
- Auditor == Implementer без явного approve → не выполнять audit.
