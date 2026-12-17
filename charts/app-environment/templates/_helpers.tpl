{{- define "appenv.namespace" -}}
{{ .Values.appName }}-{{ .Values.environment }}
{{- end -}}

{{/* Labels on every object. The cost labels are what the FinOps view groups by. */}}
{{- define "appenv.labels" -}}
app.kubernetes.io/name: {{ .Values.appName }}
app.kubernetes.io/part-of: app-environment
platform.example/team: {{ .Values.team | quote }}
platform.example/environment: {{ .Values.environment | quote }}
platform.example/cost-center: {{ .Values.costCenter | quote }}
platform.example/template-version: {{ .Chart.Version | quote }}
{{- end -}}

{{/* ResourceQuota profiles. Production gets twice the compute of the same size. */}}
{{- define "appenv.quota" -}}
{{- $profiles := dict
  "small"  (dict "cpu" 2 "memory" 4 "pods" 20)
  "medium" (dict "cpu" 4 "memory" 8 "pods" 40)
  "large"  (dict "cpu" 8 "memory" 16 "pods" 80) -}}
{{- $p := get $profiles .Values.size -}}
{{- $m := ternary 2 1 (eq .Values.environment "prod") -}}
requests.cpu: {{ mul $p.cpu $m | quote }}
requests.memory: {{ printf "%dGi" (mul $p.memory $m) | quote }}
limits.cpu: {{ mul $p.cpu $m 2 | quote }}
limits.memory: {{ printf "%dGi" (mul $p.memory $m 2) | quote }}
pods: {{ mul $p.pods $m | quote }}
persistentvolumeclaims: "10"
{{- end -}}
