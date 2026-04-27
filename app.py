import streamlit as st
import pandas as pd
import pyodbc

# Kết nối SQL Server
def get_conn():
    conn_str = ("Driver={SQL Server};"
                "Server=DESKTOP-2ILR9QM\SQLEXPRESS;" # <-- Nhớ thay tên máy ở đây
                "Database=InstrumentStore_Management;"
                "Trusted_Connection=yes;")
    return pyodbc.connect(conn_str)

# Thiết lập cấu hình trang (Tùy chọn thêm để giao diện đẹp hơn)
st.set_page_config(page_title="Hệ thống Quản lý Nhạc cụ", layout="wide")

st.sidebar.title("🎹 Quản Lý Nhạc Cụ")
choice = st.sidebar.radio("Chức năng hệ thống:", 
                          ["Cập nhật dữ liệu", "Truy vấn dữ liệu", "Thống kê & Báo cáo", "Nhật ký hệ thống"])

conn = get_conn()

# --- A. CẬP NHẬT DỮ LIỆU ---
if choice == "Cập nhật dữ liệu":
    st.header("📦 Quản lý danh sách sản phẩm")
    
    # Lấy dữ liệu mới nhất để hiển thị
    df = pd.read_sql("SELECT * FROM Products", conn)
    st.dataframe(df, use_container_width=True)

    tab1, tab2, tab3 = st.tabs(["➕ Thêm mới", "📝 Sửa thông tin", "🗑️ Xóa sản phẩm"])

    # --- 1. THÊM ---
    with tab1:
        st.subheader("Thêm sản phẩm mới vào hệ thống")
        with st.form("add_form"):
            name = st.text_input("Tên nhạc cụ (ProductName)*")
            brand = st.text_input("Thương hiệu (Brand) - Ví dụ: Yamaha, Fender")
            material = st.text_input("Chất liệu (Material) - Ví dụ: Gỗ Hồng Mộc")
            description = st.text_area("Mô tả sản phẩm (Description)")
            
            category_id = st.number_input("ID Loại (CategoryID)", min_value=1, step=1)
            supplier_id = st.number_input("ID Nhà cung cấp (SupplierID)", min_value=1, step=1)
            warranty = st.number_input("Bảo hành (Tháng)", min_value=0, value=12)
            
            submitted = st.form_submit_button("Xác nhận Thêm Sản Phẩm")
            
            if submitted:
                if name:
                    try:
                        cursor = conn.cursor()
                        sql = """
                            INSERT INTO Products (ProductName, CategoryID, SupplierID, Brand, Material, WarrantyMonths, Description)
                            VALUES (?, ?, ?, ?, ?, ?, ?)
                        """
                        cursor.execute(sql, (name, category_id, supplier_id, brand, material, warranty, description))
                        conn.commit()
                        st.success(f"✅ Đã thêm thành công nhạc cụ: {name}")
                        st.rerun()
                    except Exception as e:
                        st.error(f"❌ Lỗi khi thêm dữ liệu: {e}")
                else:
                    st.warning("⚠️ Vui lòng nhập Tên nhạc cụ vì đây là thông tin bắt buộc.")

    # --- 2. SỬA ---
    with tab2:
        st.subheader("Chỉnh sửa thông tin sản phẩm")
        edit_id = st.number_input("Nhập ProductID cần sửa", min_value=1, step=1, key="edit_id")
        
        if st.button("Lấy thông tin cũ"):
            cursor = conn.cursor()
            cursor.execute("SELECT * FROM Products WHERE ProductID = ?", (edit_id,))
            row = cursor.fetchone()
            
            if row:
                st.session_state['old_data'] = row
                st.success(f"🔍 Đã tìm thấy sản phẩm: {row[1]}")
            else:
                st.error("❌ Không tìm thấy sản phẩm với ID này!")

        if 'old_data' in st.session_state:
            old = st.session_state['old_data']
            with st.form("edit_form"):
                st.write(f"**Đang sửa cho ID:** {old[0]}")
                u_name = st.text_input("Tên nhạc cụ", value=old[1])
                u_cat = st.number_input("ID Loại", value=int(old[2] or 0))
                u_sup = st.number_input("ID Nhà cung cấp", value=int(old[3] or 0))
                u_brand = st.text_input("Thương hiệu", value=old[4] or "")
                u_mat = st.text_input("Chất liệu", value=old[5] or "")
                u_war = st.number_input("Bảo hành (tháng)", value=int(old[6] or 12))
                u_desc = st.text_area("Mô tả mới", value=old[7] or "")
                
                btn_update = st.form_submit_button("Xác nhận Cập nhật")
                
                if btn_update:
                    try:
                        cursor = conn.cursor()
                        sql_update = """
                            UPDATE Products 
                            SET ProductName = ?, CategoryID = ?, SupplierID = ?, 
                                Brand = ?, Material = ?, WarrantyMonths = ?, Description = ?
                            WHERE ProductID = ?
                        """
                        cursor.execute(sql_update, (u_name, u_cat, u_sup, u_brand, u_mat, u_war, u_desc, edit_id))
                        conn.commit()
                        st.success("✨ Cập nhật thông tin thành công!")
                        del st.session_state['old_data']
                        st.rerun()
                    except Exception as e:
                        st.error(f"❌ Lỗi: {e}")
        
    # --- 3. XÓA ---
    with tab3:
        st.subheader("Xóa sản phẩm khỏi hệ thống")
        del_id = st.number_input("Nhập ID sản phẩm muốn xóa", min_value=1, step=1)
        st.warning(f"🚨 Lưu ý: Hành động này không thể hoàn tác cho ID {del_id}")
        if st.button("Xác nhận Xóa Vĩnh Viễn"):
            try:
                cursor = conn.cursor()
                cursor.execute("DELETE FROM Products WHERE ProductID = ?", (del_id,))
                conn.commit()
                st.error(f"🗑️ Đã xóa sản phẩm ID {del_id}")
                st.rerun()
            except Exception as e:
                st.error(f"❌ Không thể xóa (Sản phẩm có thể đang tồn tại trong đơn hàng): {e}")

