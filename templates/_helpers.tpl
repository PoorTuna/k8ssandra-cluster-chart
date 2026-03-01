{{/* Expand the name of the chart. */}}
{{- define "k8ssandra-cluster.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Create a default fully qualified app name (truncated to 63 chars). */}}
{{- define "k8ssandra-cluster.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/* Chart name and version for the chart label. */}}
{{- define "k8ssandra-cluster.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Standard Kubernetes labels. */}}
{{- define "k8ssandra-cluster.labels" -}}
helm.sh/chart: {{ include "k8ssandra-cluster.chart" . }}
{{ include "k8ssandra-cluster.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: k8ssandra
{{- with .Values.commonLabels }}
{{ toYaml . }}
{{- end }}
{{- end }}

{{/* Selector labels. */}}
{{- define "k8ssandra-cluster.selectorLabels" -}}
app.kubernetes.io/name: {{ include "k8ssandra-cluster.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/* Common annotations. */}}
{{- define "k8ssandra-cluster.annotations" -}}
{{- with .Values.commonAnnotations }}
{{ toYaml . }}
{{- end }}
{{- end }}

{{/* Merge common + resource-specific annotations. */}}
{{- define "k8ssandra-cluster.renderAnnotations" -}}
{{- $merged := dict }}
{{- if .common }}
{{- $merged = merge $merged .common }}
{{- end }}
{{- if .extra }}
{{- $merged = merge $merged .extra }}
{{- end }}
{{- if $merged }}
{{ toYaml $merged }}
{{- end }}
{{- end }}
