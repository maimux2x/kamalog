class My::PiecesController < ApplicationController
  def index
    @in_progress = current_membership.pieces.in_progress.includes(
      :photos,

      logs: {
        steps: :kind
      }
    ).merge(Photo.with_attached_file).order(:created_at)

    @complete = current_membership.pieces.complete.includes(
      cover_photos: :photo
    ).merge(Photo.with_attached_file).order(completed_at: :desc)
  end

  def show
    @piece = current_membership.pieces.find(params[:id])
  end

  def new
    @piece = current_membership.pieces.new

    @piece.clay_usages.build
  end

  def create
    @piece = current_membership.pieces.new(piece_params)

    if @piece.save
      if @piece.complete?
        redirect_to new_studio_my_piece_completion_path(current_studio, @piece), status: :see_other
      else
        redirect_to studio_my_piece_path(current_studio, @piece), status: :see_other, notice: '製作中の作品を登録しました。'
      end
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
        redirect_to new_studio_my_piece_completion_path(current_studio, @piece), status: :see_other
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
      ]]
    ])
  end
end
