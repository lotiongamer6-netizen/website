import { Link } from 'react-router-dom';
import { Painting } from '../types/database.types';

interface PaintingCardProps {
  painting: Painting;
}

export default function PaintingCard({ painting }: PaintingCardProps) {
  return (
    <Link
      to={`/painting/${painting.id}`}
      className="group bg-white rounded-lg shadow-md overflow-hidden hover:shadow-xl transition-all transform hover:-translate-y-1"
    >
      <div className="aspect-w-4 aspect-h-3 overflow-hidden bg-gray-200">
        <img
          src={painting.image_url}
          alt={painting.title}
          className="w-full h-64 object-cover group-hover:scale-110 transition-transform duration-300"
        />
      </div>
      <div className="p-5">
        <h3 className="text-xl font-semibold text-gray-900 mb-2 group-hover:text-primary-600 transition-colors">
          {painting.title}
        </h3>
        <p className="text-gray-600 mb-2">by {painting.artist}</p>
        <div className="flex justify-between items-center">
          <span className="text-2xl font-bold text-primary-600">
            ${painting.price.toFixed(2)}
          </span>
          <span className="text-sm text-gray-500 bg-gray-100 px-3 py-1 rounded-full">
            {painting.category}
          </span>
        </div>
      </div>
    </Link>
  );
}
