-- Foodies demo seed. Generated once, then committed; runs on a fresh database only (supabase db reset).
-- Password below is for local development only; hosted accounts use a private password.
-- Every local demo account shares the local password Foodies#2026. Fictional restaurants in Riyadh. Prices in SAR.

-- 1. Auth users (a trigger creates their public.profiles rows) -----------------------------------
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new,
  email_change_token_current, phone_change, phone_change_token, reauthentication_token
) values
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000001', 'authenticated', 'authenticated', 'admin@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"], "role": "platform_admin"}'::jsonb, '{"display_name": "Platform Admin"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000011', 'authenticated', 'authenticated', 'layla@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"]}'::jsonb, '{"display_name": "Layla Haddad"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000012', 'authenticated', 'authenticated', 'omar@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"]}'::jsonb, '{"display_name": "Omar Al-Qahtani"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000013', 'authenticated', 'authenticated', 'noura@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"]}'::jsonb, '{"display_name": "Noura Al-Otaibi"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000014', 'authenticated', 'authenticated', 'faisal@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"]}'::jsonb, '{"display_name": "Faisal Al-Harbi"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000015', 'authenticated', 'authenticated', 'reem@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"]}'::jsonb, '{"display_name": "Reem Al-Shehri"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000021', 'authenticated', 'authenticated', 'hana@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"]}'::jsonb, '{"display_name": "Hana"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000', '00000000-0000-4000-a000-000000000022', 'authenticated', 'authenticated', 'yousef@foodies.demo',
   extensions.crypt('Foodies#2026', extensions.gen_salt('bf')), now() - interval '60 days',
   '{"provider": "email", "providers": ["email"]}'::jsonb, '{"display_name": "Yousef"}'::jsonb, now() - interval '60 days', now() - interval '60 days',
   '', '', '', '', '', '', '', '');

insert into auth.identities (id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), u.id, u.id::text, 'email',
       jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
       now() - interval '60 days', now() - interval '60 days', now() - interval '60 days'
from auth.users u where u.email like '%@foodies.demo';

-- 2. Restaurants -------------------------------------------------------------------------------
insert into public.restaurants (id, slug, name, name_ar, cuisine, description, district, lat, lng, geofence_m) values
  ('fe26ec86-b824-451e-9a8d-b29750f5a41f', 'spice-route', 'Spice Route', 'مسار التوابل', 'indian', 'North Indian curries, tandoor grills and street-food chaat, cooked with real heat.', 'Olaya', 24.69370, 46.68530, 150),
  ('982d428b-a09f-49c5-9e5b-37d843837cfc', 'tandoor-house', 'Tandoor House', 'بيت التندور', 'indian', 'Clay-oven breads, butter chicken and slow-cooked dals from Old Delhi recipes.', 'Al Malqa', 24.81050, 46.61270, 150),
  ('a98d7bb5-9b90-46d0-bc08-f415c9ce1caa', 'ember-burger', 'Ember Burger Co.', 'إمبر برجر', 'burger', 'Flame-kissed smash burgers, loaded fries and thick shakes.', 'Hittin', 24.76230, 46.60110, 150),
  ('0ddabaf5-044b-48fd-8abd-4e1350fcfd68', 'smash-lab', 'Smash Lab', 'مختبر السماش', 'burger', 'Crispy-edged smash burgers and hot chicken, with low-carb lettuce-wrap options.', 'Al Nakheel', 24.74420, 46.65050, 150),
  ('9e56f5ff-08f6-4644-a6d1-7471bc85555a', 'bella-napoli', 'Bella Napoli', 'بيلا نابولي', 'italian', 'Neapolitan wood-fired pizza, fresh pasta and Italian classics.', 'Al Sahafa', 24.80120, 46.64200, 150),
  ('b8fc230e-bb15-4055-9e2c-384fcb8fe5bc', 'najd-kitchen', 'Najd Kitchen', 'مطبخ نجد', 'saudi', 'Traditional Najdi and Hijazi home cooking: kabsa, mandi, jareesh and Saudi coffee.', 'Diriyah (Al Bujairi)', 24.73420, 46.57530, 150),
  ('5cffea29-a17b-461b-9ed7-ac64718b0ea1', 'cedar-olive', 'Cedar & Olive', 'الأرز والزيتون', 'lebanese', 'Lebanese mezze, charcoal grills and shawarma.', 'Al Wurud', 24.72450, 46.67800, 150),
  ('9d805094-238a-4323-9e1d-affb29333930', 'sakura-sushi', 'Sakura Sushi', 'ساكورا سوشي', 'japanese', 'Sashimi, maki and comforting ramen and katsu.', 'KAFD', 24.76290, 46.64030, 150),
  ('940dcd40-b267-4a53-948f-95f70f6d15f4', 'green-bowl', 'Green Bowl Co.', 'جرين بول', 'healthy', 'Bowls, salads and cold-pressed juices built for lighter eating.', 'Al Yasmin', 24.82490, 46.64020, 150),
  ('6811d505-fda9-44d1-b6d0-cc35bfb71012', 'qahwa-crumb', 'Qahwa & Crumb', 'قهوة وكرمب', 'cafe', 'Specialty coffee, fresh bakes and all-day sandwiches.', 'Al Malaz', 24.66800, 46.73300, 150);

