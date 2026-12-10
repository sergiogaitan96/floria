class ScansController < ApplicationController
  before_action :authenticate
  before_action :set_scan, only: %i[edit update destroy]
  verify_authorized
  verify_authorized_scoped only: %i[show]

  def show
    @scan = authorized_scope(Scan.all, type: :active_record_relation, as: :read, with: ScanPolicy).preload(:captured_by, {crop: [{bed: {greenhouse: {farm: {grower: :memberships}}}}, :variety]}).find(params.expect(:id))
    authorize! @scan, to: :read?, with: ScanPolicy
    @photos_pagy, @photos = pagy(:countless, authorized_scope(@scan.photos, type: :active_record_relation, as: :read, with: ScanPhotoPolicy).order(:id).preload({image_attachment: :blob}), page: 1, limit: 5)
    new_scan_photo = @scan.photos.build
    @can_create_photos = allowed_to?(:record?, new_scan_photo, with: ScanPhotoPolicy)
  end

  def edit
    authorize! @scan, to: :manage?, with: ScanPolicy
  end

  def update
    authorize! @scan, to: :manage?, with: ScanPolicy
    if @scan.update(scan_params)
      redirect_to scan_path(@scan), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @scan, to: :destroy?, with: ScanPolicy
    destination = crop_path(@scan.crop_id)
    @scan.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success")
  end

  private

  def set_scan
    @scan = authorized_scope(Scan.all, type: :active_record_relation, as: :manage, with: ScanPolicy).preload({crop: {bed: {greenhouse: {farm: {grower: :memberships}}}}}).find(params.expect(:id))
  end

  def scan_params
    params.expect(scan: [:captured_at, :source, :notes])
  end
end
