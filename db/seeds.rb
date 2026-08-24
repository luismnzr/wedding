# Creates the couple's admin account and fills in the invitation defaults so a
# fresh instance renders something sensible before anything is configured.
#
# Override the admin credentials with ADMIN_EMAIL / ADMIN_PASSWORD when seeding
# a real deployment.

admin_email = ENV.fetch("ADMIN_EMAIL", "novios@boda.test")
admin_password = ENV.fetch("ADMIN_PASSWORD", "password")

admin = User.find_or_initialize_by(email: admin_email)
admin.assign_attributes(
  first_name: "Ana",
  last_name: "y Luis",
  role: :admin,
  password: admin_password,
  password_confirmation: admin_password
)
admin.save!
puts "Admin: #{admin.email}"

{
  "partner_one" => "Ana",
  "partner_two" => "Luis",
  "wedding_date" => 6.months.from_now.to_date.to_s,
  "ceremony_time" => "17:00",
  "ceremony_venue" => "Parroquia de San Miguel",
  "ceremony_address" => "Plaza Principal 1, Centro",
  "reception_time" => "19:00",
  "reception_venue" => "Hacienda Los Encinos",
  "reception_address" => "Camino a Los Encinos km 4",
  "dress_code" => "Formal",
  "rsvp_deadline" => 5.months.from_now.to_date.to_s,
  "contact_email" => admin_email,
  "invitation_message" => "Nos casamos y queremos celebrarlo contigo."
}.each { |key, value| WeddingSetting.set(key, value) }

puts "Invitación configurada para #{WeddingSetting.couple_names}"
