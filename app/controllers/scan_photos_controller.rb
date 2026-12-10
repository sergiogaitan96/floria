class ScanPhotosController < ApplicationController
  before_action :authenticate
  verify_authorized

  def show
    @scan_photo = authorized_scope(ScanPhoto.all, type: :active_record_relation, as: :read, with: ScanPhotoPolicy).preload({image_attachment: :blob}, {scan: {crop: {bed: {greenhouse: {farm: {grower: :memberships}}}}}}).find(params.expect(:id))
    authorize! @scan_photo, to: :read?, with: ScanPhotoPolicy
  end

  def destroy
    @scan_photo = authorized_scope(ScanPhoto.all, type: :active_record_relation, as: :manage, with: ScanPhotoPolicy).preload({scan: {crop: {bed: {greenhouse: {farm: {grower: :memberships}}}}}}).find(params.expect(:id))
    authorize! @scan_photo, to: :destroy?, with: ScanPhotoPolicy
    destination = scan_path(@scan_photo.scan_id)
    @scan_photo.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success")
  end
end
