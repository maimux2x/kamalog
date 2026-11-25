class My::PiecesController < ApplicationController
  def index
    @pagy, @pieces = pagy(current_membership.pieces.includes(logs: {steps: :kind}).order(:created_at))
  end

  def show
    @piece = current_membership.pieces.find(params[:id])
  end

  def new
    @piece = current_membership.pieces.new

    @piece.clay_usages.build
  end

  def complete
    @piece  = current_membership.pieces.find(params[:id])
    @photos = @piece.photos.where(id: params[:photo_ids])

    photo_id_to_position = if params[:piece] && params[:piece][:cover_photos_attributes]
      params[:piece][:cover_photos_attributes].values.each_with_object({}) {|v, h|
        h[v[:photo_id].to_i] = v[:position].to_i
      }
    end

    if photo_id_to_position
      @photos = @photos.sort_by { photo_id_to_position[it.id] || @photos.length + 1 }
    end

    @photos.each.with_index 1 do |photo, i|
      @piece.cover_photos.new(photo:, position: i)
    end
  end

  def create
    @piece = current_membership.pieces.new(piece_params)

    if @piece.save
      redirect_to studio_my_piece_path(current_studio, @piece), status: :see_other, notice: '製作中の作品を登録しました。'
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @piece        = current_membership.pieces.find(params[:id])
    @clay_usages  = @piece.clay_usages.order(:created_at)
    @glaze_usages = @piece.glaze_usages.order(:created_at)
  end

  def update
    @piece = current_membership.pieces.find(params[:id])

    if @piece.update(piece_params)
      if @piece.complete?
        redirect_to studio_my_piece_path(current_studio, @piece), status: :see_other, notice: '作品を完成品に更新しました。'
      else
        redirect_to studio_my_piece_path(current_studio, @piece), status: :see_other, notice: '製作中の作品を更新しました。'
      end
    else
      @clay_usages  = @piece.clay_usages
      @glaze_usages = @piece.glaze_usages

      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    current_membership.pieces.find(params[:id]).destroy!

    redirect_to studio_my_pieces_path(current_studio), status: :see_other, notice: '製作中の作品を削除しました。'
  end

  private

  def piece_params
    params.expect(piece: [
      :title,
      :form_method,
      :description,
      :complete,

      clay_usages_attributes: [[
        :clay_id,
        :weight_amount,
        :weight_unit,
        :id,
        :_destroy
      ]],

      glaze_usages_attributes: [[
        :glaze_id,
        :id,
        :_destroy
      ]],

      cover_photos_attributes: [[
        :id,
        :photo_id,
        :caption,
        :position,
        :_destroy
      ]]
    ])
  end
end
