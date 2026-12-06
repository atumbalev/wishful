class ItemsController < ApplicationController
  before_action :set_wishlist
  before_action :set_item, except: %i[new create]

  def new
    @item = @wishlist.items.build
  end

  def edit
  end

  def show
  end

  def create
    @item = @wishlist.items.build(item_params)

    if @item.save
      redirect_to [ @wishlist, @item ], notice: "Item added to wishlist!"
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @item.update(item_params)
      redirect_to [ @wishlist, @item ], notice: "Item was updated!", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @item.destroy
    redirect_to @wishlist, notice: "Item deleted!", status: :see_other
  end

  private
  def set_wishlist
    @wishlist = Current.user.wishlists.find(params[:wishlist_id])
  end

  def set_item
    @item = @wishlist.items.find(params[:id])
  end

  def item_params
    params.expect(item: [ :name, :url, :price, :size, :note ])
  end
end
