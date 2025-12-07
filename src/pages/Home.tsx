import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import { Painting } from '../types/database.types';
import PaintingCard from '../components/PaintingCard';

export default function Home() {
  const [featuredPaintings, setFeaturedPaintings] = useState<Painting[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadFeaturedPaintings();
  }, []);

  const loadFeaturedPaintings = async () => {
    try {
      const { data, error } = await supabase
        .from('paintings')
        .select('*')
        .eq('status', 'available')
        .limit(6);

      if (error) throw error;
      setFeaturedPaintings(data || []);
    } catch (error) {
      console.error('Error loading featured paintings:', error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div>
      <section className="bg-gradient-to-br from-gray-50 to-gray-100 py-20">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="text-center">
            <h1 className="text-5xl md:text-6xl font-bold text-gray-900 mb-6">
              Discover Original Art
            </h1>
            <p className="text-xl text-gray-600 mb-8 max-w-2xl mx-auto">
              Explore our curated collection of stunning paintings from talented artists.
              Find the perfect piece to transform your space.
            </p>
            <Link
              to="/gallery"
              className="inline-block bg-primary-600 hover:bg-primary-700 text-white px-8 py-4 rounded-lg text-lg font-semibold transition-all transform hover:scale-105 shadow-lg"
            >
              Browse Gallery
            </Link>
          </div>
        </div>
      </section>

      <section className="py-16 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <h2 className="text-3xl font-bold text-gray-900 mb-8 text-center">Featured Paintings</h2>

        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-12 w-12 border-b-2 border-primary-600"></div>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
            {featuredPaintings.map((painting) => (
              <PaintingCard key={painting.id} painting={painting} />
            ))}
          </div>
        )}

        <div className="text-center mt-12">
          <Link
            to="/gallery"
            className="inline-block text-primary-600 hover:text-primary-700 font-semibold text-lg"
          >
            View All Paintings →
          </Link>
        </div>
      </section>

      <section className="bg-gray-900 text-white py-16">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8 text-center">
            <div>
              <div className="text-4xl font-bold text-primary-400 mb-2">100+</div>
              <div className="text-gray-300">Original Artworks</div>
            </div>
            <div>
              <div className="text-4xl font-bold text-primary-400 mb-2">50+</div>
              <div className="text-gray-300">Talented Artists</div>
            </div>
            <div>
              <div className="text-4xl font-bold text-primary-400 mb-2">1000+</div>
              <div className="text-gray-300">Happy Customers</div>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
