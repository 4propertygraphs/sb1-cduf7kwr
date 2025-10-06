import React from 'react';
import { Home, Plus } from 'lucide-react';
import { Link } from 'react-router-dom';

export default function Lettings() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-slate-900">Lettings & Tenancies</h1>
          <p className="text-slate-600 mt-1">Manage rental properties and tenancy agreements</p>
        </div>
        <Link
          to="/lettings/new"
          className="flex items-center px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors font-medium"
        >
          <Plus className="w-5 h-5 mr-2" />
          New Tenancy
        </Link>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-12 text-center">
        <Home className="w-16 h-16 text-slate-300 mx-auto mb-4" />
        <h3 className="text-lg font-medium text-slate-900 mb-2">Lettings Module</h3>
        <p className="text-slate-600">
          Tenancy management and rent tracking coming soon
        </p>
      </div>
    </div>
  );
}
