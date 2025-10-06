import React from 'react';
import { Mail, Plus } from 'lucide-react';
import { Link } from 'react-router-dom';

export default function Communications() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-slate-900">Communications</h1>
          <p className="text-slate-600 mt-1">Manage email and SMS templates and campaigns</p>
        </div>
        <Link
          to="/communications/new"
          className="flex items-center px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors font-medium"
        >
          <Plus className="w-5 h-5 mr-2" />
          New Campaign
        </Link>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-12 text-center">
        <Mail className="w-16 h-16 text-slate-300 mx-auto mb-4" />
        <h3 className="text-lg font-medium text-slate-900 mb-2">Communications Module</h3>
        <p className="text-slate-600">
          Email and SMS management system coming soon
        </p>
      </div>
    </div>
  );
}
