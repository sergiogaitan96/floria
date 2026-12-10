class Crops::ScansController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_crop
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @crop, to: :read?, with: CropPolicy
    @pagy, @scans = pagy(:offset, authorized_scope(@crop.scans, type: :active_record_relation, as: :read, with: ScanPolicy).newest_first, limit: PAGE_LIMIT)
    new_scan = @crop.scans.build
    new_scan.captured_by = current_account
    @can_create_scans = allowed_to?(:record?, new_scan, with: ScanPolicy)
  end

  def new
    authorize! @crop, to: :read?, with: CropPolicy
    @scan = @crop.scans.build
    @scan.captured_by = current_account
    authorize! @scan, to: :record?, with: ScanPolicy
  end

  def create
    authorize! @crop, to: :read?, with: CropPolicy
    @scan = @crop.scans.build(scan_params)
    @scan.captured_by = current_account
    authorize! @scan, to: :record?, with: ScanPolicy
    if @scan.save
      redirect_to scan_path(@scan), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_crop
    @crop = authorized_scope(Crop.all, type: :active_record_relation, as: :read, with: CropPolicy).preload({bed: {greenhouse: {farm: {grower: :memberships}}}}).find(params.expect(:crop_id))
  end

  def scan_params
    params.expect(scan: [:captured_at, :source, :notes])
  end
end
