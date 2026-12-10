class Scans::PhotosController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_scan
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @scan, to: :read?, with: ScanPolicy
    @pagy, @photos = pagy(:offset, authorized_scope(@scan.photos, type: :active_record_relation, as: :read, with: ScanPhotoPolicy).order(:id).preload({image_attachment: :blob}), limit: PAGE_LIMIT)
    new_scan_photo = @scan.photos.build
    @can_create_photos = allowed_to?(:record?, new_scan_photo, with: ScanPhotoPolicy)
  end

  def new
    authorize! @scan, to: :read?, with: ScanPolicy
    @scan_photo = @scan.photos.build
    authorize! @scan_photo, to: :record?, with: ScanPhotoPolicy
  end

  def create
    authorize! @scan, to: :read?, with: ScanPolicy
    @scan_photo = @scan.photos.build(scan_photo_params)
    authorize! @scan_photo, to: :record?, with: ScanPhotoPolicy
    if @scan_photo.save
      redirect_to scan_path(@scan), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_scan
    @scan = authorized_scope(Scan.all, type: :active_record_relation, as: :read, with: ScanPolicy).preload({crop: {bed: {greenhouse: {farm: {grower: :memberships}}}}}).find(params.expect(:scan_id))
  end

  def scan_photo_params
    params.expect(scan_photo: [:image, :caption])
  end
end
