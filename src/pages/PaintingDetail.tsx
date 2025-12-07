import { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { supabase } from '../lib/supabase';
import { Painting } from '../types/database.types';
import { useCart } from '../contexts/CartContext';
import { useAuth } from '../contexts/AuthContext';

export default function PaintingDetail() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const { addToCart } = useCart();
  const { user } = useAuth();
  const [painting, setPainting] = useState<Painting | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (id) {
      loadPainting();
    }
  }, [id]);

  const loadPainting = async () => {
    try {
      const { data, error } = await supabase
        .from('paintings')
        .select('*')
        .eq('id', id)
        .maybeSingle();

      if (error) throw error;
      setPainting(data);
    } catch (error) {
      console.error('Error loading painting:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleAddToCart = async () => {
    if (!user) {
      navigate('/login');
      return;
    }

    if (painting) {
      await addToCart(painting.id);
      alert('Added to cart!');
    }
  };

  if (loading) {
    return (
      <div className="text-center py-12">
        <div className="inline-block animate-spin rounded-full h-12 w-12 border-b-2 border-primary-600"></div>
      </div>
    );
  }

  if (!painting) {
    return (
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12 text-center">
        <h2 className="text-2xl font-bold text-gray-900">Painting not found</h2>
      </div>
    );
  }

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
      <button
        onClick={() => navigate(-1)}
        className="mb-6 text-primary-600 hover:text-primary-700 font-medium flex items-center"
      >
        <svg className="w-5 h-5 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M15 19l-7-7 7-7" />
        </svg>
        Back
      </button>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-12">
        <div className="aspect-w-4 aspect-h-3 rounded-lg overflow-hidden shadow-lg">
          <img
            src={painting.image_url}
            alt={painting.title}
            className="w-full h-full object-cover"
          />
        </div>

        <div>
          <span className="inline-block bg-primary-100 text-primary-800 text-sm font-semibold px-3 py-1 rounded-full mb-4">
            {painting.category}
          </span>
          <h1 className="text-4xl font-bold text-gray-900 mb-4">{painting.title}</h1>
          <p className="text-xl text-gray-600 mb-6">by {painting.artist}</p>

          <div className="mb-6">
            <div className="text-3xl font-bold text-primary-600 mb-4">
              ${painting.price.toFixed(2)}
            </div>
            <div className="flex items-center space-x-2 mb-2">
              <span className="text-gray-700 font-medium">Status:</span>
              <span
                className={`px-3 py-1 rounded-full text-sm font-semibold ${
                  painting.status === 'available'
                    ? 'bg-green-100 text-green-800'
                    : 'bg-red-100 text-red-800'
                }`}
              >
                {painting.status === 'available' ? 'Available' : 'Sold'}
              </span>
            </div>
          </div>

          <div className="border-t border-gray-200 pt-6 mb-6">
            <h3 className="text-lg font-semibold text-gray-900 mb-3">Details</h3>
            <dl className="space-y-2">
              <div className="flex">
                <dt className="text-gray-600 w-32">Dimensions:</dt>
                <dd className="text-gray-900 font-medium">{painting.dimensions}</dd>
              </div>
              <div className="flex">
                <dt className="text-gray-600 w-32">Year:</dt>
                <dd className="text-gray-900 font-medium">{painting.year}</dd>
              </div>
            </dl>
          </div>

          <div className="mb-6">
            <h3 className="text-lg font-semibold text-gray-900 mb-3">Description</h3>
            <p className="text-gray-700 leading-relaxed">{painting.description}</p>
          </div>

          {painting.status === 'available' && (
            <button
              onClick={handleAddToCart}
              className="w-full bg-primary-600 hover:bg-primary-700 text-white px-8 py-4 rounded-lg text-lg font-semibold transition-colors shadow-lg"
            >
              Add to Cart
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
