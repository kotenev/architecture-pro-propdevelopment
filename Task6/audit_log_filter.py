#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import json
import argparse
import sys

def check_secret_access(log_entry):
    try:
        ref = log_entry.get('objectRef', {})
        return ref.get('resource') == 'secrets' and log_entry.get('verb') == 'get'
    except (AttributeError, KeyError):
        return False

def check_kubectl_exec(log_entry):
    try:
        ref = log_entry.get('objectRef', {})
        return log_entry.get('verb') == 'create' and ref.get('subresource') == 'exec'
    except (AttributeError, KeyError):
        return False

def check_privileged_pod_creation(log_entry):
    try:
        ref = log_entry.get('objectRef', {})
        if ref.get('resource') != 'pods':
            return False

        request_object = log_entry.get('requestObject', {})
        if not request_object: return False

        spec = request_object.get('spec', {})
        if not spec: return False

        containers = spec.get('containers', [])
        if not containers: return False

        for container in containers:
            security_context = container.get('securityContext', {})
            if security_context and security_context.get('privileged') is True:
                return True
    except (AttributeError, KeyError, TypeError):
        return False
    return False

def main():
    parser = argparse.ArgumentParser(
        description="Фильтрует лог-файл аудита Kubernetes на предмет подозрительных активностей",
        formatter_class=argparse.RawTextHelpFormatter
    )
    parser.add_argument(
        "logfile",
        help="Путь к файлу аудита Kubernetes (в формате JSON lines)"
    )
    args = parser.parse_args()

    secret_access_events = []
    exec_events = []
    privileged_pod_events = []
    audit_policy_events = []

    try:
        with open(args.logfile, 'r', encoding='utf-8') as f:
            for line in f:
                raw_line = line.strip()
                if not raw_line:
                    continue

                if 'audit-policy' in raw_line.lower():
                    audit_policy_events.append(raw_line)

                try:
                    log_entry = json.loads(raw_line)
                except json.JSONDecodeError:
                    continue

                if check_secret_access(log_entry):
                    secret_access_events.append(log_entry)

                if check_kubectl_exec(log_entry):
                    exec_events.append(log_entry)

                if check_privileged_pod_creation(log_entry):
                    privileged_pod_events.append(log_entry)

    except FileNotFoundError:
        print(f"Ошибка: Файл логов не найден по пути '{args.logfile}'", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"Произошла непредвиденная ошибка: {e}", file=sys.stderr)
        sys.exit(1)

    print("### Поиск доступа к секретам ###\n")
    if secret_access_events:
        for event in secret_access_events:
            print(json.dumps(event, indent=2, ensure_ascii=False))
    else:
        print("События не найдены.\n")

    print("\n### Поиск использования kubectl exec ###\n")
    if exec_events:
        for event in exec_events:
            print(json.dumps(event, indent=2, ensure_ascii=False))
    else:
        print("События не найдены.\n")

    print("\n### Поиск создания привилегированных подов ###\n")
    if privileged_pod_events:
        for event in privileged_pod_events:
            print(json.dumps(event, indent=2, ensure_ascii=False))
    else:
        print("События не найдены.\n")

    print("\n### Поиск удаления или изменения audit policy ###\n")
    if audit_policy_events:
        for event_line in audit_policy_events:
            try:
                parsed_event = json.loads(event_line)
                print(json.dumps(parsed_event, indent=2, ensure_ascii=False))
            except json.JSONDecodeError:
                print(event_line)
    else:
        print("События не найдены.\n")

if __name__ == "__main__":
    main()
