import React, { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import {
  Building2,
  Users,
  Eye,
  TrendingUp,
  Calendar,
  DollarSign,
  ArrowUp,
  ArrowDown,
  Plus,
} from 'lucide-react';
import { Link } from 'react-router-dom';

interface Stats {
  properties: number;
  contacts: number;
  viewings: number;
  sales: number;
  revenue: number;
  activeTenancies: number;
}

export default function Dashboard() {
  const [stats, setStats] = useState<Stats>({
    properties: 0,
    contacts: 0,
    viewings: 0,
    sales: 0,
    revenue: 0,
    activeTenancies: 0,
  });
  const [loading, setLoading] = useState(true);
  const [recentActivities, setRecentActivities] = useState<any[]>([]);
  const [upcomingViewings, setUpcomingViewings] = useState<any[]>([]);

  useEffect(() => {
    loadDashboardData();
  }, []);

  const loadDashboardData = async () => {
    try {
      const [
        propertiesRes,
        contactsRes,
        viewingsRes,
        salesRes,
        tenanciesRes,
        activitiesRes,
        upcomingRes,
      ] = await Promise.all([
        supabase.from('properties').select('id', { count: 'exact', head: true }),
        supabase.from('contacts').select('id', { count: 'exact', head: true }),
        supabase
          .from('viewings')
          .select('id', { count: 'exact', head: true })
          .eq('status', 'scheduled'),
        supabase
          .from('sales')
          .select('sale_price', { count: 'exact' })
          .eq('status', 'completed'),
        supabase
          .from('tenancies')
          .select('id', { count: 'exact', head: true })
          .eq('status', 'active'),
        supabase
          .from('activity_log')
          .select('*')
          .order('created_at', { ascending: false })
          .limit(5),
        supabase
          .from('viewings')
          .select('*, properties(address, postcode), contacts(first_name, last_name)')
          .eq('status', 'scheduled')
          .gte('scheduled_date', new Date().toISOString())
          .order('scheduled_date', { ascending: true })
          .limit(5),
      ]);

      const revenue = salesRes.data?.reduce((sum, sale) => sum + (Number(sale.sale_price) || 0), 0) || 0;

      setStats({
        properties: propertiesRes.count || 0,
        contacts: contactsRes.count || 0,
        viewings: viewingsRes.count || 0,
        sales: salesRes.count || 0,
        revenue,
        activeTenancies: tenanciesRes.count || 0,
      });

      setRecentActivities(activitiesRes.data || []);
      setUpcomingViewings(upcomingRes.data || []);
    } catch (error) {
      console.error('Error loading dashboard data:', error);
    } finally {
      setLoading(false);
    }
  };

  const statCards = [
    {
      name: 'Active Properties',
      value: stats.properties,
      icon: Building2,
      color: 'bg-blue-500',
      change: '+12%',
      positive: true,
    },
    {
      name: 'Total Contacts',
      value: stats.contacts,
      icon: Users,
      color: 'bg-green-500',
      change: '+8%',
      positive: true,
    },
    {
      name: 'Scheduled Viewings',
      value: stats.viewings,
      icon: Eye,
      color: 'bg-purple-500',
      change: '+5%',
      positive: true,
    },
    {
      name: 'Sales This Month',
      value: stats.sales,
      icon: TrendingUp,
      color: 'bg-orange-500',
      change: '-2%',
      positive: false,
    },
    {
      name: 'Total Revenue',
      value: `£${(stats.revenue / 1000000).toFixed(1)}M`,
      icon: DollarSign,
      color: 'bg-emerald-500',
      change: '+18%',
      positive: true,
    },
    {
      name: 'Active Tenancies',
      value: stats.activeTenancies,
      icon: Calendar,
      color: 'bg-pink-500',
      change: '+3%',
      positive: true,
    },
  ];

  const quickActions = [
    { name: 'Add Property', href: '/properties/new', icon: Building2, color: 'bg-blue-600' },
    { name: 'Add Contact', href: '/contacts/new', icon: Users, color: 'bg-green-600' },
    { name: 'Schedule Viewing', href: '/viewings/new', icon: Eye, color: 'bg-purple-600' },
    { name: 'New Appointment', href: '/calendar/new', icon: Calendar, color: 'bg-orange-600' },
  ];

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="text-slate-600">Loading dashboard...</div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-bold text-slate-900">Dashboard</h1>
        <p className="text-slate-600 mt-1">Welcome back! Here's what's happening today.</p>
      </div>

      {/* Quick Actions */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {quickActions.map((action) => (
          <Link
            key={action.name}
            to={action.href}
            className="flex items-center p-4 bg-white rounded-xl shadow-sm hover:shadow-md transition-shadow border border-slate-200"
          >
            <div className={`${action.color} p-3 rounded-lg`}>
              <action.icon className="w-6 h-6 text-white" />
            </div>
            <span className="ml-4 font-medium text-slate-900">{action.name}</span>
            <Plus className="w-5 h-5 ml-auto text-slate-400" />
          </Link>
        ))}
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {statCards.map((stat) => (
          <div
            key={stat.name}
            className="bg-white rounded-xl shadow-sm p-6 border border-slate-200 hover:shadow-md transition-shadow"
          >
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-slate-600">{stat.name}</p>
                <p className="text-3xl font-bold text-slate-900 mt-2">{stat.value}</p>
                <div className="flex items-center mt-2">
                  {stat.positive ? (
                    <ArrowUp className="w-4 h-4 text-green-600" />
                  ) : (
                    <ArrowDown className="w-4 h-4 text-red-600" />
                  )}
                  <span
                    className={`text-sm font-medium ml-1 ${
                      stat.positive ? 'text-green-600' : 'text-red-600'
                    }`}
                  >
                    {stat.change}
                  </span>
                  <span className="text-sm text-slate-500 ml-2">vs last month</span>
                </div>
              </div>
              <div className={`${stat.color} p-4 rounded-xl`}>
                <stat.icon className="w-8 h-8 text-white" />
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Two column layout */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Upcoming Viewings */}
        <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-6">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-lg font-bold text-slate-900">Upcoming Viewings</h2>
            <Link
              to="/viewings"
              className="text-sm font-medium text-blue-600 hover:text-blue-700"
            >
              View all
            </Link>
          </div>
          <div className="space-y-4">
            {upcomingViewings.length === 0 ? (
              <p className="text-slate-500 text-center py-8">No upcoming viewings scheduled</p>
            ) : (
              upcomingViewings.map((viewing) => (
                <div
                  key={viewing.id}
                  className="flex items-start p-4 bg-slate-50 rounded-lg hover:bg-slate-100 transition-colors"
                >
                  <div className="bg-blue-100 p-2 rounded-lg">
                    <Eye className="w-5 h-5 text-blue-600" />
                  </div>
                  <div className="ml-4 flex-1">
                    <p className="font-medium text-slate-900">
                      {viewing.properties?.address}
                    </p>
                    <p className="text-sm text-slate-600">
                      {viewing.contacts?.first_name} {viewing.contacts?.last_name}
                    </p>
                    <p className="text-xs text-slate-500 mt-1">
                      {new Date(viewing.scheduled_date).toLocaleString()}
                    </p>
                  </div>
                </div>
              ))
            )}
          </div>
        </div>

        {/* Recent Activity */}
        <div className="bg-white rounded-xl shadow-sm border border-slate-200 p-6">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-lg font-bold text-slate-900">Recent Activity</h2>
          </div>
          <div className="space-y-4">
            {recentActivities.length === 0 ? (
              <p className="text-slate-500 text-center py-8">No recent activity</p>
            ) : (
              recentActivities.map((activity) => (
                <div key={activity.id} className="flex items-start">
                  <div className="w-2 h-2 bg-blue-500 rounded-full mt-2"></div>
                  <div className="ml-4 flex-1">
                    <p className="text-sm text-slate-900">
                      <span className="font-medium capitalize">{activity.action}</span> on{' '}
                      <span className="font-medium">{activity.entity_type}</span>
                    </p>
                    <p className="text-xs text-slate-500 mt-1">
                      {new Date(activity.created_at).toLocaleString()}
                    </p>
                  </div>
                </div>
              ))
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
