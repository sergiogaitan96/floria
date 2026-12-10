# An owner adds a field-staff member to their grower's team. A new person gets an account with the temporary
# password the owner shares with them; they change it from their Account page. Someone who already has an
# account and no team simply joins.
class StaffInvitation
  include ActiveModel::Model
  include ActiveModel::Attributes

  MINIMUM_PASSWORD_LENGTH = 8

  attribute :name, :string
  attribute :email, :string
  attribute :temporary_password, :string
  attribute :language, :string, default: "es"

  attr_reader :grower, :member

  validates :email, presence: true, format: {with: URI::MailTo::EMAIL_REGEXP, allow_blank: true}
  validates :language, inclusion: {in: User.languages.keys}
  validates :name, presence: true, if: :new_person?
  validates :temporary_password, length: {minimum: MINIMUM_PASSWORD_LENGTH}, if: :new_person?
  validate :not_already_on_a_team

  def initialize(grower:, **attributes)
    @grower = grower
    super(**attributes)
  end

  def email = super.to_s.strip.downcase.presence

  def save
    return false unless valid?

    User.transaction do
      @member = existing_person || User.new(name:, email:, language:, account_status: 2)
      @member.password = temporary_password if @member.new_record?
      @member.save!
      grower.memberships.create!(user: @member, role: "staff")
    end
    true
  rescue ActiveRecord::RecordInvalid => error
    error.record.errors.each { |problem| errors.add(:base, problem.full_message) }
    false
  end

  def new_person? = existing_person.nil?

  private

  def existing_person
    return @existing_person if defined?(@existing_person)

    @existing_person = email && User.find_by(email:)
  end

  def not_already_on_a_team
    errors.add(:email, :already_on_a_team) if existing_person&.membership
  end
end
