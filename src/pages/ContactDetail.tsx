import React, { useEffect, useState } from 'react';
import { useParams, useNavigate, Link } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import { useAuth } from '../contexts/AuthContext';
import { ArrowLeft, CreditCard as Edit, Mail, Phone, MapPin, Building, Star, Plus, MessageSquare, CheckSquare, Clock, FileText } from 'lucide-react';

interface Contact {
  id: string;
  type: string;
  title: string;
  first_name: string;
  last_name: string;
  email: string;
  phone: string;
  mobile: string;
  address: string;
  city: string;
  postcode: string;
  country: string;
  status: string;
  source: string;
  rating: number;
  company: string;
  position: string;
  notes: string;
  created_at: string;
}

interface Note {
  id: string;
  note: string;
  created_at: string;
  user_id: string;
}

interface Task {
  id: string;
  title: string;
  description: string;
  due_date: string;
  status: string;
  priority: string;
  created_at: string;
}

export default function ContactDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user } = useAuth();
  const [contact, setContact] = useState<Contact | null>(null);
  const [notes, setNotes] = useState<Note[]>([]);
  const [tasks, setTasks] = useState<Task[]>([]);
  const [loading, setLoading] = useState(true);
  const [activeTab, setActiveTab] = useState<'overview' | 'notes' | 'tasks' | 'documents'>(
    'overview'
  );
  const [newNote, setNewNote] = useState('');
  const [addingNote, setAddingNote] = useState(false);

  useEffect(() => {
    if (id) {
      loadContactData();
    }
  }, [id]);

  const loadContactData = async () => {
    try {
      setLoading(true);
      const [contactRes, notesRes, tasksRes] = await Promise.all([
        supabase.from('contacts').select('*').eq('id', id).single(),
        supabase.from('contact_notes').select('*').eq('contact_id', id).order('created_at', { ascending: false }),
        supabase.from('contact_tasks').select('*').eq('contact_id', id).order('due_date', { ascending: true }),
      ]);

      if (contactRes.error) throw contactRes.error;
      setContact(contactRes.data);
      setNotes(notesRes.data || []);
      setTasks(tasksRes.data || []);
    } catch (error) {
      console.error('Error loading contact data:', error);
      alert('Failed to load contact');
      navigate('/contacts');
    } finally {
      setLoading(false);
    }
  };

  const handleAddNote = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newNote.trim()) return;

    setAddingNote(true);
    try {
      const { error } = await supabase.from('contact_notes').insert([
        {
          contact_id: id,
          user_id: user?.id,
          note: newNote,
        },
      ]);

      if (error) throw error;
      setNewNote('');
      await loadContactData();
    } catch (error) {
      console.error('Error adding note:', error);
      alert('Failed to add note');
    } finally {
      setAddingNote(false);
    }
  };

  const getTypeColor = (type: string) => {
    switch (type) {
      case 'buyer':
        return 'bg-blue-100 text-blue-800';
      case 'seller':
        return 'bg-green-100 text-green-800';
      case 'landlord':
        return 'bg-purple-100 text-purple-800';
      case 'tenant':
        return 'bg-orange-100 text-orange-800';
      case 'vendor':
        return 'bg-pink-100 text-pink-800';
      default:
        return 'bg-slate-100 text-slate-800';
    }
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'active':
        return 'bg-green-100 text-green-800';
      case 'inactive':
        return 'bg-slate-100 text-slate-800';
      case 'archived':
        return 'bg-red-100 text-red-800';
      default:
        return 'bg-slate-100 text-slate-800';
    }
  };

  const getPriorityColor = (priority: string) => {
    switch (priority) {
      case 'high':
        return 'bg-red-100 text-red-800';
      case 'medium':
        return 'bg-yellow-100 text-yellow-800';
      case 'low':
        return 'bg-green-100 text-green-800';
      default:
        return 'bg-slate-100 text-slate-800';
    }
  };

  const getTaskStatusColor = (status: string) => {
    switch (status) {
      case 'completed':
        return 'bg-green-100 text-green-800';
      case 'in_progress':
        return 'bg-blue-100 text-blue-800';
      case 'pending':
        return 'bg-yellow-100 text-yellow-800';
      default:
        return 'bg-slate-100 text-slate-800';
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="text-slate-600">Loading contact...</div>
      </div>
    );
  }

  if (!contact) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="text-slate-600">Contact not found</div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div className="flex items-center space-x-4">
          <button
            onClick={() => navigate('/contacts')}
            className="p-2 hover:bg-slate-100 rounded-lg transition-colors"
          >
            <ArrowLeft className="w-5 h-5 text-slate-600" />
          </button>
          <div>
            <h1 className="text-3xl font-bold text-slate-900">
              {contact.title && `${contact.title} `}
              {contact.first_name} {contact.last_name}
            </h1>
            <p className="text-slate-600 mt-1">Contact Details</p>
          </div>
        </div>
        <Link
          to={`/contacts/${id}/edit`}
          className="flex items-center px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors font-medium"
        >
          <Edit className="w-5 h-5 mr-2" />
          Edit Contact
        </Link>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-1 space-y-6">
          <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-6">
            <div className="flex items-center justify-center mb-6">
              <div className="w-24 h-24 rounded-full bg-gradient-to-br from-blue-500 to-blue-600 flex items-center justify-center text-white font-bold text-3xl">
                {contact.first_name[0]}
                {contact.last_name[0]}
              </div>
            </div>

            <div className="text-center mb-6">
              <h2 className="text-xl font-bold text-slate-900">
                {contact.title && `${contact.title} `}
                {contact.first_name} {contact.last_name}
              </h2>
              {contact.company && (
                <p className="text-slate-600 mt-1">{contact.position || 'Position not specified'}</p>
              )}
              <div className="flex items-center justify-center space-x-2 mt-3">
                <span className={`px-3 py-1 text-xs font-semibold rounded-full ${getTypeColor(contact.type)}`}>
                  {contact.type}
                </span>
                <span className={`px-3 py-1 text-xs font-semibold rounded-full ${getStatusColor(contact.status)}`}>
                  {contact.status}
                </span>
              </div>
              {contact.rating > 0 && (
                <div className="flex items-center justify-center mt-3 text-yellow-500">
                  {Array.from({ length: contact.rating }).map((_, i) => (
                    <Star key={i} className="w-4 h-4 fill-current" />
                  ))}
                </div>
              )}
            </div>

            <div className="space-y-3 border-t border-slate-200 pt-4">
              {contact.email && (
                <a
                  href={`mailto:${contact.email}`}
                  className="flex items-center text-sm text-slate-600 hover:text-blue-600 transition-colors"
                >
                  <Mail className="w-4 h-4 mr-3 flex-shrink-0" />
                  <span className="truncate">{contact.email}</span>
                </a>
              )}
              {contact.mobile && (
                <a
                  href={`tel:${contact.mobile}`}
                  className="flex items-center text-sm text-slate-600 hover:text-blue-600 transition-colors"
                >
                  <Phone className="w-4 h-4 mr-3 flex-shrink-0" />
                  <span>{contact.mobile}</span>
                </a>
              )}
              {contact.phone && (
                <a
                  href={`tel:${contact.phone}`}
                  className="flex items-center text-sm text-slate-600 hover:text-blue-600 transition-colors"
                >
                  <Phone className="w-4 h-4 mr-3 flex-shrink-0" />
                  <span>{contact.phone}</span>
                </a>
              )}
              {contact.company && (
                <div className="flex items-center text-sm text-slate-600">
                  <Building className="w-4 h-4 mr-3 flex-shrink-0" />
                  <span>{contact.company}</span>
                </div>
              )}
              {contact.address && (
                <div className="flex items-start text-sm text-slate-600">
                  <MapPin className="w-4 h-4 mr-3 flex-shrink-0 mt-0.5" />
                  <div>
                    <p>{contact.address}</p>
                    <p>
                      {contact.city}
                      {contact.postcode && `, ${contact.postcode}`}
                    </p>
                    {contact.country && <p>{contact.country}</p>}
                  </div>
                </div>
              )}
            </div>

            {contact.source && (
              <div className="mt-4 pt-4 border-t border-slate-200">
                <p className="text-xs text-slate-500">Source</p>
                <p className="text-sm font-medium text-slate-700 mt-1">{contact.source}</p>
              </div>
            )}
          </div>
        </div>

        <div className="lg:col-span-2">
          <div className="bg-white rounded-xl shadow-sm border border-slate-200">
            <div className="border-b border-slate-200">
              <nav className="flex space-x-1 p-2">
                {(['overview', 'notes', 'tasks', 'documents'] as const).map((tab) => (
                  <button
                    key={tab}
                    onClick={() => setActiveTab(tab)}
                    className={`px-4 py-2 rounded-lg font-medium transition-colors capitalize ${
                      activeTab === tab
                        ? 'bg-blue-50 text-blue-600'
                        : 'text-slate-600 hover:bg-slate-50'
                    }`}
                  >
                    {tab}
                  </button>
                ))}
              </nav>
            </div>

            <div className="p-6">
              {activeTab === 'overview' && (
                <div className="space-y-6">
                  {contact.notes && (
                    <div>
                      <h3 className="text-lg font-semibold text-slate-900 mb-3">General Notes</h3>
                      <p className="text-slate-700 whitespace-pre-wrap">{contact.notes}</p>
                    </div>
                  )}
                  <div>
                    <h3 className="text-lg font-semibold text-slate-900 mb-3">
                      Contact Information
                    </h3>
                    <dl className="grid grid-cols-2 gap-4">
                      <div>
                        <dt className="text-sm font-medium text-slate-500">Created</dt>
                        <dd className="text-sm text-slate-900 mt-1">
                          {new Date(contact.created_at).toLocaleDateString()}
                        </dd>
                      </div>
                      <div>
                        <dt className="text-sm font-medium text-slate-500">Type</dt>
                        <dd className="text-sm text-slate-900 mt-1 capitalize">{contact.type}</dd>
                      </div>
                      <div>
                        <dt className="text-sm font-medium text-slate-500">Status</dt>
                        <dd className="text-sm text-slate-900 mt-1 capitalize">{contact.status}</dd>
                      </div>
                      {contact.rating > 0 && (
                        <div>
                          <dt className="text-sm font-medium text-slate-500">Rating</dt>
                          <dd className="text-sm text-slate-900 mt-1">{contact.rating} / 5</dd>
                        </div>
                      )}
                    </dl>
                  </div>
                </div>
              )}

              {activeTab === 'notes' && (
                <div className="space-y-4">
                  <form onSubmit={handleAddNote} className="space-y-3">
                    <textarea
                      value={newNote}
                      onChange={(e) => setNewNote(e.target.value)}
                      placeholder="Add a note..."
                      rows={3}
                      className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none"
                    />
                    <button
                      type="submit"
                      disabled={addingNote || !newNote.trim()}
                      className="flex items-center px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors font-medium disabled:opacity-50 disabled:cursor-not-allowed"
                    >
                      <Plus className="w-4 h-4 mr-2" />
                      {addingNote ? 'Adding...' : 'Add Note'}
                    </button>
                  </form>

                  <div className="space-y-3 mt-6">
                    {notes.length === 0 ? (
                      <p className="text-center text-slate-500 py-8">No notes yet</p>
                    ) : (
                      notes.map((note) => (
                        <div
                          key={note.id}
                          className="p-4 bg-slate-50 rounded-lg border border-slate-200"
                        >
                          <p className="text-slate-700 whitespace-pre-wrap">{note.note}</p>
                          <p className="text-xs text-slate-500 mt-2">
                            {new Date(note.created_at).toLocaleString()}
                          </p>
                        </div>
                      ))
                    )}
                  </div>
                </div>
              )}

              {activeTab === 'tasks' && (
                <div className="space-y-4">
                  <button className="flex items-center px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors font-medium">
                    <Plus className="w-4 h-4 mr-2" />
                    Add Task
                  </button>

                  <div className="space-y-3 mt-6">
                    {tasks.length === 0 ? (
                      <p className="text-center text-slate-500 py-8">No tasks yet</p>
                    ) : (
                      tasks.map((task) => (
                        <div
                          key={task.id}
                          className="p-4 bg-slate-50 rounded-lg border border-slate-200"
                        >
                          <div className="flex items-start justify-between">
                            <div className="flex-1">
                              <h4 className="font-semibold text-slate-900">{task.title}</h4>
                              {task.description && (
                                <p className="text-sm text-slate-600 mt-1">{task.description}</p>
                              )}
                              {task.due_date && (
                                <p className="text-xs text-slate-500 mt-2 flex items-center">
                                  <Clock className="w-3 h-3 mr-1" />
                                  Due: {new Date(task.due_date).toLocaleDateString()}
                                </p>
                              )}
                            </div>
                            <div className="flex items-center space-x-2">
                              <span
                                className={`px-2 py-1 text-xs font-semibold rounded-full ${getPriorityColor(
                                  task.priority
                                )}`}
                              >
                                {task.priority}
                              </span>
                              <span
                                className={`px-2 py-1 text-xs font-semibold rounded-full ${getTaskStatusColor(
                                  task.status
                                )}`}
                              >
                                {task.status}
                              </span>
                            </div>
                          </div>
                        </div>
                      ))
                    )}
                  </div>
                </div>
              )}

              {activeTab === 'documents' && (
                <div className="text-center py-8">
                  <FileText className="w-16 h-16 text-slate-300 mx-auto mb-4" />
                  <p className="text-slate-600">Document management coming soon</p>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
