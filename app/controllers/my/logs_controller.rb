class My::LogsController < ApplicationController
  def new
    @log = find_piece.logs.new
    @log.assign_attributes log_params
    @log.date ||= Date.current
  end

  def create
    @log = find_piece.logs.new
    @log.assign_attributes log_params

    if @log.save
      if params[:complete]
        redirect_to complete_studio_my_piece_path(current_studio, @log.piece), status: :see_other, notice: '作業記録を登録しました。'
      else
        redirect_to studio_my_piece_path(current_studio, @log.piece), status: :see_other, notice: '作業記録を登録しました。'
      end
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    @log = find_piece.logs.find(params[:id])
  end

  def update
    @log = find_piece.logs.find(params[:id])

    if @log.update(log_params)
      if params[:complete]
        redirect_to complete_studio_my_piece_path(current_studio, @log.piece), status: :see_other, notice: '作業記録を更新しました。'
      else
        redirect_to studio_my_piece_path(current_studio, @log.piece), status: :see_other, notice: '作業記録を更新しました。'
      end
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    piece = find_piece
    piece.logs.find(params[:id]).destroy!

    redirect_to studio_my_piece_path(current_studio, piece), status: :see_other, notice: '作業記録を削除しました。'
  end

  private

  def log_params
    params.fetch(:log, {}).permit(
      :date,
      :body,
      kind_ids: [],

      piece_attributes: [
        :id,
        glaze_usages_attributes: [[
          :glaze_id,
          :id,
          :_destroy
        ]]
      ],

      photos_attributes: [[
        :id,
        :file,
        :caption,
        :position,
        :_destroy
      ]]
    )
  end

  def find_piece
    current_membership.pieces.find(params[:piece_id])
  end
end