# --- B. TRUY VẤN ---
elif choice == "Truy vấn dữ liệu":
    st.header("🔍 Bộ lọc tìm kiếm sản phẩm")
    
    c1, c2, c3 = st.columns([2, 1, 1])
    with c1:
        search_name = st.text_input("Nhập tên hoặc mô tả...", placeholder="Ví dụ: Guitar, Yamaha...")
    with c2:
        brands_df = pd.read_sql("SELECT DISTINCT Brand FROM Products WHERE Brand IS NOT NULL", conn)
        brand_list = ["Tất cả"] + list(brands_df['Brand'])
        selected_brand = st.selectbox("Lọc theo Thương hiệu", brand_list)
    with c3:
        warranty_limit = st.number_input("Bảo hành từ (tháng)", min_value=0, value=0)

    query = "SELECT * FROM Products WHERE 1=1"
    params = []

    if search_name:
        query += " AND (ProductName LIKE ? OR Description LIKE ?)"
        params.extend([f"%{search_name}%", f"%{search_name}%"])
    if selected_brand != "Tất cả":
        query += " AND Brand = ?"
        params.append(selected_brand)
    if warranty_limit > 0:
        query += " AND WarrantyMonths >= ?"
        params.append(warranty_limit)

    df_result = pd.read_sql(query, conn, params=params)

    st.write(f"Tìm thấy **{len(df_result)}** sản phẩm phù hợp.")
    
    if not df_result.empty:
        st.dataframe(df_result, use_container_width=True, hide_index=True)
        st.divider()
        st.subheader("📋 Xem chi tiết mô tả")
        selected_id = st.selectbox("Chọn ProductID để xem chi tiết", df_result['ProductID'])
        detail = df_result[df_result['ProductID'] == selected_id].iloc[0]
        st.info(f"**Mô tả sản phẩm:** {detail['Description'] if detail['Description'] else 'Không có mô tả.'}")
    else:
        st.warning("Không tìm thấy kết quả nào phù hợp với bộ lọc.")