-- 3. Menu items (allergens follow the listed ingredients) -------------------------------------
-- spice-route
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('butter-chicken', 'Butter Chicken', 'دجاج بالزبدة', 'Tandoor-grilled chicken simmered in a silky tomato, butter and cream sauce with cashew.', 'main', 52.00, false, false, 1,
   array['chicken', 'tomato', 'butter', 'cream', 'cashew', 'ginger', 'garlic', 'garam masala', 'fenugreek']::text[], array['dairy', 'tree_nut']::text[], 'butter_chicken', array['chicken', 'creamy', 'curry', 'rich', 'comfort']::text[]),
  ('chana-masala', 'Chana Masala', 'تشانا ماسالا', 'Chickpeas slow-cooked with onion, tomato, green chili and warm spices.', 'main', 38.00, true, true, 2,
   array['chickpea', 'onion', 'tomato', 'ginger', 'garlic', 'green chili', 'cumin', 'garam masala', 'coriander']::text[], '{}'::text[], 'chana_masala', array['chickpea', 'curry', 'spicy']::text[]),
  ('paneer-butter-masala', 'Paneer Butter Masala', 'بانير بالزبدة ماسالا', 'Soft paneer cubes in a rich tomato, butter and cashew gravy.', 'main', 46.00, true, false, 1,
   array['paneer', 'tomato', 'butter', 'cream', 'cashew', 'onion', 'garam masala', 'fenugreek']::text[], array['dairy', 'tree_nut']::text[], 'paneer_curry', array['paneer', 'creamy', 'curry', 'rich']::text[]),
  ('peanut-chaat', 'Peanut Chaat', 'شات الفول السوداني', 'Roasted peanuts tossed with onion, tomato, cucumber, lemon and chaat masala.', 'starter', 24.00, true, true, 1,
   array['roasted peanut', 'onion', 'tomato', 'cucumber', 'lemon', 'chaat masala', 'coriander', 'green chili']::text[], array['peanut']::text[], 'chaat', array['street_food', 'nutty', 'tangy', 'fresh']::text[]),
  ('vegetable-samosa', 'Vegetable Samosa', 'سمبوسة خضار', 'Two crisp pastries filled with spiced potato and green peas.', 'starter', 18.00, true, true, 1,
   array['wheat flour', 'potato', 'green peas', 'cumin', 'coriander', 'green chili', 'sunflower oil']::text[], array['gluten']::text[], 'samosa', array['fried', 'street_food']::text[]),
  ('tandoori-chicken', 'Tandoori Chicken', 'دجاج تندوري', 'Half chicken marinated in yogurt and Kashmiri chili, charred in the tandoor.', 'main', 54.00, false, false, 2,
   array['chicken', 'yogurt', 'lemon', 'kashmiri chili', 'ginger', 'garlic', 'garam masala']::text[], array['dairy']::text[], 'tandoori_chicken', array['chicken', 'tandoor', 'grilled', 'smoky', 'high_protein']::text[]),
  ('chicken-tikka-masala', 'Chicken Tikka Masala', 'دجاج تكا ماسالا', 'Smoky chicken tikka in a creamy, spiced tomato masala.', 'main', 50.00, false, false, 2,
   array['chicken', 'yogurt', 'tomato', 'cream', 'onion', 'kashmiri chili', 'garam masala', 'butter']::text[], array['dairy']::text[], 'tikka_masala', array['chicken', 'creamy', 'curry', 'spicy', 'smoky']::text[]),
  ('lamb-biryani', 'Lamb Biryani', 'برياني لحم', 'Fragrant basmati layered with slow-cooked lamb, saffron, mint and fried onion.', 'main', 62.00, false, false, 2,
   array['basmati rice', 'lamb', 'yogurt', 'fried onion', 'saffron', 'mint', 'ghee', 'garam masala']::text[], array['dairy']::text[], 'biryani', array['lamb', 'rice', 'spicy', 'rich']::text[]),
  ('lamb-vindaloo', 'Lamb Vindaloo', 'فندالو لحم', 'Goan-style fiery lamb curry with potato, vinegar and Kashmiri chili. Very hot.', 'main', 58.00, false, false, 3,
   array['lamb', 'potato', 'vinegar', 'kashmiri chili', 'garlic', 'ginger', 'cumin', 'mustard seed']::text[], array['mustard']::text[], 'vindaloo', array['lamb', 'curry', 'spicy', 'tangy']::text[]),
  ('dal-tadka', 'Dal Tadka', 'دال تادكا', 'Yellow lentils tempered with cumin, garlic and dried red chili.', 'main', 32.00, true, true, 1,
   array['yellow lentil', 'tomato', 'onion', 'garlic', 'cumin', 'turmeric', 'dried red chili', 'vegetable oil']::text[], '{}'::text[], 'dal', array['lentil', 'curry', 'comfort']::text[]),
  ('garlic-naan', 'Garlic Naan', 'خبز نان بالثوم', 'Tandoor-baked flatbread brushed with garlic butter.', 'side', 12.00, true, false, 0,
   array['wheat flour', 'yogurt', 'butter', 'garlic', 'coriander']::text[], array['gluten', 'dairy']::text[], 'naan', array['bread', 'garlicky']::text[]),
  ('mango-lassi', 'Mango Lassi', 'لاسي المانجو', 'Chilled yogurt drink blended with Alphonso mango and cardamom.', 'drink', 16.00, true, false, 0,
   array['mango', 'yogurt', 'milk', 'sugar', 'cardamom']::text[], array['dairy']::text[], 'lassi', array['sweet', 'fresh']::text[]),
  ('masala-chai', 'Masala Chai', 'شاي ماسالا', 'Black tea brewed with milk, cardamom, ginger and cinnamon.', 'drink', 10.00, true, false, 0,
   array['black tea', 'milk', 'sugar', 'cardamom', 'ginger', 'cinnamon']::text[], array['dairy']::text[], 'masala_chai', array['sweet']::text[]),
  ('sweet-lime-soda', 'Sweet Lime Soda', 'صودا الليمون', 'Fresh lime with soda, sugar and a pinch of black salt.', 'drink', 9.00, true, true, 0,
   array['lime', 'soda water', 'sugar', 'black salt']::text[], '{}'::text[], 'lemonade', array['fresh', 'tangy']::text[]),
  ('gulab-jamun', 'Gulab Jamun', 'جلاب جامون', 'Warm milk dumplings soaked in rose and cardamom syrup.', 'dessert', 18.00, true, false, 0,
   array['milk solids', 'wheat flour', 'ghee', 'sugar syrup', 'cardamom', 'rose water']::text[], array['gluten', 'dairy']::text[], 'gulab_jamun', array['sweet', 'rich']::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'spice-route';

-- tandoor-house
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('murgh-makhani', 'Murgh Makhani', 'مرغ مكهني', 'Old-Delhi style butter chicken: tandoori chicken in a velvety tomato, butter and cashew sauce.', 'main', 54.00, false, false, 1,
   array['chicken', 'tomato', 'butter', 'cream', 'cashew', 'fenugreek', 'garam masala', 'ginger', 'garlic']::text[], array['dairy', 'tree_nut']::text[], 'butter_chicken', array['chicken', 'creamy', 'curry', 'rich', 'comfort']::text[]),
  ('chicken-65', 'Chicken 65', 'دجاج 65', 'Fiery Chennai-style fried chicken with curry leaves and red chili.', 'starter', 34.00, false, false, 3,
   array['chicken', 'rice flour', 'curry leaves', 'red chili', 'ginger', 'garlic', 'yogurt', 'sunflower oil']::text[], array['dairy']::text[], 'fried_chicken', array['chicken', 'fried', 'spicy', 'street_food']::text[]),
  ('palak-paneer', 'Palak Paneer', 'بالاك بانير', 'Paneer in a smooth spiced spinach sauce finished with cream.', 'main', 44.00, true, false, 1,
   array['spinach', 'paneer', 'onion', 'garlic', 'ginger', 'cream', 'cumin']::text[], array['dairy']::text[], 'paneer_curry', array['paneer', 'creamy', 'curry']::text[]),
  ('peanut-masala-salad', 'Peanut Masala Salad', 'سلطة الفول السوداني ماسالا', 'Roasted peanuts with onion, tomato, cucumber, lemon and coriander.', 'starter', 22.00, true, true, 1,
   array['roasted peanut', 'onion', 'tomato', 'cucumber', 'coriander', 'lemon', 'chaat masala']::text[], array['peanut']::text[], 'chaat', array['street_food', 'nutty', 'fresh', 'tangy', 'salad']::text[]),
  ('chicken-tikka', 'Chicken Tikka', 'دجاج تكا', 'Boneless chicken marinated in yogurt and spices, grilled in the tandoor.', 'main', 52.00, false, false, 2,
   array['chicken', 'yogurt', 'kashmiri chili', 'lemon', 'garlic', 'ginger', 'garam masala']::text[], array['dairy']::text[], 'tandoori_chicken', array['chicken', 'tandoor', 'grilled', 'smoky', 'high_protein']::text[]),
  ('lamb-korma', 'Lamb Korma', 'كورما لحم', 'Tender lamb in a mild, creamy almond and cashew sauce with saffron.', 'main', 60.00, false, false, 1,
   array['lamb', 'yogurt', 'cream', 'cashew', 'almond', 'onion', 'cardamom', 'saffron']::text[], array['dairy', 'tree_nut']::text[], 'korma', array['lamb', 'creamy', 'curry', 'rich']::text[]),
  ('vegetable-korma', 'Vegetable Korma', 'كورما خضار', 'Seasonal vegetables in a mild coconut and cashew sauce.', 'main', 40.00, true, true, 0,
   array['mixed vegetables', 'coconut milk', 'cashew', 'onion', 'cardamom', 'turmeric']::text[], array['tree_nut']::text[], 'korma', array['creamy', 'curry']::text[]),
  ('hyderabadi-chicken-biryani', 'Hyderabadi Chicken Biryani', 'برياني دجاج حيدر أبادي', 'Dum-cooked basmati with spiced chicken, mint, saffron and fried onion.', 'main', 56.00, false, false, 2,
   array['basmati rice', 'chicken', 'yogurt', 'fried onion', 'mint', 'saffron', 'ghee']::text[], array['dairy']::text[], 'biryani', array['chicken', 'rice', 'spicy']::text[]),
  ('dal-makhani', 'Dal Makhani', 'دال مكهني', 'Black lentils and kidney beans slow-cooked overnight with butter and cream.', 'main', 36.00, true, false, 1,
   array['black lentil', 'kidney bean', 'butter', 'cream', 'tomato', 'garlic', 'ginger']::text[], array['dairy']::text[], 'dal', array['lentil', 'creamy', 'rich', 'comfort']::text[]),
  ('aloo-samosa', 'Aloo Samosa', 'سمبوسة بطاطس', 'Crisp pastry with spiced potato and peas.', 'starter', 16.00, true, true, 1,
   array['wheat flour', 'potato', 'green peas', 'cumin', 'green chili', 'sunflower oil']::text[], array['gluten']::text[], 'samosa', array['fried', 'street_food']::text[]),
  ('butter-naan', 'Butter Naan', 'خبز نان بالزبدة', 'Soft tandoor flatbread brushed with butter.', 'side', 11.00, true, false, 0,
   array['wheat flour', 'yogurt', 'butter']::text[], array['gluten', 'dairy']::text[], 'naan', array['bread']::text[]),
  ('masala-chai', 'Masala Chai', 'شاي ماسالا', 'Spiced milk tea with cardamom and ginger.', 'drink', 10.00, true, false, 0,
   array['black tea', 'milk', 'sugar', 'cardamom', 'ginger']::text[], array['dairy']::text[], 'masala_chai', array['sweet']::text[]),
  ('lemon-mint-cooler', 'Lemon Mint Cooler', 'ليمون بالنعناع', 'Fresh lemon and mint over soda.', 'drink', 12.00, true, true, 0,
   array['lemon', 'mint', 'sugar', 'soda water']::text[], '{}'::text[], 'lemonade', array['fresh']::text[]),
  ('kulfi', 'Pistachio Kulfi', 'كلفي بالفستق', 'Dense Indian ice cream with pistachio, cardamom and saffron.', 'dessert', 16.00, true, false, 0,
   array['milk', 'sugar', 'pistachio', 'cardamom', 'saffron']::text[], array['dairy', 'tree_nut']::text[], 'kulfi', array['pistachio', 'sweet']::text[]),
  ('gulab-jamun', 'Gulab Jamun', 'جلاب جامون', 'Milk dumplings in warm rose syrup.', 'dessert', 17.00, true, false, 0,
   array['milk solids', 'wheat flour', 'ghee', 'sugar syrup', 'rose water']::text[], array['gluten', 'dairy']::text[], 'gulab_jamun', array['sweet', 'rich']::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'tandoor-house';

-- ember-burger
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('double-smash', 'Double Smash', 'دبل سماش', 'Two smashed beef patties, cheddar, pickles and onion on a toasted sesame bun.', 'main', 48.00, false, false, 0,
   array['beef patty', 'sesame bun', 'cheddar', 'pickles', 'onion', 'ketchup']::text[], array['gluten', 'dairy', 'sesame']::text[], 'smash_burger', array['beef', 'burger', 'grilled', 'cheesy', 'high_protein']::text[]),
  ('spicy-jalapeno-smash', 'Spicy Jalapeño Smash', 'سماش هالبينو حار', 'Smashed beef, pepper jack, fresh jalapeño and chipotle mayo.', 'main', 46.00, false, false, 2,
   array['beef patty', 'sesame bun', 'pepper jack cheese', 'jalapeno', 'chipotle mayo', 'onion']::text[], array['gluten', 'dairy', 'egg', 'sesame']::text[], 'smash_burger', array['beef', 'burger', 'spicy', 'cheesy']::text[]),
  ('smoky-bbq-smash', 'Smoky BBQ Smash', 'سماش باربكيو مدخن', 'Beef, cheddar, BBQ sauce and crispy onions.', 'main', 50.00, false, false, 1,
   array['beef patty', 'sesame bun', 'cheddar', 'bbq sauce', 'onion', 'wheat flour']::text[], array['gluten', 'dairy', 'sesame']::text[], 'smash_burger', array['beef', 'burger', 'smoky', 'cheesy']::text[]),
  ('crispy-chicken-burger', 'Crispy Chicken Burger', 'برجر دجاج مقرمش', 'Buttermilk fried chicken, lettuce, pickles and mayo on brioche.', 'main', 40.00, false, false, 1,
   array['chicken breast', 'wheat flour', 'buttermilk', 'brioche bun', 'lettuce', 'pickles', 'mayonnaise']::text[], array['gluten', 'dairy', 'egg']::text[], 'chicken_burger', array['chicken', 'fried', 'burger']::text[]),
  ('garden-veggie-burger', 'Garden Veggie Burger', 'برجر خضار', 'Chickpea and vegetable patty with lettuce, tomato and garlic mayo.', 'main', 38.00, true, false, 0,
   array['chickpea', 'carrot', 'green peas', 'breadcrumbs', 'sesame bun', 'lettuce', 'tomato', 'garlic mayo']::text[], array['gluten', 'egg', 'sesame']::text[], 'veggie_burger', array['chickpea', 'burger']::text[]),
  ('truffle-fries', 'Truffle Fries', 'بطاطس بالكمأة', 'Fries tossed in truffle oil, parmesan and parsley.', 'side', 24.00, true, false, 0,
   array['potato', 'truffle oil', 'parmesan', 'parsley', 'sunflower oil']::text[], array['dairy']::text[], 'fries', array['truffle', 'fried']::text[]),
  ('classic-fries', 'Classic Fries', 'بطاطس مقلية', 'Skin-on fries with sea salt.', 'side', 14.00, true, true, 0,
   array['potato', 'sunflower oil', 'sea salt']::text[], '{}'::text[], 'fries', array['fried', 'kids_friendly']::text[]),
  ('loaded-cheese-fries', 'Loaded Cheese Fries', 'بطاطس محملة بالجبن', 'Fries with cheddar sauce, smoked beef brisket, jalapeño and spring onion.', 'side', 26.00, false, false, 1,
   array['potato', 'sunflower oil', 'cheddar sauce', 'beef brisket', 'jalapeno', 'spring onion']::text[], array['dairy']::text[], 'loaded_fries', array['beef', 'cheesy', 'fried', 'sharing']::text[]),
  ('onion-rings', 'Onion Rings', 'حلقات البصل', 'Buttermilk-battered onion rings.', 'side', 18.00, true, false, 0,
   array['onion', 'wheat flour', 'buttermilk', 'sunflower oil']::text[], array['gluten', 'dairy']::text[], 'onion_rings', array['fried']::text[]),
  ('vanilla-shake', 'Vanilla Shake', 'ميلك شيك فانيلا', 'Thick vanilla milkshake with whipped cream.', 'drink', 22.00, true, false, 0,
   array['milk', 'vanilla ice cream', 'vanilla', 'whipped cream']::text[], array['dairy']::text[], 'milkshake', array['sweet']::text[]),
  ('chocolate-shake', 'Chocolate Shake', 'ميلك شيك شوكولاتة', 'Chocolate ice cream shake with cocoa and whipped cream.', 'drink', 22.00, true, false, 0,
   array['milk', 'chocolate ice cream', 'cocoa', 'whipped cream']::text[], array['dairy']::text[], 'milkshake', array['chocolate', 'sweet']::text[]),
  ('fresh-lemonade', 'Fresh Lemonade', 'ليموناضة', 'Squeezed lemons, mint and a little sugar.', 'drink', 12.00, true, true, 0,
   array['lemon', 'sugar', 'water', 'mint']::text[], '{}'::text[], 'lemonade', array['fresh']::text[]),
  ('cola', 'Cola', 'كولا', 'Chilled can of cola.', 'drink', 8.00, true, true, 0,
   array['cola']::text[], '{}'::text[], 'soft_drink', '{}'::text[]),
  ('brownie-sundae', 'Brownie Sundae', 'براوني صنداي', 'Warm walnut brownie with vanilla ice cream.', 'dessert', 24.00, true, false, 0,
   array['dark chocolate', 'wheat flour', 'butter', 'egg', 'sugar', 'walnut', 'vanilla ice cream']::text[], array['gluten', 'dairy', 'egg', 'tree_nut']::text[], 'brownie', array['chocolate', 'sweet', 'rich']::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'ember-burger';

-- smash-lab
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('classic-smash', 'Classic Smash', 'كلاسيك سماش', 'Crispy-edged smashed beef patty, American cheese, pickles, onion, ketchup and mustard on a potato bun.', 'main', 42.00, false, false, 0,
   array['beef patty', 'potato bun', 'american cheese', 'pickles', 'onion', 'ketchup', 'mustard']::text[], array['gluten', 'dairy', 'mustard']::text[], 'smash_burger', array['beef', 'burger', 'grilled', 'cheesy']::text[]),
  ('triple-smash', 'Triple Smash', 'تريبل سماش', 'Three smashed patties, triple cheese. For serious appetites.', 'main', 56.00, false, false, 0,
   array['beef patty', 'potato bun', 'american cheese', 'pickles', 'onion', 'ketchup', 'mustard']::text[], array['gluten', 'dairy', 'mustard']::text[], 'smash_burger', array['beef', 'burger', 'cheesy', 'high_protein', 'rich']::text[]),
  ('mushroom-swiss-smash', 'Mushroom Swiss Smash', 'سماش بالفطر والجبن السويسري', 'Beef, Swiss cheese, sautéed mushrooms, caramelised onion and garlic aioli.', 'main', 47.00, false, false, 0,
   array['beef patty', 'potato bun', 'swiss cheese', 'mushroom', 'caramelised onion', 'garlic aioli']::text[], array['gluten', 'dairy', 'egg']::text[], 'smash_burger', array['beef', 'mushroom', 'burger', 'cheesy']::text[]),
  ('protein-style-smash', 'Protein-Style Smash', 'سماش بخس بدون خبز', 'Double beef and American cheese wrapped in crisp lettuce instead of a bun.', 'main', 44.00, false, false, 0,
   array['beef patty', 'iceberg lettuce', 'american cheese', 'pickles', 'onion', 'mustard']::text[], array['dairy', 'mustard']::text[], 'smash_burger', array['beef', 'burger', 'low_carb', 'high_protein']::text[]),
  ('nashville-hot-chicken', 'Nashville Hot Chicken', 'دجاج ناشفيل الحار', 'Fried chicken thigh dipped in cayenne hot oil, with pickles and slaw.', 'main', 44.00, false, false, 3,
   array['chicken thigh', 'wheat flour', 'buttermilk', 'cayenne', 'hot chili oil', 'potato bun', 'pickles', 'coleslaw']::text[], array['gluten', 'dairy', 'egg']::text[], 'chicken_burger', array['chicken', 'fried', 'spicy', 'burger']::text[]),
  ('grilled-chicken-lettuce-wrap', 'Grilled Chicken Lettuce Wrap', 'دجاج مشوي بالخس', 'Grilled chicken breast, tomato and cheese in lettuce leaves with garlic aioli.', 'main', 38.00, false, false, 0,
   array['chicken breast', 'iceberg lettuce', 'tomato', 'pickles', 'american cheese', 'garlic aioli']::text[], array['dairy', 'egg']::text[], 'chicken_burger', array['chicken', 'grilled', 'low_carb', 'high_protein']::text[]),
  ('halloumi-burger', 'Halloumi Burger', 'برجر حلومي', 'Grilled halloumi with roasted pepper, rocket and basil-pine nut pesto.', 'main', 39.00, true, false, 0,
   array['halloumi', 'potato bun', 'roasted red pepper', 'rocket', 'basil', 'pine nut', 'parmesan']::text[], array['gluten', 'dairy', 'tree_nut']::text[], 'veggie_burger', array['halloumi', 'burger', 'grilled']::text[]),
  ('sweet-potato-fries', 'Sweet Potato Fries', 'بطاطا حلوة مقلية', 'Sweet potato fries with smoked paprika.', 'side', 18.00, true, true, 0,
   array['sweet potato', 'sunflower oil', 'sea salt', 'smoked paprika']::text[], '{}'::text[], 'fries', array['fried', 'smoky']::text[]),
  ('lab-fries', 'Lab Fries', 'بطاطس اللاب', 'Thin, crispy fries with sea salt.', 'side', 15.00, true, true, 0,
   array['potato', 'sunflower oil', 'sea salt']::text[], '{}'::text[], 'fries', array['fried', 'kids_friendly']::text[]),
  ('cheesy-loaded-fries', 'Cheesy Loaded Fries', 'بطاطس بالجبن', 'Fries with cheddar sauce, jalapeño and spring onion.', 'side', 24.00, true, false, 1,
   array['potato', 'sunflower oil', 'cheddar sauce', 'jalapeno', 'spring onion']::text[], array['dairy']::text[], 'loaded_fries', array['cheesy', 'fried', 'sharing']::text[]),
  ('crispy-onion-rings', 'Crispy Onion Rings', 'حلقات بصل مقرمشة', 'Light, sparkling-water battered onion rings.', 'side', 16.00, true, true, 0,
   array['onion', 'wheat flour', 'sparkling water', 'sunflower oil']::text[], array['gluten']::text[], 'onion_rings', array['fried']::text[]),
  ('salted-caramel-shake', 'Salted Caramel Shake', 'ميلك شيك كراميل مملح', 'Vanilla shake swirled with salted caramel.', 'drink', 23.00, true, false, 0,
   array['milk', 'vanilla ice cream', 'salted caramel']::text[], array['dairy']::text[], 'milkshake', array['sweet']::text[]),
  ('peach-iced-tea', 'Peach Iced Tea', 'شاي مثلج بالخوخ', 'House-brewed black tea with peach and lemon.', 'drink', 10.00, true, true, 0,
   array['black tea', 'peach', 'lemon', 'sugar']::text[], '{}'::text[], 'iced_tea', array['fresh']::text[]),
  ('fudge-brownie', 'Fudge Brownie', 'براوني فدج', 'Dense dark chocolate brownie.', 'dessert', 16.00, true, false, 0,
   array['dark chocolate', 'butter', 'egg', 'sugar', 'wheat flour', 'cocoa']::text[], array['gluten', 'dairy', 'egg']::text[], 'brownie', array['chocolate', 'sweet', 'rich']::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'smash-lab';

-- bella-napoli
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('margherita-pizza', 'Margherita Pizza', 'بيتزا مارغريتا', 'Wood-fired pizza with San Marzano tomato, fior di latte mozzarella and basil.', 'main', 44.00, true, false, 0,
   array['wheat flour', 'tomato', 'mozzarella', 'basil', 'olive oil']::text[], array['gluten', 'dairy']::text[], 'margherita_pizza', array['pizza', 'cheesy', 'baked']::text[]),
  ('diavola-pizza', 'Diavola Pizza', 'بيتزا ديافولا', 'Spicy beef pepperoni, mozzarella, chili flakes and chili honey.', 'main', 52.00, false, false, 2,
   array['wheat flour', 'tomato', 'mozzarella', 'beef pepperoni', 'chili flakes', 'chili honey']::text[], array['gluten', 'dairy']::text[], 'spicy_pizza', array['pizza', 'spicy', 'beef', 'cheesy', 'baked']::text[]),
  ('mushroom-risotto', 'Mushroom Risotto', 'ريزوتو الفطر', 'Creamy arborio rice with mixed mushrooms and parmesan. Gluten-free.', 'main', 54.00, true, false, 0,
   array['arborio rice', 'mushroom', 'parmesan', 'butter', 'vegetable stock', 'onion', 'garlic']::text[], array['dairy']::text[], 'risotto', array['mushroom', 'creamy', 'rice', 'comfort']::text[]),
  ('grilled-salmon', 'Grilled Salmon', 'سلمون مشوي', 'Grilled salmon fillet with lemon, rosemary potatoes and asparagus. Gluten-free.', 'main', 78.00, false, false, 0,
   array['salmon', 'lemon', 'olive oil', 'rosemary', 'roasted potato', 'asparagus']::text[], array['fish']::text[], 'grilled_fish', array['salmon', 'fish', 'grilled', 'light', 'high_protein']::text[]),
  ('penne-arrabbiata', 'Penne Arrabbiata', 'بيني أرابياتا', 'Penne in a garlicky tomato and chili sauce.', 'main', 40.00, true, true, 2,
   array['penne pasta', 'tomato', 'garlic', 'chili flakes', 'olive oil', 'parsley']::text[], array['gluten']::text[], 'pasta_tomato', array['pasta', 'spicy', 'garlicky']::text[]),
  ('shrimp-linguine', 'Shrimp Linguine', 'لينغويني بالروبيان', 'Linguine with shrimp, garlic, cherry tomato and a little chili.', 'main', 62.00, false, false, 1,
   array['linguine pasta', 'shrimp', 'garlic', 'cherry tomato', 'chili flakes', 'olive oil', 'parsley']::text[], array['gluten', 'shellfish']::text[], 'pasta_tomato', array['shrimp', 'pasta', 'garlicky']::text[]),
  ('fettuccine-alfredo', 'Fettuccine Alfredo', 'فيتوتشيني ألفريدو', 'Fresh egg fettuccine in butter, cream and parmesan.', 'main', 48.00, true, false, 0,
   array['fresh egg fettuccine', 'cream', 'parmesan', 'butter']::text[], array['gluten', 'dairy', 'egg']::text[], 'pasta_cream', array['pasta', 'creamy', 'cheesy', 'rich']::text[]),
  ('chicken-pesto-penne', 'Chicken Pesto Penne', 'بيني بالدجاج والبيستو', 'Penne with grilled chicken in a creamy basil and pine nut pesto.', 'main', 50.00, false, false, 0,
   array['penne pasta', 'chicken', 'basil', 'pine nut', 'parmesan', 'cream', 'garlic']::text[], array['gluten', 'dairy', 'tree_nut']::text[], 'pasta_cream', array['chicken', 'pasta', 'herby', 'creamy']::text[]),
  ('burrata-caprese', 'Burrata Caprese', 'بوراتا كابريزي', 'Whole burrata with cherry tomatoes, basil and balsamic. Gluten-free.', 'starter', 42.00, true, false, 0,
   array['burrata', 'cherry tomato', 'basil', 'olive oil', 'balsamic vinegar']::text[], array['dairy']::text[], 'burrata', array['cheese', 'fresh']::text[]),
  ('chicken-caesar-salad', 'Chicken Caesar Salad', 'سلطة سيزر بالدجاج', 'Romaine, grilled chicken, parmesan, croutons and anchovy Caesar dressing.', 'starter', 36.00, false, false, 0,
   array['romaine lettuce', 'chicken', 'parmesan', 'croutons', 'egg yolk', 'anchovy', 'lemon', 'garlic']::text[], array['gluten', 'dairy', 'egg', 'fish']::text[], 'caesar_salad', array['chicken', 'salad']::text[]),
  ('rocket-parmesan-salad', 'Rocket & Parmesan Salad', 'سلطة الجرجير والبارميزان', 'Peppery rocket, shaved parmesan, cherry tomato and lemon. Gluten-free.', 'side', 22.00, true, false, 0,
   array['rocket', 'parmesan', 'cherry tomato', 'lemon', 'olive oil']::text[], array['dairy']::text[], 'green_salad', array['salad', 'fresh', 'light']::text[]),
  ('tiramisu', 'Tiramisu', 'تيراميسو', 'Espresso-soaked ladyfingers layered with mascarpone cream and cocoa.', 'dessert', 28.00, true, false, 0,
   array['mascarpone', 'ladyfingers', 'espresso', 'egg', 'cocoa', 'sugar']::text[], array['gluten', 'dairy', 'egg']::text[], 'tiramisu', array['coffee', 'sweet']::text[]),
  ('panna-cotta', 'Panna Cotta', 'بانا كوتا', 'Vanilla cream set with agar, topped with berry compote. Gluten-free.', 'dessert', 24.00, true, false, 0,
   array['cream', 'milk', 'sugar', 'vanilla', 'agar', 'berry compote']::text[], array['dairy']::text[], 'panna_cotta', array['sweet', 'creamy']::text[]),
  ('limonata', 'Limonata', 'ليموناتا', 'Sparkling Italian lemon soda.', 'drink', 12.00, true, true, 0,
   array['lemon', 'sugar', 'sparkling water']::text[], '{}'::text[], 'lemonade', array['fresh']::text[]),
  ('sparkling-water', 'Sparkling Water', 'مياه غازية', 'Italian sparkling mineral water.', 'drink', 8.00, true, true, 0,
   array['sparkling water']::text[], '{}'::text[], 'water', '{}'::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'bella-napoli';

-- najd-kitchen
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('lamb-kabsa', 'Lamb Kabsa', 'كبسة لحم', 'Slow-cooked lamb on spiced basmati rice with dried lime, raisins and toasted almonds.', 'main', 68.00, false, false, 1,
   array['lamb', 'basmati rice', 'tomato', 'onion', 'kabsa spice', 'dried lime', 'raisin', 'almond']::text[], array['tree_nut']::text[], 'kabsa', array['lamb', 'rice', 'comfort', 'sharing']::text[]),
  ('chicken-mandi', 'Chicken Mandi', 'مندي دجاج', 'Smoked chicken over fragrant mandi rice.', 'main', 55.00, false, false, 0,
   array['chicken', 'basmati rice', 'mandi spice', 'onion', 'ghee']::text[], array['dairy']::text[], 'mandi', array['chicken', 'rice', 'smoky']::text[]),
  ('lamb-mandi', 'Lamb Mandi', 'مندي لحم', 'Underground-oven lamb on smoky mandi rice.', 'main', 72.00, false, false, 0,
   array['lamb', 'basmati rice', 'mandi spice', 'onion']::text[], '{}'::text[], 'mandi', array['lamb', 'rice', 'smoky', 'sharing']::text[]),
  ('chicken-saleeg', 'Chicken Saleeg', 'سليق دجاج', 'Creamy Hijazi rice cooked in milk and butter, topped with chicken.', 'main', 46.00, false, false, 0,
   array['chicken', 'short grain rice', 'milk', 'butter', 'cardamom']::text[], array['dairy']::text[], 'saleeg', array['chicken', 'creamy', 'rice', 'comfort']::text[]),
  ('vegetable-kabsa', 'Vegetable Kabsa', 'كبسة خضار', 'Kabsa-spiced rice with chickpeas, carrot, zucchini and almonds.', 'main', 38.00, true, true, 1,
   array['basmati rice', 'chickpea', 'carrot', 'zucchini', 'tomato', 'kabsa spice', 'almond']::text[], array['tree_nut']::text[], 'kabsa', array['rice', 'chickpea']::text[]),
  ('jareesh', 'Jareesh', 'جريش', 'Najdi cracked wheat cooked with yogurt and topped with caramelised onion.', 'main', 32.00, true, false, 0,
   array['cracked wheat', 'yogurt', 'onion', 'butter', 'cumin']::text[], array['gluten', 'dairy']::text[], 'jareesh', array['comfort']::text[]),
  ('meat-mutabbaq', 'Meat Mutabbaq', 'مطبق لحم', 'Crisp folded pastry stuffed with spiced minced beef, egg and leek.', 'starter', 24.00, false, false, 1,
   array['wheat flour', 'minced beef', 'egg', 'leek', 'onion']::text[], array['gluten', 'egg']::text[], 'mutabbaq', array['beef', 'street_food']::text[]),
  ('cheese-sambousek', 'Cheese Sambousek', 'سمبوسك جبن', 'Fried pastries filled with akkawi cheese and parsley.', 'starter', 18.00, true, false, 0,
   array['wheat flour', 'akkawi cheese', 'parsley', 'sunflower oil']::text[], array['gluten', 'dairy']::text[], 'samosa', array['cheese', 'fried']::text[]),
  ('dates-platter', 'Dates Platter', 'طبق تمور', 'Khalas, Sukkari and Ajwa dates from Qassim and Madinah.', 'side', 18.00, true, true, 0,
   array['khalas dates', 'sukkari dates', 'ajwa dates']::text[], '{}'::text[], 'dates_platter', array['dates', 'sweet']::text[]),
  ('pistachio-kunafa', 'Pistachio Kunafa', 'كنافة بالفستق', 'Crisp kataifi over melted akkawi cheese, soaked in syrup and loaded with pistachio.', 'dessert', 32.00, true, false, 0,
   array['kataifi pastry', 'akkawi cheese', 'pistachio', 'sugar syrup', 'ghee']::text[], array['gluten', 'dairy', 'tree_nut']::text[], 'kunafa', array['pistachio', 'sweet', 'cheese']::text[]),
  ('luqaimat', 'Luqaimat', 'لقيمات', 'Golden fried dough balls drizzled with date syrup and sesame.', 'dessert', 20.00, true, true, 0,
   array['wheat flour', 'yeast', 'date syrup', 'sesame seeds', 'sunflower oil']::text[], array['gluten', 'sesame']::text[], 'luqaimat', array['dates', 'sweet', 'fried']::text[]),
  ('saudi-coffee', 'Saudi Coffee', 'قهوة سعودية', 'Light-roast Arabic coffee with cardamom, saffron and clove.', 'drink', 14.00, true, true, 0,
   array['arabic coffee beans', 'cardamom', 'saffron', 'clove']::text[], '{}'::text[], 'saudi_coffee', array['coffee']::text[]),
  ('laban', 'Laban', 'لبن', 'Cold, lightly salted laban with dried mint.', 'drink', 8.00, true, false, 0,
   array['laban', 'mint', 'sea salt']::text[], array['dairy']::text[], 'laban', array['fresh']::text[]),
  ('fresh-orange-juice', 'Fresh Orange Juice', 'عصير برتقال طازج', 'Freshly squeezed oranges.', 'drink', 14.00, true, true, 0,
   array['orange']::text[], '{}'::text[], 'fresh_juice', array['fresh']::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'najd-kitchen';

-- cedar-olive
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('falafel-wrap', 'Falafel Wrap', 'لفافة فلافل', 'Crispy chickpea falafel with tahini, tomato and pickled turnip in pita.', 'main', 26.00, true, true, 1,
   array['chickpea', 'parsley', 'onion', 'garlic', 'cumin', 'tahini', 'pita bread', 'tomato', 'pickled turnip']::text[], array['gluten', 'sesame']::text[], 'falafel', array['chickpea', 'wrap', 'fried', 'street_food']::text[]),
  ('halloumi-wrap', 'Halloumi Wrap', 'لفافة حلومي', 'Grilled halloumi with tomato, cucumber, mint and olives in pita.', 'main', 28.00, true, false, 0,
   array['halloumi', 'pita bread', 'tomato', 'cucumber', 'mint', 'olive']::text[], array['gluten', 'dairy']::text[], 'grilled_halloumi', array['halloumi', 'wrap', 'grilled']::text[]),
  ('chicken-shawarma-plate', 'Chicken Shawarma Plate', 'صحن شاورما دجاج', 'Sliced chicken shawarma with garlic toum, pickles, fries and pita.', 'main', 46.00, false, false, 1,
   array['chicken', 'yogurt', 'seven spices', 'garlic', 'lemon', 'pickles', 'potato', 'pita bread']::text[], array['gluten', 'dairy']::text[], 'shawarma', array['chicken', 'garlicky', 'grilled']::text[]),
  ('beef-shawarma-wrap', 'Beef Shawarma Wrap', 'شاورما لحم', 'Beef shawarma with tahini, onion, parsley and sumac.', 'main', 32.00, false, false, 1,
   array['beef', 'tahini', 'pita bread', 'onion', 'parsley', 'pickles', 'sumac']::text[], array['gluten', 'sesame']::text[], 'shawarma', array['beef', 'wrap']::text[]),
  ('mixed-grill', 'Mixed Grill', 'مشاوي مشكلة', 'Lamb kofta, shish tawook and lamb cubes with grilled tomato and toum.', 'main', 72.00, false, false, 0,
   array['lamb', 'chicken', 'yogurt', 'onion', 'tomato', 'garlic', 'lemon', 'seven spices']::text[], array['dairy']::text[], 'mixed_grill', array['lamb', 'chicken', 'grilled', 'sharing', 'high_protein']::text[]),
  ('hummus', 'Hummus', 'حمص', 'Silky chickpea and tahini dip with olive oil.', 'starter', 20.00, true, true, 0,
   array['chickpea', 'tahini', 'lemon', 'garlic', 'olive oil']::text[], array['sesame']::text[], 'hummus', array['chickpea', 'creamy']::text[]),
  ('mutabbal', 'Mutabbal', 'متبل', 'Smoky roasted eggplant with tahini and lemon.', 'starter', 22.00, true, true, 0,
   array['eggplant', 'tahini', 'lemon', 'garlic', 'olive oil']::text[], array['sesame']::text[], 'mutabbal', array['smoky']::text[]),
  ('fattoush', 'Fattoush', 'فتوش', 'Crisp salad with fried pita, sumac and pomegranate molasses.', 'starter', 24.00, true, true, 0,
   array['lettuce', 'tomato', 'cucumber', 'radish', 'fried pita bread', 'sumac', 'pomegranate molasses', 'olive oil', 'mint']::text[], array['gluten']::text[], 'fattoush', array['salad', 'fresh', 'tangy']::text[]),
  ('tabbouleh', 'Tabbouleh', 'تبولة', 'Parsley, bulgur, tomato and mint with lemon and olive oil.', 'starter', 22.00, true, true, 0,
   array['parsley', 'bulgur', 'tomato', 'onion', 'mint', 'lemon', 'olive oil']::text[], array['gluten']::text[], 'tabbouleh', array['salad', 'fresh', 'herby']::text[]),
  ('grilled-halloumi-plate', 'Grilled Halloumi Plate', 'صحن حلومي مشوي', 'Grilled halloumi slices with tomato, cucumber and zaatar.', 'starter', 28.00, true, false, 0,
   array['halloumi', 'tomato', 'cucumber', 'olive oil', 'zaatar']::text[], array['dairy', 'sesame']::text[], 'grilled_halloumi', array['halloumi', 'grilled', 'cheese']::text[]),
  ('kunafa-nabulsieh', 'Kunafa Nabulsieh', 'كنافة نابلسية', 'Nablus-style kunafa: soft cheese under kataifi, orange-blossom syrup and crushed pistachio.', 'dessert', 30.00, true, false, 0,
   array['nabulsi cheese', 'kataifi pastry', 'pistachio', 'sugar syrup', 'ghee', 'orange blossom water']::text[], array['gluten', 'dairy', 'tree_nut']::text[], 'kunafa', array['pistachio', 'sweet', 'cheese']::text[]),
  ('ayran', 'Ayran', 'عيران', 'Chilled salted yogurt drink.', 'drink', 9.00, true, false, 0,
   array['yogurt', 'water', 'sea salt']::text[], array['dairy']::text[], 'ayran', array['fresh']::text[]),
  ('lemon-mint', 'Lemon Mint', 'ليمون نعناع', 'Blended lemon and fresh mint.', 'drink', 12.00, true, true, 0,
   array['lemon', 'mint', 'sugar', 'ice']::text[], '{}'::text[], 'lemonade', array['fresh']::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'cedar-olive';

-- sakura-sushi
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('salmon-sashimi', 'Salmon Sashimi', 'ساشيمي سلمون', 'Eight slices of fresh Norwegian salmon with daikon, wasabi and pickled ginger. Gluten-free.', 'starter', 48.00, false, false, 0,
   array['salmon', 'daikon', 'wasabi', 'pickled ginger']::text[], array['fish']::text[], 'sashimi', array['salmon', 'fish', 'raw', 'light', 'fresh']::text[]),
  ('edamame', 'Edamame', 'إدامامي', 'Steamed soybeans with sea salt.', 'starter', 16.00, true, true, 0,
   array['edamame', 'sea salt']::text[], array['soy']::text[], 'edamame', array['light', 'fresh']::text[]),
  ('miso-soup', 'Miso Soup', 'حساء الميسو', 'Miso broth with tofu, wakame and spring onion.', 'starter', 14.00, true, true, 0,
   array['miso paste', 'tofu', 'wakame', 'spring onion', 'kombu']::text[], array['soy']::text[], 'miso_soup', array['soup', 'tofu', 'light']::text[]),
  ('chicken-gyoza', 'Chicken Gyoza', 'جيوزا دجاج', 'Pan-fried chicken and cabbage dumplings with soy dipping sauce.', 'starter', 26.00, false, false, 0,
   array['wheat flour', 'chicken', 'cabbage', 'ginger', 'soy sauce', 'sesame oil']::text[], array['gluten', 'sesame', 'soy']::text[], 'gyoza', array['chicken', 'fried']::text[]),
  ('spicy-tuna-roll', 'Spicy Tuna Roll', 'رول تونة حار', 'Tuna, spicy mayo and sriracha rolled with sesame.', 'main', 42.00, false, false, 2,
   array['tuna', 'sushi rice', 'nori', 'spicy mayo', 'sriracha', 'sesame seeds']::text[], array['egg', 'sesame', 'fish']::text[], 'sushi_roll', array['tuna', 'raw', 'spicy']::text[]),
  ('salmon-avocado-roll', 'Salmon Avocado Roll', 'رول سلمون وأفوكادو', 'Salmon and avocado maki with sesame.', 'main', 40.00, false, false, 0,
   array['salmon', 'avocado', 'sushi rice', 'nori', 'sesame seeds']::text[], array['sesame', 'fish']::text[], 'sushi_roll', array['salmon', 'raw', 'fresh']::text[]),
  ('shrimp-tempura-roll', 'Shrimp Tempura Roll', 'رول تمبورا روبيان', 'Crispy shrimp tempura and avocado with sweet soy glaze.', 'main', 44.00, false, false, 0,
   array['shrimp', 'wheat flour', 'sushi rice', 'nori', 'avocado', 'soy sauce']::text[], array['gluten', 'soy', 'shellfish']::text[], 'sushi_roll', array['shrimp', 'fried']::text[]),
  ('chicken-katsu-curry', 'Chicken Katsu Curry', 'كاتسو كاري دجاج', 'Panko-crumbed chicken cutlet with Japanese curry and rice.', 'main', 52.00, false, false, 1,
   array['chicken', 'panko breadcrumbs', 'egg', 'japanese rice', 'carrot', 'potato', 'onion', 'curry roux']::text[], array['gluten', 'egg']::text[], 'katsu_curry', array['chicken', 'fried', 'curry', 'comfort']::text[]),
  ('chicken-ramen', 'Chicken Ramen', 'رامن دجاج', 'Rich chicken broth with wheat noodles, soft egg and nori.', 'main', 48.00, false, false, 1,
   array['wheat noodles', 'chicken broth', 'chicken', 'soft-boiled egg', 'soy sauce', 'spring onion', 'nori']::text[], array['gluten', 'egg', 'soy']::text[], 'ramen', array['chicken', 'soup', 'comfort']::text[]),
  ('spicy-miso-ramen', 'Spicy Miso Tofu Ramen', 'رامن ميسو حار بالتوفو', 'Vegan miso broth with tofu, corn, chili oil and sesame.', 'main', 44.00, true, true, 2,
   array['wheat noodles', 'miso paste', 'tofu', 'corn', 'hot chili oil', 'spring onion', 'sesame seeds']::text[], array['gluten', 'sesame', 'soy']::text[], 'ramen', array['tofu', 'soup', 'spicy']::text[]),
  ('mochi', 'Red Bean Mochi', 'موتشي الفاصوليا الحمراء', 'Soft rice cakes filled with sweet red bean. Gluten-free.', 'dessert', 18.00, true, true, 0,
   array['glutinous rice flour', 'sugar', 'red bean paste']::text[], '{}'::text[], 'mochi', array['sweet']::text[]),
  ('green-tea', 'Green Tea', 'شاي أخضر', 'Hot Japanese sencha.', 'drink', 10.00, true, true, 0,
   array['green tea']::text[], '{}'::text[], 'green_tea', array['light']::text[]),
  ('iced-matcha-latte', 'Iced Matcha Latte', 'ماتشا لاتيه مثلج', 'Ceremonial matcha over cold milk.', 'drink', 18.00, true, false, 0,
   array['matcha', 'milk', 'ice']::text[], array['dairy']::text[], 'matcha_latte', '{}'::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'sakura-sushi';

-- green-bowl
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('falafel-bowl', 'Falafel Bowl', 'بول فلافل', 'Baked falafel on quinoa with hummus, cucumber, tomato and pickled onion.', 'main', 38.00, true, true, 0,
   array['chickpea', 'parsley', 'garlic', 'cumin', 'quinoa', 'tahini', 'cucumber', 'tomato', 'pickled red onion', 'lemon']::text[], array['sesame']::text[], 'falafel', array['chickpea', 'bowl', 'fresh']::text[]),
  ('spicy-chickpea-bowl', 'Spicy Chickpea Bowl', 'بول الحمص الحار', 'Harissa-roasted chickpeas, brown rice, sweet potato and kale with tahini dressing.', 'main', 36.00, true, true, 2,
   array['roasted chickpea', 'brown rice', 'sweet potato', 'kale', 'harissa', 'tahini']::text[], array['sesame']::text[], 'buddha_bowl', array['chickpea', 'bowl', 'spicy']::text[]),
  ('salmon-poke-bowl', 'Salmon Poke Bowl', 'بوكي سلمون', 'Raw salmon, sushi rice, edamame, avocado and cucumber with tamari and sesame.', 'main', 52.00, false, false, 0,
   array['salmon', 'sushi rice', 'edamame', 'avocado', 'cucumber', 'sesame seeds', 'tamari']::text[], array['sesame', 'soy', 'fish']::text[], 'poke_bowl', array['salmon', 'fish', 'raw', 'bowl', 'fresh']::text[]),
  ('peanut-satay-bowl', 'Peanut Satay Bowl', 'بول ساتيه الفول السوداني', 'Crispy tofu, brown rice and greens in a peanut satay sauce.', 'main', 40.00, true, true, 1,
   array['tofu', 'brown rice', 'broccoli', 'red cabbage', 'peanut sauce', 'coconut milk', 'lime juice', 'tamari']::text[], array['peanut', 'soy']::text[], 'buddha_bowl', array['tofu', 'bowl', 'nutty']::text[]),
  ('chicken-quinoa-bowl', 'Grilled Chicken Quinoa Bowl', 'بول دجاج وكينوا', 'Grilled chicken, quinoa, roasted vegetables and feta with lemon herb dressing.', 'main', 44.00, false, false, 0,
   array['chicken', 'quinoa', 'roasted vegetables', 'feta', 'lemon herb dressing']::text[], array['dairy']::text[], 'grain_bowl', array['chicken', 'bowl', 'grilled', 'high_protein']::text[]),
  ('halloumi-farro-bowl', 'Halloumi Farro Bowl', 'بول حلومي وفارو', 'Grilled halloumi on farro with roasted pepper, rocket and pomegranate.', 'main', 42.00, true, false, 0,
   array['halloumi', 'farro', 'roasted red pepper', 'rocket', 'pomegranate', 'olive oil']::text[], array['gluten', 'dairy']::text[], 'grain_bowl', array['halloumi', 'bowl']::text[]),
  ('seared-tuna-salad', 'Seared Tuna Salad', 'سلطة التونة', 'Seared tuna, greens, boiled egg, green beans and potato with Dijon dressing.', 'main', 46.00, false, false, 0,
   array['tuna', 'mixed greens', 'boiled egg', 'green beans', 'potato', 'olive', 'dijon dressing']::text[], array['egg', 'fish', 'mustard']::text[], 'green_salad', array['tuna', 'salad', 'high_protein']::text[]),
  ('green-salad', 'Green Salad', 'سلطة خضراء', 'Mixed greens, cucumber, cherry tomato and avocado with lemon and olive oil.', 'side', 22.00, true, true, 0,
   array['mixed greens', 'cucumber', 'cherry tomato', 'avocado', 'lemon', 'olive oil']::text[], '{}'::text[], 'green_salad', array['salad', 'fresh', 'light', 'low_carb']::text[]),
  ('acai-bowl', 'Acai Bowl', 'بول أساي', 'Acai blended with banana, topped with granola, berries and coconut.', 'dessert', 32.00, true, true, 0,
   array['acai', 'banana', 'granola', 'berries', 'coconut flakes', 'agave']::text[], array['gluten']::text[], 'acai_bowl', array['sweet', 'fresh']::text[]),
  ('protein-brownie', 'Almond Protein Brownie', 'براوني اللوز بالبروتين', 'Gluten-free almond flour brownie sweetened with dates.', 'dessert', 16.00, true, false, 0,
   array['almond flour', 'cocoa powder', 'dates', 'egg']::text[], array['egg', 'tree_nut']::text[], 'brownie', array['chocolate', 'sweet', 'dates']::text[]),
  ('berry-smoothie', 'Berry Smoothie', 'سموذي التوت', 'Strawberry, blueberry and banana with Greek yogurt and honey.', 'drink', 22.00, true, false, 0,
   array['strawberry', 'blueberry', 'banana', 'greek yogurt', 'honey']::text[], array['dairy']::text[], 'smoothie', array['sweet', 'fresh']::text[]),
  ('green-detox-juice', 'Green Detox Juice', 'عصير ديتوكس أخضر', 'Cold-pressed spinach, cucumber, apple, celery, ginger and lemon.', 'drink', 18.00, true, true, 0,
   array['spinach', 'cucumber', 'apple', 'celery', 'ginger', 'lemon']::text[], '{}'::text[], 'fresh_juice', array['fresh', 'light']::text[]),
  ('still-water', 'Still Water', 'مياه معدنية', 'Bottled mineral water.', 'drink', 6.00, true, true, 0,
   array['water']::text[], '{}'::text[], 'water', '{}'::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'green-bowl';

-- qahwa-crumb
insert into public.menu_items (restaurant_id, slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
select r.id, v.* from public.restaurants r, (values
  ('iced-spanish-latte', 'Iced Spanish Latte', 'سبانش لاتيه مثلج', 'Double espresso over cold milk sweetened with condensed milk.', 'drink', 22.00, true, false, 0,
   array['espresso', 'milk', 'condensed milk', 'ice']::text[], array['dairy']::text[], 'iced_coffee', array['coffee', 'sweet']::text[]),
  ('iced-americano', 'Iced Americano', 'أمريكانو مثلج', 'Double espresso over ice and water.', 'drink', 14.00, true, true, 0,
   array['espresso', 'water', 'ice']::text[], '{}'::text[], 'iced_coffee', array['coffee']::text[]),
  ('flat-white', 'Flat White', 'فلات وايت', 'Ristretto with silky steamed milk.', 'drink', 16.00, true, false, 0,
   array['espresso', 'milk']::text[], array['dairy']::text[], 'flat_white', array['coffee']::text[]),
  ('caffe-latte', 'Caffè Latte', 'كافيه لاتيه', 'Espresso with plenty of steamed milk.', 'drink', 16.00, true, false, 0,
   array['espresso', 'milk']::text[], array['dairy']::text[], 'latte', array['coffee']::text[]),
  ('matcha-latte', 'Matcha Latte', 'ماتشا لاتيه', 'Whisked matcha with steamed milk.', 'drink', 20.00, true, false, 0,
   array['matcha', 'milk']::text[], array['dairy']::text[], 'matcha_latte', '{}'::text[]),
  ('butter-croissant', 'Butter Croissant', 'كرواسون بالزبدة', 'Flaky all-butter croissant baked every morning.', 'side', 12.00, true, false, 0,
   array['wheat flour', 'butter', 'sugar', 'yeast']::text[], array['gluten', 'dairy']::text[], 'croissant', array['bread', 'baked']::text[]),
  ('pistachio-croissant', 'Pistachio Croissant', 'كرواسون بالفستق', 'Croissant filled with pistachio cream and topped with crushed pistachio.', 'dessert', 19.00, true, false, 0,
   array['wheat flour', 'butter', 'pistachio cream', 'pistachio', 'sugar']::text[], array['gluten', 'dairy', 'tree_nut']::text[], 'croissant', array['pistachio', 'sweet', 'baked']::text[]),
  ('halloumi-sandwich', 'Halloumi Sourdough', 'ساندويتش حلومي', 'Grilled halloumi, tomato, rocket and zaatar on sourdough.', 'main', 32.00, true, false, 0,
   array['halloumi', 'sourdough bread', 'tomato', 'rocket', 'zaatar']::text[], array['gluten', 'dairy', 'sesame']::text[], 'sandwich', array['halloumi', 'sandwich', 'grilled']::text[]),
  ('smoked-turkey-sandwich', 'Smoked Turkey Sandwich', 'ساندويتش ديك رومي مدخن', 'Smoked turkey, cheddar, lettuce and honey mustard on ciabatta.', 'main', 34.00, false, false, 0,
   array['smoked turkey', 'ciabatta', 'cheddar', 'lettuce', 'honey mustard']::text[], array['gluten', 'dairy', 'mustard']::text[], 'sandwich', array['sandwich', 'smoky']::text[]),
  ('chicken-pesto-sandwich', 'Chicken Pesto Ciabatta', 'تشياباتا دجاج بالبيستو', 'Grilled chicken, basil-pine nut pesto, parmesan and tomato on ciabatta.', 'main', 34.00, false, false, 0,
   array['chicken', 'ciabatta', 'basil', 'pine nut', 'parmesan', 'tomato']::text[], array['gluten', 'dairy', 'tree_nut']::text[], 'sandwich', array['chicken', 'sandwich', 'herby']::text[]),
  ('spicy-chicken-wrap', 'Spicy Chicken Wrap', 'راب دجاج حار', 'Chicken, sriracha mayo, lettuce and cheddar in a flour tortilla.', 'main', 30.00, false, false, 2,
   array['chicken', 'flour tortilla', 'sriracha mayo', 'lettuce', 'cheddar']::text[], array['gluten', 'dairy', 'egg']::text[], 'sandwich', array['chicken', 'wrap', 'spicy']::text[]),
  ('tiramisu-cup', 'Tiramisu Cup', 'كوب تيراميسو', 'Individual tiramisu with espresso-soaked ladyfingers and mascarpone.', 'dessert', 22.00, true, false, 0,
   array['mascarpone', 'ladyfingers', 'espresso', 'egg', 'cocoa', 'sugar']::text[], array['gluten', 'dairy', 'egg']::text[], 'tiramisu', array['coffee', 'sweet']::text[]),
  ('san-sebastian-cheesecake', 'San Sebastián Cheesecake', 'تشيز كيك سان سيباستيان', 'Burnt Basque cheesecake with a creamy centre.', 'dessert', 26.00, true, false, 0,
   array['cream cheese', 'cream', 'egg', 'sugar', 'wheat flour']::text[], array['gluten', 'dairy', 'egg']::text[], 'cheesecake', array['cheese', 'sweet', 'rich']::text[]),
  ('chocolate-fudge-cake', 'Chocolate Fudge Cake', 'كيكة الشوكولاتة', 'Layered dark chocolate cake with fudge frosting.', 'dessert', 24.00, true, false, 0,
   array['dark chocolate', 'wheat flour', 'butter', 'egg', 'sugar', 'cocoa']::text[], array['gluten', 'dairy', 'egg']::text[], 'cake', array['chocolate', 'sweet', 'rich']::text[]),
  ('sticky-date-cake', 'Sticky Date Cake', 'كيكة التمر', 'Warm date cake with toffee sauce.', 'dessert', 22.00, true, false, 0,
   array['dates', 'wheat flour', 'butter', 'egg', 'brown sugar', 'cream']::text[], array['gluten', 'dairy', 'egg']::text[], 'cake', array['dates', 'sweet', 'comfort']::text[])
) as v (slug, name, name_ar, description, category, price, is_vegetarian, is_vegan, spice_level, ingredients, allergens, dish_family, tags)
where r.slug = 'qahwa-crumb';

-- Fixed ids (the same as the hosted project's), so supabase/demo-data.sql, the recorded demo history,
-- also loads into a local database (scripts/reset-demo.sql). Nothing references menu items yet.
update public.menu_items m set id = v.id
from public.restaurants r, (values
  ('bella-napoli', 'burrata-caprese', '3b5e0ff7-b931-4d69-aa55-22dc497034a4'::uuid),
  ('bella-napoli', 'chicken-caesar-salad', 'd9611890-17bb-49e6-b496-afe9402787f8'::uuid),
  ('bella-napoli', 'chicken-pesto-penne', 'a353c595-4deb-40fc-bdf2-884cd3b1afc1'::uuid),
  ('bella-napoli', 'diavola-pizza', '4bbdd785-a194-4972-9509-e3e48566a8d3'::uuid),
  ('bella-napoli', 'fettuccine-alfredo', '54790a81-a9da-4e9e-b67b-3c998c28e763'::uuid),
  ('bella-napoli', 'grilled-salmon', 'f055b8e2-dc45-4a11-b2e4-469ab9aedcdd'::uuid),
  ('bella-napoli', 'limonata', 'be7345d5-c110-469b-9eb7-6de409584e33'::uuid),
  ('bella-napoli', 'margherita-pizza', 'fbeaf41f-21f7-4c97-8f14-2f815105e52b'::uuid),
  ('bella-napoli', 'mushroom-risotto', '5481ffa2-3026-4025-a3ab-85ab65f413e2'::uuid),
  ('bella-napoli', 'panna-cotta', 'c312d771-b886-486d-9566-c07196b55fd7'::uuid),
  ('bella-napoli', 'penne-arrabbiata', '76757516-28d4-489a-bd21-6bd111a9712b'::uuid),
  ('bella-napoli', 'rocket-parmesan-salad', 'a3c22d13-981a-46ed-9ee6-afbb0a7220f8'::uuid),
  ('bella-napoli', 'shrimp-linguine', 'd0bacebe-6124-4f36-81b1-36710372763d'::uuid),
  ('bella-napoli', 'sparkling-water', '4f8cab6a-df8e-4b6b-baff-1cbdbc547af3'::uuid),
  ('bella-napoli', 'tiramisu', '2392988e-cc3f-4c81-8b49-dac47d5b353b'::uuid),
  ('cedar-olive', 'ayran', '425b2e89-2432-48ed-a1c3-11881040b000'::uuid),
  ('cedar-olive', 'beef-shawarma-wrap', 'e989f8ec-f13d-4dad-917c-711ed165d66d'::uuid),
  ('cedar-olive', 'chicken-shawarma-plate', '41bd8597-33e7-4fdb-9de3-cf7f22523913'::uuid),
  ('cedar-olive', 'falafel-wrap', '9f610e07-a45b-482f-9d51-a403c2cbd38e'::uuid),
  ('cedar-olive', 'fattoush', '746a1602-39f1-4693-9802-f0e080d47ad2'::uuid),
  ('cedar-olive', 'grilled-halloumi-plate', 'efd2a39a-7b13-4df9-925c-22d3a782d0f3'::uuid),
  ('cedar-olive', 'halloumi-wrap', 'e0dedd82-10cc-4f6e-bf95-947cf088bb1c'::uuid),
  ('cedar-olive', 'hummus', '482da8c9-4f6e-46c6-a170-ce877ab52e46'::uuid),
  ('cedar-olive', 'kunafa-nabulsieh', '840099d2-11d0-4670-ac62-21c6a1d78007'::uuid),
  ('cedar-olive', 'lemon-mint', '370b59ea-e535-4a1e-b179-a6fee1e08645'::uuid),
  ('cedar-olive', 'mixed-grill', 'b2fa73dc-2fa6-453f-85d3-a00df11b4bb8'::uuid),
  ('cedar-olive', 'mutabbal', '2c48fb76-15c0-4909-a71b-07ad808ce667'::uuid),
  ('cedar-olive', 'tabbouleh', '5bec1810-5b46-4c60-ab7d-e0173ba6f84d'::uuid),
  ('ember-burger', 'brownie-sundae', 'c4c2facb-54d5-46aa-a509-7d5eddc9c5b6'::uuid),
  ('ember-burger', 'chocolate-shake', '95f4308b-64b9-4c3d-9b41-0ed4f4176840'::uuid),
  ('ember-burger', 'classic-fries', '748803f2-bf47-4dab-aea4-28e3373322a4'::uuid),
  ('ember-burger', 'cola', 'eccf28d0-2d32-4e68-a2f3-33e8f0e79965'::uuid),
  ('ember-burger', 'crispy-chicken-burger', 'da651dfe-57c1-443e-b856-9948250ddeb4'::uuid),
  ('ember-burger', 'double-smash', '796897f7-a46d-44d5-840c-a579f78debee'::uuid),
  ('ember-burger', 'fresh-lemonade', 'ebd3906a-7d08-419c-936c-70a14194592b'::uuid),
  ('ember-burger', 'garden-veggie-burger', '9a648116-d47a-4c46-a498-db6f423ca01d'::uuid),
  ('ember-burger', 'loaded-cheese-fries', '91275bd4-50f9-4ca7-8f5e-1bcc58d44dcc'::uuid),
  ('ember-burger', 'onion-rings', 'b909ec17-e63c-4e1c-9333-4ed5e9e508f9'::uuid),
  ('ember-burger', 'smoky-bbq-smash', '9f649630-f1a9-43d0-b619-254000799e06'::uuid),
  ('ember-burger', 'spicy-jalapeno-smash', 'f7656666-1b52-4350-b7fa-1cd02d2155e5'::uuid),
  ('ember-burger', 'truffle-fries', '17c6f65f-d484-4c9b-bebd-9db26935dc18'::uuid),
  ('ember-burger', 'vanilla-shake', '4f7f5e37-511e-4f0c-8027-4ee42a090b25'::uuid),
  ('green-bowl', 'acai-bowl', '53d03bd4-ee55-47b2-8c41-21a4e7735bb5'::uuid),
  ('green-bowl', 'berry-smoothie', '06794b1c-3d4c-4940-aaed-c10789156fab'::uuid),
  ('green-bowl', 'chicken-quinoa-bowl', '604f12d2-1ccc-484f-993b-1db50523c84c'::uuid),
  ('green-bowl', 'falafel-bowl', '3a794b55-f4a3-453e-a3c2-aeaa67997816'::uuid),
  ('green-bowl', 'green-detox-juice', 'de383396-1f33-42ad-8177-39ac4783af91'::uuid),
  ('green-bowl', 'green-salad', '6d1c2117-a4b5-4de1-bc8d-db7b6cb53fad'::uuid),
  ('green-bowl', 'halloumi-farro-bowl', 'ccff91cd-5e99-4e4e-be96-4447ab73fa59'::uuid),
  ('green-bowl', 'peanut-satay-bowl', '83333019-11f3-45e8-a7e9-8c381300bcb6'::uuid),
  ('green-bowl', 'protein-brownie', '9dc26c96-4846-4490-887c-e27c5476bf87'::uuid),
  ('green-bowl', 'salmon-poke-bowl', 'cc0748f4-e12f-4ec1-ab00-ef6004299abe'::uuid),
  ('green-bowl', 'seared-tuna-salad', '363f316e-d0bb-49ac-83b9-9ceeb7b8a297'::uuid),
  ('green-bowl', 'spicy-chickpea-bowl', '2849c532-56da-4678-bd77-af021d6e3c75'::uuid),
  ('green-bowl', 'still-water', 'bfd859d9-732c-410a-806b-e5e92104e0a6'::uuid),
  ('najd-kitchen', 'cheese-sambousek', '125eb123-9ff1-49d2-945f-8f2f496d65a3'::uuid),
  ('najd-kitchen', 'chicken-mandi', '434bc026-e84d-4675-94c9-85ceefc907c5'::uuid),
  ('najd-kitchen', 'chicken-saleeg', '6332856d-bcf0-4973-ae3c-e09abe8eeb30'::uuid),
  ('najd-kitchen', 'dates-platter', 'a424225f-881b-457e-b00f-99ea47628858'::uuid),
  ('najd-kitchen', 'fresh-orange-juice', '5ea26036-dc82-4a70-b538-282d7413e873'::uuid),
  ('najd-kitchen', 'jareesh', 'd628b167-a864-4328-8ed8-bafd581acea6'::uuid),
  ('najd-kitchen', 'laban', '324df49f-7693-43df-8682-c20caf74dd21'::uuid),
  ('najd-kitchen', 'lamb-kabsa', '32189c45-bd0a-4f18-98ea-8b09905e1c5f'::uuid),
  ('najd-kitchen', 'lamb-mandi', '141ee3cd-7e0e-4801-9b8e-f28c7fddc744'::uuid),
  ('najd-kitchen', 'luqaimat', '21efa453-7b8c-4f8c-9fbd-5341a82e418f'::uuid),
  ('najd-kitchen', 'meat-mutabbaq', '5a7b668d-f1c4-4f98-a0cc-8b44dd7857ca'::uuid),
  ('najd-kitchen', 'pistachio-kunafa', '8003c8ea-2081-4633-bda9-3bed6257e0f5'::uuid),
  ('najd-kitchen', 'saudi-coffee', 'f77d19e8-7af0-45e0-b9eb-e9247c067157'::uuid),
  ('najd-kitchen', 'vegetable-kabsa', 'dfb4e346-862a-4463-8944-eb5325aa16c8'::uuid),
  ('qahwa-crumb', 'butter-croissant', 'd257e22a-b054-44b6-88a8-4fe4417df90e'::uuid),
  ('qahwa-crumb', 'caffe-latte', '5ff7dfd7-c162-459f-a6dc-c2c4fa264b4c'::uuid),
  ('qahwa-crumb', 'chicken-pesto-sandwich', 'b006be14-89de-4400-86c5-c2b87faf5853'::uuid),
  ('qahwa-crumb', 'chocolate-fudge-cake', 'f6c0d9d7-0439-4b40-a0d0-3305e8a7bb6e'::uuid),
  ('qahwa-crumb', 'flat-white', 'a6411938-9cfb-45cc-8fea-322a95805612'::uuid),
  ('qahwa-crumb', 'halloumi-sandwich', 'f11b722c-f5d5-404f-a5ab-3511874a10bd'::uuid),
  ('qahwa-crumb', 'iced-americano', '1e101a2b-2078-42e0-bb67-485b931506c4'::uuid),
  ('qahwa-crumb', 'iced-spanish-latte', 'a72a80f5-f339-44b2-85c5-ff7fbab16f13'::uuid),
  ('qahwa-crumb', 'matcha-latte', '6add9a74-d0a5-4e05-bfcd-ee38a1fdc4b1'::uuid),
  ('qahwa-crumb', 'pistachio-croissant', '3986edb9-e863-4d07-b249-5c77a4866a9b'::uuid),
  ('qahwa-crumb', 'san-sebastian-cheesecake', '6a621891-8897-46ea-bb9b-51890a35ef0e'::uuid),
  ('qahwa-crumb', 'smoked-turkey-sandwich', 'dce75c2b-afdb-49e3-abe7-c9e38c629791'::uuid),
  ('qahwa-crumb', 'spicy-chicken-wrap', 'b0069bbc-cc95-44e0-a68c-530b8412f39b'::uuid),
  ('qahwa-crumb', 'sticky-date-cake', 'e14049c6-5ee7-4948-b140-f3e1619a8707'::uuid),
  ('qahwa-crumb', 'tiramisu-cup', '3b1a77d8-6153-41b8-a1bb-c171d03b3429'::uuid),
  ('sakura-sushi', 'chicken-gyoza', 'a1d2abc1-445e-4c76-be14-f5b014bbef9f'::uuid),
  ('sakura-sushi', 'chicken-katsu-curry', '94b91da0-798f-41d3-97be-41eee8f647fd'::uuid),
  ('sakura-sushi', 'chicken-ramen', '54030a8c-8eac-4a1f-83d2-f236ea23b917'::uuid),
  ('sakura-sushi', 'edamame', '02bb872d-e657-408c-a925-b898188864b4'::uuid),
  ('sakura-sushi', 'green-tea', '1a4dc6ab-8817-443e-abe0-1e8f4e080a4e'::uuid),
  ('sakura-sushi', 'iced-matcha-latte', '2b3dea74-a1da-432d-802c-180d42afe8e1'::uuid),
  ('sakura-sushi', 'miso-soup', '6777e166-e7ca-414e-8317-3c31d90b0884'::uuid),
  ('sakura-sushi', 'mochi', 'e63e11e9-b26b-4f6d-87b2-dcfbbe16bcd1'::uuid),
  ('sakura-sushi', 'salmon-avocado-roll', '297c819a-6762-4aa0-bb19-79ae3d115570'::uuid),
  ('sakura-sushi', 'salmon-sashimi', '17230abe-b52f-4768-ad87-ada0f2143cf5'::uuid),
  ('sakura-sushi', 'shrimp-tempura-roll', '78e34892-22c0-43b5-98f4-dbe5f971cbc6'::uuid),
  ('sakura-sushi', 'spicy-miso-ramen', '9ee0a261-aca2-456b-977f-5a916ade030a'::uuid),
  ('sakura-sushi', 'spicy-tuna-roll', '75db032b-1732-4007-8d54-a579d52875c6'::uuid),
  ('smash-lab', 'cheesy-loaded-fries', '6e66fceb-7dad-4c30-9670-429a93daba21'::uuid),
  ('smash-lab', 'classic-smash', '6270d231-53c3-4cf1-b5c3-2682e4de2136'::uuid),
  ('smash-lab', 'crispy-onion-rings', '0e2625d9-842a-45ea-85e3-8f7e61d861f7'::uuid),
  ('smash-lab', 'fudge-brownie', 'dbd4d0ce-5d73-45e0-b1da-19ca174fd32e'::uuid),
  ('smash-lab', 'grilled-chicken-lettuce-wrap', '72fda41e-fdd7-4a2a-8906-bcb3d0cef2d5'::uuid),
  ('smash-lab', 'halloumi-burger', '99d597f9-e220-460f-87c3-bdeb045aeab8'::uuid),
  ('smash-lab', 'lab-fries', '87c5e2c4-138b-4b79-b668-9bdbe3185b21'::uuid),
  ('smash-lab', 'mushroom-swiss-smash', '1e3f743d-ac63-4fe4-a4b9-bb45df99fff4'::uuid),
  ('smash-lab', 'nashville-hot-chicken', 'd2d4f324-8634-4bc8-80e9-8620f7e27f71'::uuid),
  ('smash-lab', 'peach-iced-tea', 'bd312bc3-15ea-4b06-bf76-4488d0853c2a'::uuid),
  ('smash-lab', 'protein-style-smash', '194be2be-399b-4e6c-a31d-899227324b79'::uuid),
  ('smash-lab', 'salted-caramel-shake', '1340bf78-7549-4689-a083-97f77db207c8'::uuid),
  ('smash-lab', 'sweet-potato-fries', '2d33540b-5cf2-4525-a68d-703f715aecd4'::uuid),
  ('smash-lab', 'triple-smash', 'abdf99fe-443e-41bd-bd57-5724f8d8c1ae'::uuid),
  ('spice-route', 'butter-chicken', 'e1455cdc-ccd6-4547-96a4-9c76bb09add2'::uuid),
  ('spice-route', 'chana-masala', '95438c3b-d797-4f72-91e6-b4704d7e090b'::uuid),
  ('spice-route', 'chicken-tikka-masala', 'e92e62b6-1820-49bf-b1a8-d6e3b8aac43c'::uuid),
  ('spice-route', 'dal-tadka', 'e1e5ab1b-7913-42eb-bb9c-fec37d8ad465'::uuid),
  ('spice-route', 'garlic-naan', '3aefda83-812f-40b0-808c-540e330d1180'::uuid),
  ('spice-route', 'gulab-jamun', 'f2300acb-37bc-49d8-a362-8997ada3ac8a'::uuid),
  ('spice-route', 'lamb-biryani', '9e002d4d-b360-4d11-8eb3-46a29068231e'::uuid),
  ('spice-route', 'lamb-vindaloo', 'acb28efd-0363-4024-ab47-42172e2e957b'::uuid),
  ('spice-route', 'mango-lassi', '7a92a98d-5d9a-4f68-afc8-d5f02e7cada8'::uuid),
  ('spice-route', 'masala-chai', '91f404fe-de7f-4feb-b64f-6ac51fc99f5b'::uuid),
  ('spice-route', 'paneer-butter-masala', 'a60ce77d-7770-482d-a537-bec927ade783'::uuid),
  ('spice-route', 'peanut-chaat', '2f02f158-091e-47ca-9fe3-8854395a9cc3'::uuid),
  ('spice-route', 'sweet-lime-soda', '84b64b96-b8f7-47f6-895c-fb1821f3bddb'::uuid),
  ('spice-route', 'tandoori-chicken', '33953fd1-b5ba-4920-8180-f7066142bbb8'::uuid),
  ('spice-route', 'vegetable-samosa', '6fcf89c1-d1f2-43a1-8185-7d44f13d0bb9'::uuid),
  ('tandoor-house', 'aloo-samosa', 'f8b83565-db95-43bc-8377-4ad4d994d2d0'::uuid),
  ('tandoor-house', 'butter-naan', '87e0c1ea-855d-4a92-86a5-4f0ce03c49dc'::uuid),
  ('tandoor-house', 'chicken-65', 'c7b58df0-295f-44ce-b0ff-237c372f9f47'::uuid),
  ('tandoor-house', 'chicken-tikka', '836fdcc9-ec53-44ea-8c26-d5daf4247a7c'::uuid),
  ('tandoor-house', 'dal-makhani', '3d247319-000e-493e-a379-444f811fa139'::uuid),
  ('tandoor-house', 'gulab-jamun', '8c9fc58e-9e5a-45ce-8fe3-41c52dabc8e0'::uuid),
  ('tandoor-house', 'hyderabadi-chicken-biryani', 'e5744e3f-223e-4bff-a444-21b790f453ff'::uuid),
  ('tandoor-house', 'kulfi', '0e412776-b1ab-442e-a26c-8ddc18e4c9cb'::uuid),
  ('tandoor-house', 'lamb-korma', '827f3140-e603-489e-ab09-4ac5cf2f12bd'::uuid),
  ('tandoor-house', 'lemon-mint-cooler', '1f613c9e-e141-4221-91e6-fbf168784542'::uuid),
  ('tandoor-house', 'masala-chai', 'af490224-3945-41a3-b454-3ace8b0877cc'::uuid),
  ('tandoor-house', 'murgh-makhani', '3782d53f-db59-4875-a806-120bfdd01774'::uuid),
  ('tandoor-house', 'palak-paneer', 'd4213108-1f6e-463d-8140-a0700df5aa15'::uuid),
  ('tandoor-house', 'peanut-masala-salad', 'efe47d35-3626-4ffa-a2a1-1f498a24cd5f'::uuid),
  ('tandoor-house', 'vegetable-korma', '4ac4c105-0731-4767-b56f-c3d5973032a5'::uuid)
) as v(restaurant, slug, id)
where r.slug = v.restaurant and m.restaurant_id = r.id and m.slug = v.slug;

-- 4. Persona history -----------------------------------------------------------------------------
-- Inserted directly as postgres (bypassing the RPCs) so timestamps can be in the past.
-- Seeded conversations keep their historical updated_at, so the message trigger is paused here.

alter table public.messages disable trigger messages_bump_conversation;

-- One preference row. Returns its id so a superseded row can point at its replacement.
create function pg_temp.seed_pref(
  p_user uuid, p_kind text, p_subject text, p_strength int, p_value text, p_days int,
  p_conversation uuid, p_evidence text,
  p_source text default 'stated', p_status text default 'active', p_superseded_by uuid default null
) returns uuid language plpgsql as $$
declare
  v_id uuid;
  v_at timestamptz := now() - make_interval(days => p_days);
begin
  insert into public.user_preferences
    (user_id, kind, subject, value, strength, status, superseded_by, source, evidence, conversation_id, created_at, updated_at)
  values
    (p_user, p_kind, p_subject, p_value, p_strength, p_status, p_superseded_by, p_source, p_evidence, p_conversation, v_at, v_at)
  returning id into v_id;
  return v_id;
end;
$$;

-- A served past order with every line rated. p_lines = [{"item": slug, "stars": n, "comment": text?}]
create function pg_temp.seed_order(p_user uuid, p_restaurant text, p_days int, p_lines jsonb)
returns void language plpgsql as $$
declare
  v_at timestamptz := now() - make_interval(days => p_days);
  v_restaurant uuid;
  v_order uuid;
  v_line jsonb;
  v_item public.menu_items;
  v_order_item uuid;
begin
  select id into strict v_restaurant from public.restaurants where slug = p_restaurant;
  insert into public.orders (user_id, restaurant_id, status, total, created_at, confirmed_at)
  values (p_user, v_restaurant, 'confirmed', 0, v_at, v_at)
  returning id into v_order;
  for v_line in select * from jsonb_array_elements(p_lines) loop
    select * into strict v_item from public.menu_items
    where restaurant_id = v_restaurant and slug = v_line ->> 'item';
    insert into public.order_items (order_id, menu_item_id, name, unit_price, quantity)
    values (v_order, v_item.id, v_item.name, v_item.price, 1)
    returning id into v_order_item;
    insert into public.ratings (user_id, order_item_id, menu_item_id, stars, comment, created_at, updated_at)
    values (p_user, v_order_item, v_item.id, (v_line ->> 'stars')::smallint, v_line ->> 'comment',
            v_at + interval '2 hours', v_at + interval '2 hours');
  end loop;
  update public.orders
  set total = (select sum(line_total) from public.order_items where order_id = v_order)
  where id = v_order;
end;
$$;

-- A short past conversation: one user message, one assistant reply with feedback.
create function pg_temp.seed_conversation(
  p_id uuid, p_user uuid, p_title text, p_restaurant text, p_days int,
  p_user_text text, p_assistant_text text, p_helpful boolean, p_feedback_comment text default null
) returns void language plpgsql as $$
declare
  v_at timestamptz := now() - make_interval(days => p_days);
  v_reply uuid;
begin
  insert into public.conversations (id, user_id, title, current_restaurant_id, created_at, updated_at)
  values (p_id, p_user, p_title, (select id from public.restaurants where slug = p_restaurant),
          v_at, v_at + interval '1 minute');
  insert into public.messages (conversation_id, user_id, role, content, created_at)
  values (p_id, p_user, 'user', p_user_text, v_at);
  insert into public.messages (conversation_id, user_id, role, content, created_at)
  values (p_id, p_user, 'assistant', p_assistant_text, v_at + interval '1 minute')
  returning id into v_reply;
  insert into public.message_feedback (message_id, user_id, helpful, comment, created_at, updated_at)
  values (v_reply, p_user, p_helpful, p_feedback_comment, v_at + interval '2 minutes', v_at + interval '2 minutes');
end;
$$;

-- Layla Haddad: the spice lover --------------------------------------------------------------------
select pg_temp.seed_conversation(
  '00000000-0000-4000-c000-000000000011', '00000000-0000-4000-a000-000000000011',
  'Something properly spicy', 'spice-route', 25,
  'I want it properly hot now, level 3 please. Butter chicken is my all-time favourite, and no mushrooms for me.',
  'Got it: I''ll aim for the hottest dishes (spice 3), keep butter chicken in mind and skip anything with mushrooms. '
  || 'Here at Spice Route the **Lamb Vindaloo** is the hottest thing on the menu.',
  true);
do $$
declare
  u uuid := '00000000-0000-4000-a000-000000000011';
  c uuid := '00000000-0000-4000-c000-000000000011';
  v_new uuid;
begin
  v_new := pg_temp.seed_pref(u, 'spice', 'spice', 1, '3', 25, c, 'I want it properly hot now, level 3 please.');
  perform pg_temp.seed_pref(u, 'spice', 'spice', 1, '2', 40, null, 'Medium heat is perfect for me.',
                            'stated', 'superseded', v_new);
  perform pg_temp.seed_pref(u, 'like', 'butter_chicken', 2, null, 25, c, 'Butter chicken is my all-time favourite.');
  perform pg_temp.seed_pref(u, 'dislike', 'mushroom', -1, null, 25, c, 'No mushrooms for me.');
end $$;
select pg_temp.seed_order('00000000-0000-4000-a000-000000000011', 'spice-route', 30,
  '[{"item": "butter-chicken", "stars": 5, "comment": "Perfect — creamy and rich"},
    {"item": "garlic-naan", "stars": 4}, {"item": "mango-lassi", "stars": 5}]');
select pg_temp.seed_order('00000000-0000-4000-a000-000000000011', 'ember-burger', 14,
  '[{"item": "spicy-jalapeno-smash", "stars": 4}, {"item": "truffle-fries", "stars": 3}]');

-- Omar Al-Qahtani: the careful vegetarian ----------------------------------------------------------
select pg_temp.seed_conversation(
  '00000000-0000-4000-c000-000000000012', '00000000-0000-4000-a000-000000000012',
  'Vegetarian lunch on a budget', 'cedar-olive', 12,
  'I''m vegetarian and allergic to peanuts. I can go up to 45 riyals for a main now, and I love anything with chickpeas.',
  'Noted: vegetarian, no peanuts, mains up to 45 SAR, and chickpeas are a favourite. '
  || 'I''ll always hide dishes with meat or peanuts. The **Falafel Wrap** (26 SAR) is a great fit here.',
  true);
do $$
declare
  u uuid := '00000000-0000-4000-a000-000000000012';
  c uuid := '00000000-0000-4000-c000-000000000012';
  v_new uuid;
begin
  perform pg_temp.seed_pref(u, 'diet', 'vegetarian', 2, null, 12, c, 'I''m vegetarian.');
  perform pg_temp.seed_pref(u, 'allergy', 'peanut', -2, null, 12, c, 'I''m allergic to peanuts.');
  v_new := pg_temp.seed_pref(u, 'budget', 'budget', 1, '45', 12, c, 'I can go up to 45 riyals for a main now.');
  perform pg_temp.seed_pref(u, 'budget', 'budget', 1, '35', 30, null, 'I try to keep a main under 35 riyals.',
                            'stated', 'superseded', v_new);
  perform pg_temp.seed_pref(u, 'like', 'chickpea', 1, null, 12, c, 'I love anything with chickpeas.');
end $$;
select pg_temp.seed_order('00000000-0000-4000-a000-000000000012', 'cedar-olive', 20,
  '[{"item": "falafel-wrap", "stars": 5}, {"item": "fattoush", "stars": 5}, {"item": "ayran", "stars": 3}]');
select pg_temp.seed_order('00000000-0000-4000-a000-000000000012', 'green-bowl', 9,
  '[{"item": "falafel-bowl", "stars": 4}, {"item": "spicy-chickpea-bowl", "stars": 4}]');

-- Noura Al-Otaibi: gluten-free, loves salmon -------------------------------------------------------
select pg_temp.seed_conversation(
  '00000000-0000-4000-c000-000000000013', '00000000-0000-4000-a000-000000000013',
  'Gluten-free and light', 'sakura-sushi', 25,
  'I''m coeliac, so everything has to be gluten-free. I love salmon and Japanese food, mild spice only, and please no coriander.',
  'Understood: strictly gluten-free, mild spice (level 1 at most), no coriander, and salmon is a favourite. '
  || 'The **Salmon Sashimi** here is naturally gluten-free.',
  true);
do $$
declare
  u uuid := '00000000-0000-4000-a000-000000000013';
  c uuid := '00000000-0000-4000-c000-000000000013';
begin
  perform pg_temp.seed_pref(u, 'allergy', 'gluten', -2, null, 25, c, 'I''m coeliac, so everything has to be gluten-free.');
  perform pg_temp.seed_pref(u, 'spice', 'spice', 1, '1', 25, c, 'Mild spice only.');
  perform pg_temp.seed_pref(u, 'like', 'salmon', 2, null, 25, c, 'I love salmon.');
  perform pg_temp.seed_pref(u, 'dislike', 'coriander', -2, null, 25, c, 'Please no coriander.');
  perform pg_temp.seed_pref(u, 'cuisine', 'japanese', 1, null, 25, c, 'I love Japanese food.');
end $$;
select pg_temp.seed_order('00000000-0000-4000-a000-000000000013', 'sakura-sushi', 25,
  '[{"item": "salmon-sashimi", "stars": 5}, {"item": "edamame", "stars": 4}, {"item": "miso-soup", "stars": 3}]');
select pg_temp.seed_order('00000000-0000-4000-a000-000000000013', 'green-bowl', 7,
  '[{"item": "salmon-poke-bowl", "stars": 5}, {"item": "green-salad", "stars": 3}]');

-- Faisal Al-Harbi: the burger and grill guy --------------------------------------------------------
select pg_temp.seed_conversation(
  '00000000-0000-4000-c000-000000000014', '00000000-0000-4000-a000-000000000014',
  'Big burger night', 'ember-burger', 10,
  'I can handle a little spice now, level 1. Beef is king, lamb is good too, and I like a proper portion.',
  'Noted: up to level-1 spice, beef first and lamb second. The **Crispy Chicken Burger** is a solid pick here.',
  false, 'I said beef, it suggested chicken.');
do $$
declare
  u uuid := '00000000-0000-4000-a000-000000000014';
  c uuid := '00000000-0000-4000-c000-000000000014';
  v_new uuid;
begin
  perform pg_temp.seed_pref(u, 'like', 'beef', 2, null, 10, c, 'Beef is king.');
  perform pg_temp.seed_pref(u, 'like', 'lamb', 1, null, 10, c, 'Lamb is good too.');
  perform pg_temp.seed_pref(u, 'dislike', 'truffle', -1, null, 18, null, 'Rated Truffle Fries 2★: too oily', 'inferred');
  v_new := pg_temp.seed_pref(u, 'spice', 'spice', 1, '1', 10, c, 'I can handle a little spice now, level 1.');
  perform pg_temp.seed_pref(u, 'spice', 'spice', 1, '0', 40, null, 'No spice at all for me.',
                            'stated', 'superseded', v_new);
end $$;
select pg_temp.seed_order('00000000-0000-4000-a000-000000000014', 'najd-kitchen', 35,
  '[{"item": "lamb-kabsa", "stars": 5}, {"item": "luqaimat", "stars": 4}, {"item": "saudi-coffee", "stars": 4}]');
select pg_temp.seed_order('00000000-0000-4000-a000-000000000014', 'ember-burger', 18,
  '[{"item": "double-smash", "stars": 5}, {"item": "truffle-fries", "stars": 2, "comment": "Too oily"},
    {"item": "vanilla-shake", "stars": 4}]');

-- Reem Al-Shehri: the sweet tooth ------------------------------------------------------------------
select pg_temp.seed_conversation(
  '00000000-0000-4000-c000-000000000015', '00000000-0000-4000-a000-000000000015',
  'Dessert and coffee', 'qahwa-crumb', 5,
  'Nothing spicy for me at all. I''m all about desserts, especially anything with pistachio!',
  'Sweet! No heat, desserts first, pistachio whenever possible. Try the **Pistachio Croissant** with an Iced Spanish Latte.',
  true);
do $$
declare
  u uuid := '00000000-0000-4000-a000-000000000015';
  c uuid := '00000000-0000-4000-c000-000000000015';
begin
  perform pg_temp.seed_pref(u, 'like', 'pistachio', 2, null, 5, c, 'Anything with pistachio!');
  perform pg_temp.seed_pref(u, 'spice', 'spice', 1, '0', 5, c, 'Nothing spicy for me at all.');
  perform pg_temp.seed_pref(u, 'like', 'dessert', 1, null, 5, c, 'I''m all about desserts.');
end $$;
select pg_temp.seed_order('00000000-0000-4000-a000-000000000015', 'najd-kitchen', 28,
  '[{"item": "pistachio-kunafa", "stars": 5}, {"item": "saudi-coffee", "stars": 5}]');
select pg_temp.seed_order('00000000-0000-4000-a000-000000000015', 'bella-napoli', 12,
  '[{"item": "tiramisu", "stars": 5}, {"item": "margherita-pizza", "stars": 4}]');
select pg_temp.seed_order('00000000-0000-4000-a000-000000000015', 'qahwa-crumb', 5,
  '[{"item": "iced-spanish-latte", "stars": 4}, {"item": "pistachio-croissant", "stars": 5}]');

alter table public.messages enable trigger messages_bump_conversation;

-- 5. Agent settings --------------------------------------------------------------------------------
-- Defaults (model, persona) come from the column defaults in schemas/50_settings.sql.
insert into public.agent_settings (id) values (1);
