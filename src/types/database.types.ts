export interface Painting {
  id: string;
  title: string;
  description: string;
  price: number;
  image_url: string;
  artist: string;
  dimensions: string;
  year: number;
  category: string;
  status: 'available' | 'sold' | 'reserved';
  created_at: string;
  updated_at: string;
}

export interface CartItem {
  id: string;
  user_id: string;
  painting_id: string;
  quantity: number;
  created_at: string;
  painting?: Painting;
}

export interface Order {
  id: string;
  user_id: string;
  total_amount: number;
  status: 'pending' | 'processing' | 'completed' | 'cancelled';
  shipping_address: string;
  created_at: string;
  updated_at: string;
}

export interface OrderItem {
  id: string;
  order_id: string;
  painting_id: string;
  quantity: number;
  price: number;
  created_at: string;
  painting?: Painting;
}

export interface UserProfile {
  id: string;
  email: string;
  full_name: string;
  phone: string;
  address: string;
  is_admin: boolean;
  created_at: string;
  updated_at: string;
}
