import React from 'react';
import { useAuth, Select } from '../ui';

export const PROMOTER_SEL = 'promoter:profiles!promoter_id(full_name, phone)';

export function PromoterFilter({ value, onChange }) {
  const { promoters } = useAuth();
  return (
    <div className="w-48">
      <Select value={value} onChange={(e) => onChange(e.target.value)}
        options={[['all', 'كل المروجين'], ...promoters.filter((p) => p.role === 'promoter').map((p) => [p.id, p.full_name])]} />
    </div>
  );
}

export function StatusFilter({ value, onChange, options }) {
  return (
    <div className="w-40">
      <Select value={value} onChange={(e) => onChange(e.target.value)} options={[['all', 'كل الحالات'], ...options]} />
    </div>
  );
}

export const PromoterCell = ({ r }) => (
  <div>
    <div className="font-bold">{r.promoter?.full_name || '—'}</div>
    <div className="text-slate-400">{r.promoter?.phone}</div>
  </div>
);
