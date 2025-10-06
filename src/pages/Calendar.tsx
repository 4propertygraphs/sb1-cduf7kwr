import React from 'react';
import { Calendar as CalendarIcon, Plus } from 'lucide-react';
import { Link } from 'react-router-dom';

export default function Calendar() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-slate-900">Calendar & Appointments</h1>
          <p className="text-slate-600 mt-1">View and manage your appointments</p>
        </div>
        <Link
          to="/calendar/new"
          className="flex items-center px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors font-medium"
        >
          <Plus className="w-5 h-5 mr-2" />
          New Appointment
        </Link>
      </div>

      <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-12 text-center">
        <CalendarIcon className="w-16 h-16 text-slate-300 mx-auto mb-4" />
        <h3 className="text-lg font-medium text-slate-900 mb-2">Calendar Module</h3>
        <p className="text-slate-600">
          Full calendar and appointment management coming soon
        </p>
      </div>
    </div>
  );
}
