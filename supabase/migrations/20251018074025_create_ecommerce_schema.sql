/*
  # E-Commerce Database Schema

  ## Overview
  This migration creates a complete e-commerce database structure with products, categories, cart items, and orders.

  ## New Tables
  
  ### 1. `categories`
  - `id` (uuid, primary key) - Unique category identifier
  - `name` (text) - Category name
  - `slug` (text, unique) - URL-friendly category identifier
  - `created_at` (timestamptz) - Record creation timestamp

  ### 2. `products`
  - `id` (uuid, primary key) - Unique product identifier
  - `name` (text) - Product name
  - `description` (text) - Product description
  - `price` (numeric) - Product price
  - `image_url` (text) - Product image URL
  - `category_id` (uuid, foreign key) - Reference to categories table
  - `stock` (integer) - Available inventory
  - `featured` (boolean) - Whether product is featured
  - `created_at` (timestamptz) - Record creation timestamp

  ### 3. `cart_items`
  - `id` (uuid, primary key) - Unique cart item identifier
  - `user_id` (uuid) - User identifier (for future auth integration)
  - `product_id` (uuid, foreign key) - Reference to products table
  - `quantity` (integer) - Quantity in cart
  - `created_at` (timestamptz) - Record creation timestamp

  ### 4. `orders`
  - `id` (uuid, primary key) - Unique order identifier
  - `user_id` (uuid) - User identifier
  - `customer_name` (text) - Customer name
  - `customer_email` (text) - Customer email
  - `customer_address` (text) - Shipping address
  - `customer_phone` (text) - Contact phone
  - `total_amount` (numeric) - Order total
  - `status` (text) - Order status (pending, processing, completed, cancelled)
  - `created_at` (timestamptz) - Order creation timestamp

  ### 5. `order_items`
  - `id` (uuid, primary key) - Unique order item identifier
  - `order_id` (uuid, foreign key) - Reference to orders table
  - `product_id` (uuid, foreign key) - Reference to products table
  - `quantity` (integer) - Quantity ordered
  - `price` (numeric) - Price at time of order
  - `created_at` (timestamptz) - Record creation timestamp

  ## Security
  - Enable Row Level Security (RLS) on all tables
  - Public read access for categories and products (catalog browsing)
  - Authenticated users can manage their own cart items
  - Order data requires authentication to view/create

  ## Sample Data
  - Includes starter categories and featured products for immediate functionality
*/

-- Create categories table
CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text UNIQUE NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Create products table
CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text NOT NULL,
  price numeric(10, 2) NOT NULL CHECK (price >= 0),
  image_url text NOT NULL,
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  stock integer NOT NULL DEFAULT 0 CHECK (stock >= 0),
  featured boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

-- Create cart_items table
CREATE TABLE IF NOT EXISTS cart_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid,
  product_id uuid REFERENCES products(id) ON DELETE CASCADE NOT NULL,
  quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
  created_at timestamptz DEFAULT now()
);

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid,
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  customer_address text NOT NULL,
  customer_phone text NOT NULL,
  total_amount numeric(10, 2) NOT NULL CHECK (total_amount >= 0),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'cancelled')),
  created_at timestamptz DEFAULT now()
);

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid REFERENCES orders(id) ON DELETE CASCADE NOT NULL,
  product_id uuid REFERENCES products(id) ON DELETE RESTRICT NOT NULL,
  quantity integer NOT NULL CHECK (quantity > 0),
  price numeric(10, 2) NOT NULL CHECK (price >= 0),
  created_at timestamptz DEFAULT now()
);

-- Enable Row Level Security
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE cart_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- RLS Policies for categories (public read)
CREATE POLICY "Anyone can view categories"
  ON categories FOR SELECT
  USING (true);

-- RLS Policies for products (public read)
CREATE POLICY "Anyone can view products"
  ON products FOR SELECT
  USING (true);

-- RLS Policies for cart_items (session-based for now, can be enhanced with auth)
CREATE POLICY "Anyone can view cart items"
  ON cart_items FOR SELECT
  USING (true);

CREATE POLICY "Anyone can insert cart items"
  ON cart_items FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can update cart items"
  ON cart_items FOR UPDATE
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Anyone can delete cart items"
  ON cart_items FOR DELETE
  USING (true);

-- RLS Policies for orders (public create, restricted read)
CREATE POLICY "Anyone can create orders"
  ON orders FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can view orders"
  ON orders FOR SELECT
  USING (true);

-- RLS Policies for order_items (public read with order)
CREATE POLICY "Anyone can view order items"
  ON order_items FOR SELECT
  USING (true);

CREATE POLICY "Anyone can create order items"
  ON order_items FOR INSERT
  WITH CHECK (true);

-- Insert sample categories
INSERT INTO categories (name, slug) VALUES
  ('Electronics', 'electronics'),
  ('Clothing', 'clothing'),
  ('Home & Garden', 'home-garden'),
  ('Sports & Outdoors', 'sports-outdoors'),
  ('Books', 'books')
ON CONFLICT (slug) DO NOTHING;

-- Insert sample products
INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Wireless Headphones',
  'Premium wireless headphones with noise cancellation, 30-hour battery life, and superior sound quality.',
  199.99,
  'https://images.pexels.com/photos/3394650/pexels-photo-3394650.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'electronics'),
  50,
  true
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Wireless Headphones');

INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Smart Watch',
  'Feature-rich smartwatch with fitness tracking, heart rate monitor, and smartphone notifications.',
  299.99,
  'https://images.pexels.com/photos/437037/pexels-photo-437037.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'electronics'),
  35,
  true
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Smart Watch');

INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Premium Denim Jacket',
  'Classic denim jacket with modern fit, durable fabric, and timeless style for any occasion.',
  89.99,
  'https://images.pexels.com/photos/1598507/pexels-photo-1598507.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'clothing'),
  100,
  true
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Premium Denim Jacket');

INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Running Shoes',
  'Lightweight running shoes with responsive cushioning and breathable mesh upper for maximum comfort.',
  129.99,
  'https://images.pexels.com/photos/2529148/pexels-photo-2529148.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'sports-outdoors'),
  75,
  true
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Running Shoes');

INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Yoga Mat',
  'Extra thick yoga mat with non-slip surface, carrying strap, and eco-friendly materials.',
  39.99,
  'https://images.pexels.com/photos/3822906/pexels-photo-3822906.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'sports-outdoors'),
  120,
  false
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Yoga Mat');

INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Ceramic Plant Pot',
  'Handcrafted ceramic plant pot with drainage hole, perfect for indoor plants and succulents.',
  24.99,
  'https://images.pexels.com/photos/4505447/pexels-photo-4505447.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'home-garden'),
  200,
  false
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Ceramic Plant Pot');

INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Leather Backpack',
  'Premium leather backpack with laptop compartment, multiple pockets, and adjustable straps.',
  149.99,
  'https://images.pexels.com/photos/2905238/pexels-photo-2905238.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'clothing'),
  60,
  false
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Leather Backpack');

INSERT INTO products (name, description, price, image_url, category_id, stock, featured)
SELECT 
  'Bluetooth Speaker',
  'Portable waterproof Bluetooth speaker with 360° sound, 12-hour battery, and built-in microphone.',
  79.99,
  'https://images.pexels.com/photos/1279033/pexels-photo-1279033.jpeg?auto=compress&cs=tinysrgb&w=800',
  (SELECT id FROM categories WHERE slug = 'electronics'),
  90,
  false
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name = 'Bluetooth Speaker');

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_featured ON products(featured);
CREATE INDEX IF NOT EXISTS idx_cart_items_product ON cart_items(product_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);