# --- C. THỐNG KÊ ---
elif choice == "Thống kê & Báo cáo":
    st.header("📊 Thống kê số lượng bán theo tháng")
    year_to_check = st.number_input("Nhập năm cần xem báo cáo", min_value=2000, max_value=2099, value=2026)

    query_pivot = f"""
        SELECT 
            P.ProductID, 
            P.ProductName,
            SUM(CASE WHEN MONTH(O.order_date) = 1 THEN I.Quantity ELSE 0 END) AS [T1],
            SUM(CASE WHEN MONTH(O.order_date) = 2 THEN I.Quantity ELSE 0 END) AS [T2],
            SUM(CASE WHEN MONTH(O.order_date) = 3 THEN I.Quantity ELSE 0 END) AS [T3],
            SUM(CASE WHEN MONTH(O.order_date) = 4 THEN I.Quantity ELSE 0 END) AS [T4],
            SUM(CASE WHEN MONTH(O.order_date) = 5 THEN I.Quantity ELSE 0 END) AS [T5],
            SUM(CASE WHEN MONTH(O.order_date) = 6 THEN I.Quantity ELSE 0 END) AS [T6],
            SUM(CASE WHEN MONTH(O.order_date) = 7 THEN I.Quantity ELSE 0 END) AS [T7],
            SUM(CASE WHEN MONTH(O.order_date) = 8 THEN I.Quantity ELSE 0 END) AS [T8],
            SUM(CASE WHEN MONTH(O.order_date) = 9 THEN I.Quantity ELSE 0 END) AS [T9],
            SUM(CASE WHEN MONTH(O.order_date) = 10 THEN I.Quantity ELSE 0 END) AS [T10],
            SUM(CASE WHEN MONTH(O.order_date) = 11 THEN I.Quantity ELSE 0 END) AS [T11],
            SUM(CASE WHEN MONTH(O.order_date) = 12 THEN I.Quantity ELSE 0 END) AS [T12],
            SUM(I.Quantity) AS [Tổng Cả Năm]
        FROM Products AS P
        LEFT JOIN OrderItems AS I ON P.ProductID = I.ProductID
        LEFT JOIN Orders AS O ON O.id = I.OrderID
        WHERE YEAR(O.order_date) = {year_to_check}
        GROUP BY P.ProductID, P.ProductName
    """
    
    try:
        df_pivot = pd.read_sql(query_pivot, conn)
        if not df_pivot.empty:
            st.subheader(f"Bảng dữ liệu chi tiết năm {year_to_check}")
            st.dataframe(df_pivot, use_container_width=True, hide_index=True)
            
            st.divider()
            st.subheader("🔝 Top 10 sản phẩm bán chạy nhất")
            top_sales = df_pivot.sort_values('Tổng Cả Năm', ascending=False).head(10)
            st.bar_chart(top_sales.set_index('ProductName')['Tổng Cả Năm'])
        else:
            st.warning(f"Chưa có dữ liệu bán hàng cho năm {year_to_check}")
    except Exception as e:
        st.error(f"Lỗi khi truy vấn dữ liệu thống kê: {e}")
        
# --- D. NHẬT KÝ ---
elif choice == 'Nhật ký hệ thống':
    st.header("📜 Nhật ký hệ thống (Audit Log)")
    try:
        df_log = pd.read_sql("SELECT TOP 50 * FROM Audit_Log", conn)
        if not df_log.empty:
            st.dataframe(df_log, use_container_width=True)
        else:
            st.info("Nhật ký hiện đang trống.")
    except Exception as e:
        st.error(f"Không thể tải nhật ký: {e}")