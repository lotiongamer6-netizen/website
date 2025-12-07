/*
  # Create eCommerce Database Schema for Art Gallery

  ## Overview
  This migration sets up the complete database schema for an art gallery eCommerce website,
  including paintings catalog, shopping cart, orders, and user profiles.

  ## New Tables

  ### 1. `user_profiles`
  Extends auth.users with additional profile information
  - `id` (uuid, primary key) - References auth.users(id)
  - `email` (text) - User email
  - `full_name` (text) - User's full name
  - `phone` (text) - Contact phone number
  - `address` (text) - Shipping address
  - `is_admin` (boolean, default false) - Admin access flag
  - `created_at` (timestamptz) - Profile creation timestamp
  - `updated_at` (timestamptz) - Last update timestamp

  ### 2. `paintings`
  Stores all painting products available for sale
  - `id` (uuid, primary key) - Unique painting identifier
  - `title` (text) - Painting title
  - `description` (text) - Detailed description
  - `price` (numeric) - Price in dollars
  - `image_url` (text) - URL to painting image
  - `artist` (text) - Artist name
  - `dimensions` (text) - Size (e.g., "24x36 inches")
  - `year` (integer) - Year created
  - `category` (text) - Category (e.g., "Abstract", "Landscape")
  - `status` (text, default 'available') - Status: available, sold, or reserved
  - `created_at` (timestamptz) - When added to catalog
  - `updated_at` (timestamptz) - Last modification

  ### 3. `cart_items`
  Shopping cart for authenticated users
  - `id` (uuid, primary key) - Cart item identifier
  - `user_id` (uuid) - References auth.users(id)
  - `painting_id` (uuid) - References paintings(id)
  - `quantity` (integer, default 1) - Quantity (typically 1 for unique paintings)
  - `created_at` (timestamptz) - When added to cart

  ### 4. `orders`
  Customer orders
  - `id` (uuid, primary key) - Order identifier
  - `user_id` (uuid) - References auth.users(id)
  - `total_amount` (numeric) - Total order amount
  - `status` (text, default 'pending') - Order status: pending, processing, completed, cancelled
  - `shipping_address` (text) - Delivery address
  - `created_at` (timestamptz) - Order placement time
  - `updated_at` (timestamptz) - Last status update

  ### 5. `order_items`
  Individual items in each order
  - `id` (uuid, primary key) - Order item identifier
  - `order_id` (uuid) - References orders(id)
  - `painting_id` (uuid) - References paintings(id)
  - `quantity` (integer) - Quantity ordered
  - `price` (numeric) - Price at time of purchase
  - `created_at` (timestamptz) - When item was added to order

  ## Security

  ### Row Level Security (RLS)
  All tables have RLS enabled with the following policies:

  #### user_profiles
  - Users can view their own profile
  - Users can update their own profile
  - Users can insert their own profile
  - Admins can view all profiles

  #### paintings
  - Anyone can view available paintings (public catalog)
  - Only admins can insert, update, or delete paintings

  #### cart_items
  - Users can view only their own cart items
  - Users can insert items to their own cart
  - Users can update their own cart items
  - Users can delete their own cart items

  #### orders
  - Users can view only their own orders
  - Users can create their own orders
  - Admins can view all orders
  - Admins can update order status

  #### order_items
  - Users can view items from their own orders
  - Users can insert items when creating orders
  - Admins can view all order items

  ## Indexes
  - paintings: indexed on status and category for efficient filtering
  - cart_items: indexed on user_id and painting_id
  - orders: indexed on user_id and status
  - order_items: indexed on order_id
*/

-- Create user_profiles table
CREATE TABLE IF NOT EXISTS user_profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text UNIQUE NOT NULL,
  full_name text DEFAULT '',
  phone text DEFAULT '',
  address text DEFAULT '',
  is_admin boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create paintings table
CREATE TABLE IF NOT EXISTS paintings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text DEFAULT '',
  price numeric(10, 2) NOT NULL CHECK (price >= 0),
  image_url text NOT NULL,
  artist text NOT NULL,
  dimensions text DEFAULT '',
  year integer CHECK (year > 1000 AND year <= EXTRACT(YEAR FROM CURRENT_DATE)),
  category text DEFAULT 'General',
  status text DEFAULT 'available' CHECK (status IN ('available', 'sold', 'reserved')),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create cart_items table
CREATE TABLE IF NOT EXISTS cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  painting_id uuid NOT NULL REFERENCES paintings(id) ON DELETE CASCADE,
  quantity integer DEFAULT 1 CHECK (quantity > 0),
  created_at timestamptz DEFAULT now(),
  UNIQUE(user_id, painting_id)
);

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  total_amount numeric(10, 2) NOT NULL CHECK (total_amount >= 0),
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'cancelled')),
  shipping_address text NOT NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  painting_id uuid NOT NULL REFERENCES paintings(id) ON DELETE RESTRICT,
  quantity integer NOT NULL CHECK (quantity > 0),
  price numeric(10, 2) NOT NULL CHECK (price >= 0),
  created_at timestamptz DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_paintings_status ON paintings(status);
CREATE INDEX IF NOT EXISTS idx_paintings_category ON paintings(category);
CREATE INDEX IF NOT EXISTS idx_cart_items_user_id ON cart_items(user_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_painting_id ON cart_items(painting_id);
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);

-- Enable Row Level Security
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE paintings ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- RLS Policies for user_profiles
CREATE POLICY "Users can view own profile"
  ON user_profiles FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON user_profiles FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON user_profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Admins can view all profiles"
  ON user_profiles FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  );

-- RLS Policies for paintings
CREATE POLICY "Anyone can view available paintings"
  ON paintings FOR SELECT
  USING (true);

CREATE POLICY "Admins can insert paintings"
  ON paintings FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  );

CREATE POLICY "Admins can update paintings"
  ON paintings FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  );

CREATE POLICY "Admins can delete paintings"
  ON paintings FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  );

-- RLS Policies for cart_items
CREATE POLICY "Users can view own cart items"
  ON cart_items FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own cart items"
  ON cart_items FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own cart items"
  ON cart_items FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own cart items"
  ON cart_items FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- RLS Policies for orders
CREATE POLICY "Users can view own orders"
  ON orders FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can create own orders"
  ON orders FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Admins can view all orders"
  ON orders FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  );

CREATE POLICY "Admins can update orders"
  ON orders FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  );

-- RLS Policies for order_items
CREATE POLICY "Users can view own order items"
  ON order_items FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert order items"
  ON order_items FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM orders
      WHERE orders.id = order_items.order_id
      AND orders.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins can view all order items"
  ON order_items FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles
      WHERE id = auth.uid() AND is_admin = true
    )
  );

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at
CREATE TRIGGER update_user_profiles_updated_at
  BEFORE UPDATE ON user_profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_paintings_updated_at
  BEFORE UPDATE ON paintings
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
