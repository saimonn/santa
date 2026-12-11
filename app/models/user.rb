class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :registerable, :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :recoverable,
         :rememberable, :trackable, :validatable

  has_many :assignments
  has_many :assignment_bans
  has_many :ideas
  accepts_nested_attributes_for :ideas, allow_destroy: true

  after_create :create_self_assignment_ban
  after_save :sync_assignment_bans, :if => :banned_user_ids_assigned?

  has_attached_file :avatar,
    styles: { large: "500x500>", medium: "300x300>", thumb: "100x100>" },
    default_url: "/images/:style/missing.png"
  validates_attachment_content_type :avatar, content_type: /\Aimage\/.*\z/

  def banned_user_ids
    ids = @banned_user_ids || (new_record? ? [] : assignment_bans.pluck(:assigned_to_id))
    id ? (ids | [id]) : ids
  end

  def banned_user_ids=(user_ids)
    @banned_user_ids = Array(user_ids).reject(&:blank?).map(&:to_i).uniq
  end

  private
    def banned_user_ids_assigned?
      !@banned_user_ids.nil?
    end

    def create_self_assignment_ban
      assignment_bans.where(:assigned_to => self).first_or_create
    end

    def sync_assignment_bans
      ids = (@banned_user_ids | [id]).uniq

      assignment_bans.where.not(:assigned_to_id => ids).find_each do |ban|
        ban.destroy unless ban.assigned_to_id == id
      end

      (ids - assignment_bans.pluck(:assigned_to_id)).each do |assigned_to_id|
        assignment_bans.create!(:assigned_to_id => assigned_to_id)
      end

      @banned_user_ids = nil
    end
end
