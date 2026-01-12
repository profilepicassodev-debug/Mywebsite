"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { Plus, Edit, Trash2, Coffee } from "lucide-react"
import { compressImage } from "@/lib/utils/imageCompression"

export default function MenuManagementPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [menuItems, setMenuItems] = useState<any[]>([])
  const [showForm, setShowForm] = useState(false)
  const [editingItemId, setEditingItemId] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    name: "",
    category: "beverage",
    price: "",
    description: "",
    visible: true,
    image_url: "",
    images: [] as string[]
  })
  const [imagePreviews, setImagePreviews] = useState<string[]>([])

  const fetchMenu = async () => {
    try {
      const response = await cafeApi.getMenu()
      const menuData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setMenuItems(menuData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch menu items")
      setMenuItems([])
    }
  }

  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
      router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
    fetchMenu()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload: any = { ...formData }
      
      // Convert price to number
      if (payload.price) {
        payload.price = parseFloat(payload.price)
      }
      
      // Convert images array for backend
      const imagesArray = formData.images.length > 0 ? formData.images : (formData.image_url ? [formData.image_url] : [])
      payload.images = imagesArray
      
      // Remove image_url if images array is provided
      if (payload.images.length > 0) {
        delete payload.image_url
      }
      
      // Add location_id if not editing
      if (!editingItemId && userLocationId) {
        payload.location_id = userLocationId
      }
      
      if (editingItemId) {
        // Update existing item
        await cafeApi.updateMenuItem(editingItemId, payload)
        toast.success("Menu item updated successfully")
      } else {
        // Create new item
        await cafeApi.createMenuItem(payload)
        toast.success("Menu item created successfully")
      }
      
      // Reset form
      setShowForm(false)
      setEditingItemId(null)
      setFormData({ name: "", category: "beverage", price: "", description: "", visible: true, image_url: "", images: [] })
      setImagePreviews([])
      fetchMenu()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || `Failed to ${editingItemId ? 'update' : 'create'} menu item`)
    }
  }

  const handleEdit = (item: any) => {
    // Support both images array and image_url for backward compatibility
    const images = item.images && Array.isArray(item.images) && item.images.length > 0 
      ? item.images 
      : (item.image_url ? [item.image_url] : [])
    
    setEditingItemId(item.id)
    setFormData({
      name: item.name || "",
      category: item.category || "beverage",
      price: item.price?.toString() || "",
      description: item.description || "",
      visible: item.visible !== undefined ? item.visible : (item.is_available !== undefined ? item.is_available : true),
      image_url: "",
      images: images
    })
    setImagePreviews(images)
    setShowForm(true)
    
    // Scroll to form
    setTimeout(() => {
      const formElement = document.getElementById('menu-form')
      if (formElement) {
        formElement.scrollIntoView({ behavior: 'smooth', block: 'start' })
      }
    }, 100)
  }

  const handleCancel = () => {
    setShowForm(false)
    setEditingItemId(null)
    setFormData({ name: "", category: "beverage", price: "", description: "", visible: true, image_url: "", images: [] })
    setImagePreviews([])
  }

  const handleDelete = async (id: string) => {
    if (confirm("Are you sure you want to delete this item?")) {
      try {
        await cafeApi.deleteMenuItem(id)
        fetchMenu()
        toast.success("Menu item deleted successfully")
      } catch (error: any) {
        console.error("Error:", error)
        toast.error(error?.response?.data?.message || "Failed to delete menu item")
      }
    }
  }

  const categories = ["beverage", "food", "snack", "supplement"]

  const handleImageChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.target.files
    if (!files || files.length === 0) return
    
    const validFiles: File[] = []
    const invalidFiles: string[] = []
    
    // Validate all files (check type, but allow larger files as we'll compress them)
    Array.from(files).forEach((file) => {
      if (!file.type.startsWith('image/')) {
        invalidFiles.push(`${file.name} (not an image)`)
        return
      }
      
      // Allow larger files - we'll compress them
      if (file.size > 20 * 1024 * 1024) {
        invalidFiles.push(`${file.name} (too large, max 20MB before compression)`)
        return
      }
      
      validFiles.push(file)
    })
    
    if (invalidFiles.length > 0) {
      toast.error(`Some files were skipped: ${invalidFiles.join(', ')}`)
    }
    
    if (validFiles.length === 0) return
    
    // Show loading toast
    const loadingToast = toast.loading(`Processing ${validFiles.length} image(s)...`)
    
    // Process all files with compression
    const newPreviews: string[] = []
    const newImages: string[] = []
    let processedCount = 0
    const errors: string[] = []
    
    for (const file of validFiles) {
      try {
        // Compress image (max 800x800, 200KB, quality 0.8)
        const compressedFile = await compressImage(file, {
          maxWidth: 1200,
          maxHeight: 1200,
          quality: 0.85,
          maxSizeKB: 300, // 300KB max after compression
        })
        
        // Read compressed file
        const reader = new FileReader()
        reader.onloadend = () => {
          const result = reader.result as string
          newPreviews.push(result)
          newImages.push(result)
          processedCount++
          
          if (processedCount === validFiles.length) {
            toast.dismiss(loadingToast)
            if (errors.length > 0) {
              toast.warning(`Some images had issues: ${errors.join(', ')}`)
            }
            if (newImages.length > 0) {
              const originalSize = validFiles.reduce((sum, f) => sum + f.size, 0)
              const compressedSize = newImages.reduce((sum, img) => sum + (img.length * 3 / 4), 0) // Approximate base64 size
              toast.success(
                `Added ${newImages.length} image(s). ` +
                `Compressed from ${(originalSize / 1024 / 1024).toFixed(1)}MB to ${(compressedSize / 1024 / 1024).toFixed(1)}MB`
              )
              setImagePreviews([...imagePreviews, ...newPreviews])
              setFormData({...formData, images: [...formData.images, ...newImages]})
            }
          }
        }
        reader.onerror = () => {
          errors.push(`Failed to read ${file.name}`)
          processedCount++
          if (processedCount === validFiles.length) {
            toast.dismiss(loadingToast)
            if (errors.length > 0) {
              toast.error(`Failed to process: ${errors.join(', ')}`)
            }
            if (newImages.length > 0) {
              setImagePreviews([...imagePreviews, ...newPreviews])
              setFormData({...formData, images: [...formData.images, ...newImages]})
            }
          }
        }
        reader.readAsDataURL(compressedFile)
      } catch (error: any) {
        errors.push(`${file.name}: ${error.message || 'compression failed'}`)
        processedCount++
        if (processedCount === validFiles.length) {
          toast.dismiss(loadingToast)
          if (errors.length > 0) {
            toast.error(`Failed to process: ${errors.join(', ')}`)
          }
          if (newImages.length > 0) {
            setImagePreviews([...imagePreviews, ...newPreviews])
            setFormData({...formData, images: [...formData.images, ...newImages]})
          }
        }
      }
    }
    
    // Reset input
    e.target.value = ''
  }

  const handleRemoveImage = (index: number) => {
    const newPreviews = imagePreviews.filter((_, i) => i !== index)
    const newImages = formData.images.filter((_, i) => i !== index)
    setImagePreviews(newPreviews)
    setFormData({...formData, images: newImages})
  }

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-2 sm:gap-3 mb-2">
            <div className="h-10 w-10 sm:h-12 sm:w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
              <Coffee className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
            </div>
            <div className="flex-1 min-w-0">
              <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Menu Management</h1>
              {userLocationName && (
                <span className="inline-block mt-2 px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB]">
                  {userLocationName}
                </span>
              )}
            </div>
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">Manage cafe menu items and categories</p>
        </div>
        <button
          onClick={() => {
            if (showForm && editingItemId) {
              handleCancel()
            } else {
              setShowForm(!showForm)
            }
          }}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto"
          >
          <Plus size={18} className="sm:hidden mr-1" />
          <Plus size={20} className="hidden sm:block mr-2" />
          <span>{showForm && editingItemId ? "Cancel Edit" : "Add Item"}</span>
        </button>
      </div>

      {/* Add/Edit Menu Item Form */}
      {showForm && (
        <div id="menu-form" className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
          <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">
            {editingItemId ? "Edit Menu Item" : "Add Menu Item"}
          </h2>
          <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Item Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Category *</label>
                <select
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                >
                  {categories.map(cat => (
                    <option key={cat} value={cat}>{cat.charAt(0).toUpperCase() + cat.slice(1)}</option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Price (₹) *</label>
                <input
                  type="number"
                  required
                  value={formData.price}
                  onChange={(e) => setFormData({...formData, price: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
              <div className="flex items-center">
                <div className="flex items-center gap-2 pt-6 sm:pt-7">
                  <input
                    type="checkbox"
                    checked={formData.visible}
                    onChange={(e) => setFormData({...formData, visible: e.target.checked})}
                    className="w-4 h-4 sm:w-5 sm:h-5"
                  />
                  <label className="block text-xs sm:text-sm font-bold text-gray-900">Visible</label>
                </div>
              </div>
            </div>
            <div>
              <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Description</label>
              <textarea
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
                rows={3}
                className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
              />
            </div>
            
            {/* Multiple Image Upload */}
            <div>
              <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Product Images (Multiple)</label>
              <div className="space-y-2 sm:space-y-3">
                {/* Upload Area */}
                <div className="border-2 border-dashed border-white/60 rounded-lg sm:rounded-xl p-4 sm:p-6 bg-white/20 hover:bg-white/30 transition-colors">
                  <label className="cursor-pointer flex flex-col items-center justify-center">
                    <div className="flex flex-col items-center">
                      <svg
                        className="mx-auto h-8 w-8 sm:h-12 sm:w-12 text-gray-400"
                        stroke="currentColor"
                        fill="none"
                        viewBox="0 0 48 48"
                      >
                        <path
                          d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02"
                          strokeWidth={2}
                          strokeLinecap="round"
                          strokeLinejoin="round"
                        />
                      </svg>
                      <div className="flex text-xs sm:text-sm text-gray-600 mt-2">
                        <label className="relative cursor-pointer bg-white/50 rounded-md font-medium text-gray-900 hover:text-gray-700 px-3 sm:px-4 py-1.5 sm:py-2 text-xs sm:text-sm">
                          <span>Upload Images</span>
                          <input
                            type="file"
                            className="sr-only"
                            accept="image/*"
                            multiple
                            onChange={handleImageChange}
                          />
                        </label>
                      </div>
                      <p className="text-[10px] sm:text-xs text-gray-500 mt-1 sm:mt-2 text-center px-2">
                        PNG, JPG, GIF up to 20MB each (will be compressed automatically)
                      </p>
                    </div>
                  </label>
                </div>
                
                {/* Image Previews Grid */}
                {imagePreviews.length > 0 && (
                  <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-2 sm:gap-4">
                    {imagePreviews.map((preview, index) => (
                      <div key={index} className="relative group">
                        <div className="relative w-full h-24 sm:h-32 rounded-lg sm:rounded-xl overflow-hidden border-2 border-white/60">
                          <img 
                            src={preview} 
                            alt={`Preview ${index + 1}`}
                            className="w-full h-full object-cover"
                          />
                          <button
                            type="button"
                            onClick={() => handleRemoveImage(index)}
                            className="absolute top-1 sm:top-2 right-1 sm:right-2 p-1 sm:p-1.5 bg-red-500 text-white rounded-full opacity-0 group-hover:opacity-100 transition-opacity hover:bg-red-600"
                            title="Remove image"
                          >
                            <svg className="w-3 h-3 sm:w-4 sm:h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                            </svg>
                          </button>
                        </div>
                        <p className="text-[10px] sm:text-xs text-gray-600 text-center mt-1">Image {index + 1}</p>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
            <div className="flex flex-col sm:flex-row gap-2 sm:gap-4 pt-3 sm:pt-4">
              <button type="submit" className="btn-glass-primary font-bold text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto order-2 sm:order-1">
                {editingItemId ? "Update Item" : "Add Item"}
              </button>
              <button
                type="button"
                onClick={handleCancel}
                className="btn-glass-premium text-gray-700 font-bold px-4 sm:px-6 py-2 text-xs sm:text-sm w-full sm:w-auto order-1 sm:order-2"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Menu Items Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
        {menuItems.length === 0 ? (
          <div className="col-span-full text-center py-8 sm:py-12">
            <Coffee className="h-12 w-12 sm:h-16 sm:w-16 text-gray-400 mx-auto mb-3" />
            <p className="text-sm sm:text-base text-gray-600 font-semibold">No menu items found</p>
          </div>
        ) : (
          menuItems.map((item: any) => {
            // Support both images array and image_url for backward compatibility
            const images = item.images && Array.isArray(item.images) && item.images.length > 0 
              ? item.images 
              : (item.image_url ? [item.image_url] : [])
            const hasImages = images.length > 0
            
            return (
            <div key={item.id} className="glass-card-premium p-4 sm:p-6 overflow-hidden hover:scale-[1.02] transition-transform">
              {hasImages && (
                <div className="relative w-full h-36 sm:h-48 mb-3 sm:mb-4 rounded-lg sm:rounded-xl overflow-hidden border-2 border-white/60">
                  <img 
                    src={images[0]} 
                    alt={item.name}
                    className="w-full h-full object-cover"
                    onError={(e) => {
                      (e.target as HTMLImageElement).style.display = 'none';
                    }}
                  />
                  {images.length > 1 && (
                    <div className="absolute top-1.5 sm:top-2 right-1.5 sm:right-2 px-1.5 sm:px-2 py-0.5 sm:py-1 bg-black/60 backdrop-blur-sm text-white text-[10px] sm:text-xs font-bold rounded">
                      +{images.length - 1} more
                    </div>
                  )}
                </div>
              )}
              <div className="flex items-start justify-between mb-3 sm:mb-4 gap-2">
                <div className="flex items-center gap-2 sm:gap-3 flex-1 min-w-0">
                  {!hasImages && (
                    <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                      <Coffee size={20} className="sm:hidden text-[#F59E0B]" />
                      <Coffee size={24} className="hidden sm:block text-[#F59E0B]" />
                    </div>
                  )}
                  <div className="flex-1 min-w-0">
                    <h3 className="font-black text-base sm:text-lg text-gray-900 truncate">{item.name}</h3>
                    <span className="text-xs sm:text-sm text-gray-600 font-semibold capitalize truncate block">{item.category}</span>
                  </div>
                </div>
                <span className={`px-2 sm:px-3 py-1 sm:py-1.5 rounded-lg sm:rounded-xl text-[10px] sm:text-xs font-bold border-2 whitespace-nowrap flex-shrink-0 ${
                  item.visible ? "bg-green-100 text-green-800 border-green-200" : "bg-red-100 text-red-800 border-red-200"
                }`}>
                  {item.visible ? "Available" : "Unavailable"}
                </span>
              </div>
              
              {item.description && (
                <p className="text-xs sm:text-sm text-gray-600 font-semibold mb-3 sm:mb-4 line-clamp-2 break-words">{item.description}</p>
              )}
              
              <div className="flex items-center justify-between gap-2">
                <span className="text-xl sm:text-2xl font-black text-[#87CEEB]">₹{item.price}</span>
                <div className="flex gap-1.5 sm:gap-2">
                  <button
                    onClick={() => handleEdit(item)}
                    className="btn-glass-premium p-1.5 sm:p-2 text-gray-700 hover:bg-white/40 transition-colors"
                    title="Edit item"
                  >
                    <Edit size={14} className="sm:hidden" />
                    <Edit size={16} className="hidden sm:block" />
                  </button>
                  <button
                    onClick={() => handleDelete(item.id)}
                    className="btn-glass-premium p-1.5 sm:p-2 text-red-600 hover:bg-red-100/40 transition-colors"
                    title="Delete item"
                  >
                    <Trash2 size={14} className="sm:hidden" />
                    <Trash2 size={16} className="hidden sm:block" />
                  </button>
                </div>
              </div>
            </div>
            )
          })
        )}
      </div>
    </div>
  )
}
