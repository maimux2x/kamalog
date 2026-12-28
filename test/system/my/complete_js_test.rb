require 'application_system_test_case'

class My::CompleteJsTest < ApplicationSystemTestCase
  driven_by_simulated

  setup do
    @studio = studios(:wonderland)
    @piece  = pieces(:cup)

    visit root_path

    mock_auth users(:alice) do
      click_on 'Google で続ける'
    end

    assert_text 'ログインしました。'
  end

  test '作業記録から作品を完成品に更新する' do
    visit new_studio_my_piece_log_path(@studio, @piece)

    fill_in '作業日',       with:              Date.new(2026, 11, 10)
    check   '本焼き',       allow_label_click: true
    fill_in '作業内容',     with:              '作品が完成した。'
    check   '完成品にする', allow_label_click: true

    click_on '登録する'

    assert_text '作業記録を登録しました。'
    assert_text '代表画像を選ぶ'

    check 'dish_cup.png を選ぶ', allow_label_click: true
    check 'dish.png を選ぶ',     allow_label_click: true

    assert_text '選択中 2枚'
    assert_text 'カップの説明'
    assert_text '皿の説明'

    fill_in '作品説明', with: '自分用のマグカップを作った'

    click_on '完成品に更新する'

    assert_text '作品を完成品に更新しました。'

    within '.kml-detail__main' do
      assert_text '完成'
    end
  end

  test '作品登録画面から代表画像選択画面に遷移できる' do
    visit studio_my_pieces_path(@studio)

    click_on '作品を登録'

    fill_in '作品名',     with:              'お茶碗'
    select  '電動ろくろ', from:              '成形方法'
    select  '白土',       from:              '土'
    fill_in '使用量',     with:              '0.5'
    choose  'kg',         allow_label_click: true

    click_on '釉薬を追加'

    select '白マット', from: '釉薬'

    check 'もう完成している', allow_label_click: true

    click_on '登録する'

    assert_text '作品を登録しました。'
    assert_text '代表画像を選ぶ'
  end

  test '作品編集画面から代表画像選択画面に遷移できる' do
    visit studio_my_piece_path(@studio, @piece)

    click_on '編集'

    check 'もう完成している', allow_label_click: true

    click_on '更新する'

    assert_text '作品を更新しました。'
    assert_text '代表画像を選ぶ'
  end

  test '代表画像選択画面で画像を並び替える' do
    visit new_studio_my_piece_log_path(@studio, @piece)

    fill_in '作業日',       with:              Date.new(2026, 11, 10)
    check   '本焼き',       allow_label_click: true
    fill_in '作業内容',     with:              '作品が完成した。'
    check   '完成品にする', allow_label_click: true

    click_on '登録する'

    check 'dish_cup.png を選ぶ',  allow_label_click: true
    check 'dish.png を選ぶ',      allow_label_click: true
    check 'imariyaki.png を選ぶ', allow_label_click: true

    assert_text '選択中 3枚'

    source = find('.kml-sortable__row:nth-child(1) .kml-sortable__handle')
    target = find('.kml-sortable__row:nth-child(2)')

    source.drag_to target

    within '.kml-sortable__row:nth-child(1)' do
      assert_selector 'img[src$="/dish.png"]'
      assert_text     '皿の説明'
    end

    within '.kml-sortable__row:nth-child(2)' do
      assert_selector 'img[src$="/dish_cup.png"]'
      assert_text     'カップの説明'
    end

    uncheck 'dish_cup.png を選ぶ', allow_label_click: true

    within '.kml-sortable__row:nth-child(1)' do
      assert_selector 'img[src$="/dish.png"]'
      assert_text     '皿の説明'
    end

    within '.kml-sortable__row:nth-child(2)' do
      assert_selector 'img[src$="/imariyaki.png"]'
      assert_text     '小さなプレートの説明'
    end

    check 'dish_cup.png を選ぶ', allow_label_click: true

    within '.kml-sortable__row:nth-child(1)' do
      assert_selector 'img[src$="/dish.png"]'
      assert_text     '皿の説明'
    end

    within '.kml-sortable__row:nth-child(2)' do
      assert_selector 'img[src$="/imariyaki.png"]'
      assert_text     '小さなプレートの説明'
    end

    within '.kml-sortable__row:nth-child(3)' do
      assert_selector 'img[src$="/dish_cup.png"]'
      assert_text     'カップの説明'
    end
  end
end
