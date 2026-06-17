import streamlit as st
import pandas as pd
import pyodbc


def get_db_connection():
    conn_str = (
        "DRIVER={SQL Server};"
        "Server=DESKTOP-2ILR9QM\SQLEXPRESS;" 
        "DATABASE=InstrumentStore_Management;"
        "Trusted_Connection=yes;" 
    )
    return pyodbc.connect(conn_str)

st.set_page_config(
    page_title="Hệ thống Quản lý Nhạc cụ",
    page_icon="🎸",
    layout="wide"  
)

def check_login(username, password):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        
        # Truy vấn kiểm tra tài khoản và mật khẩu
        # Lưu ý: Chỉ lấy những nhân viên có Status là 'Active' hoặc 'Probation'
        query = """
            SELECT FullName, Position, Status 
            FROM Employees 
            WHERE Username = ? AND Password = ? AND Status NOT IN ('Resigned')
        """
        cursor.execute(query, (username, password))
        row = cursor.fetchone()
        conn.close()

        if row:
            # Trả về một dictionary chứa thông tin nhân viên
            return {
                "name": row[0],
                "role": row[1],
                "status": row[2]
            }
        return None
    except Exception as e:
        st.error(f"Lỗi kết nối cơ sở dữ liệu: {e}")
        return None
    
    
# --- GIAO DIỆN LOGIN ---
if "user_info" not in st.session_state:
    st.title("🎹 Đăng nhập Hệ thống Nhạc cụ")
    with st.form("login_form"):
        user = st.text_input("Username")
        pwd = st.text_input("Password", type="password")
        submit = st.form_submit_button("Đăng nhập")
        
        if submit:
            info = check_login(user, pwd)
            if info:
                st.session_state["user_info"] = info
                st.rerun()
            else:
                st.error("Sai tài khoản hoặc mật khẩu!")

# --- GIAO DIỆN SAU KHI ĐĂNG NHẬP ---
else:
    user_info = st.session_state["user_info"]
    st.sidebar.success(f"Xin chào, {user_info['name']}")
    st.sidebar.info(f"Chức vụ: {user_info['role']}")
    
    if st.sidebar.button("Đăng xuất"):
        del st.session_state["user_info"]
        st.rerun()

    # --- PHÂN QUYỀN GIAO DIỆN TẠI ĐÂY ---
    #! 1. Giám đốc
    if user_info['role'] == "Giám đốc":
        st.header("📊 Hệ Thống Quản Trị Chiến Lược")
        
        # Tạo các tab để Giám đốc dễ dàng chuyển đổi giữa các mục
        tab_summary, tab_product, tab_staff, tab_inventory, tab_customer, tab_order, tab_log = st.tabs([
            "🏠 Tổng quan", "🎸 Sản phẩm", "👥 Nhân viên", "📦 Kho hàng", "🤝 Khách hàng", "📄 Hóa đơn", "📜 Nhật ký"
        ])

        with tab_summary:
            sub_tab1, sub_tab2 = st.tabs(["📊 Doanh số chi tiết", "📈 Tăng trưởng năm"]);
            
            with sub_tab1:
                # Phần nhập năm để xem báo cáo
                year_to_check = st.number_input("Nhập năm cần xem báo cáo", min_value=2000, max_value=2099, value=2026)

                # Câu lệnh SQL Pivot để thống kê số lượng theo tháng
                query_pivot = f"""
                    SELECT 
                        P.ProductID, 
                        P.ProductName,
                        SUM(CASE WHEN MONTH(O.OrderDate) = 1 THEN I.Quantity ELSE 0 END) AS [T1],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 2 THEN I.Quantity ELSE 0 END) AS [T2],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 3 THEN I.Quantity ELSE 0 END) AS [T3],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 4 THEN I.Quantity ELSE 0 END) AS [T4],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 5 THEN I.Quantity ELSE 0 END) AS [T5],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 6 THEN I.Quantity ELSE 0 END) AS [T6],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 7 THEN I.Quantity ELSE 0 END) AS [T7],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 8 THEN I.Quantity ELSE 0 END) AS [T8],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 9 THEN I.Quantity ELSE 0 END) AS [T9],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 10 THEN I.Quantity ELSE 0 END) AS [T10],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 11 THEN I.Quantity ELSE 0 END) AS [T11],
                        SUM(CASE WHEN MONTH(O.OrderDate) = 12 THEN I.Quantity ELSE 0 END) AS [T12],
                        SUM(I.Quantity) AS [Tổng Cả Năm]
                    FROM Products AS P
                    LEFT JOIN OrderItems AS I ON P.ProductID = I.ProductID
                    LEFT JOIN Orders AS O ON O.OrderID = I.OrderID
                    WHERE YEAR(O.OrderDate) = {year_to_check}
                    GROUP BY P.ProductID, P.ProductName
                """
                
                try:
                    conn = get_db_connection() # Sử dụng hàm kết nối đã viết
                    df_pivot = pd.read_sql(query_pivot, conn)
                    conn.close()

                    if not df_pivot.empty:
                        st.write(f"### 📋 Bảng dữ liệu chi tiết năm {year_to_check}")
                        st.dataframe(df_pivot, use_container_width=True, hide_index=True)
                        
                        st.divider()
                        
                        # Hiển thị Top 10 sản phẩm bán chạy bằng biểu đồ
                        st.subheader("🔝 Top 10 sản phẩm bán chạy nhất")
                        top_sales = df_pivot.sort_values('Tổng Cả Năm', ascending=False).head(10)
                        
                        # Vẽ biểu đồ cột trực quan
                        st.bar_chart(top_sales.set_index('ProductName')['Tổng Cả Năm'], color="#e67e22") # Màu cam nhạc cụ
                        
                    else:
                        st.warning(f"Chưa có dữ liệu bán hàng cho năm {year_to_check}")
                        
                except Exception as e:
                    st.error(f"Lỗi khi truy vấn dữ liệu thống kê: {e}")
            
            with sub_tab2:
                st.subheader("📊 Báo cáo doanh thu theo năm")
    
                try:
                    conn = get_db_connection()
                    # Truy vấn tính tổng doanh thu theo từng năm
                    # Giả sử bảng Orders của bạn có cột OrderDate và TotalAmount
                    query = """
                        SELECT 
                            YEAR(OrderDate) as [Năm], 
                            SUM(TotalAmount) as [Doanh Thu]
                        FROM Orders
                        GROUP BY YEAR(OrderDate)
                        ORDER BY YEAR(OrderDate) ASC
                    """
                    
                    df_revenue = pd.read_sql(query, conn)
                    conn.close()

                    if not df_revenue.empty:
                        # Chia cột để hiển thị: bên trái là bảng số liệu, bên phải là biểu đồ
                        col_table, col_chart = st.columns([1, 2])
                        
                        with col_table:
                            st.write("### Chi tiết số liệu")
                            # Định dạng hiển thị tiền tệ VNĐ
                            df_display = df_revenue.copy()
                            df_display["Doanh Thu"] = df_display["Doanh Thu"].apply(lambda x: "{:,.0f} VNĐ".format(x))
                            st.table(df_display) # Dùng st.table để cố định bảng không cho cuộn
                        
                        with col_chart:
                            st.write("### Biểu đồ tăng trưởng")
                            # Vẽ biểu đồ cột
                            st.bar_chart(data=df_revenue.set_index("Năm"), use_container_width=True)
                            
                        # Thêm một chỉ số KPI (Metric) cho nổi bật
                        total_all_time = df_revenue["Doanh Thu"].sum()
                        st.metric(label="Tổng doanh thu mọi thời đại", value="{:,.0f} VNĐ".format(total_all_time))
                        
                    else:
                        st.warning("Chưa có dữ liệu đơn hàng để thống kê.")
            
                except Exception as e:
                    st.error(f"Lỗi truy vấn doanh thu: {e}")


        with tab_product:
            st.subheader("🎸 Quản Lý Danh Mục Nhạc Cụ")

            # --- 1. THANH TÌM KIẾM NÂNG CAO (DÀN HÀNG NGANG) ---
            col_search, col_warranty, col_status = st.columns([2, 1, 1])
            
            with col_search:
                search_query = st.text_input("🔍 Tìm kiếm tên hoặc Model", placeholder="Nhập nội dung cần tìm...")
            with col_warranty:
                warranty_search = st.number_input("🛡️ Bảo hành từ (tháng)", min_value=0, value=0, step=6)
            with col_status:
                status_filter = st.selectbox("📌 Trạng thái", ["Tất cả", 'Available', 'Out of Stock', 'Discontinued'])

            # --- 2. TRUY VẤN DỮ LIỆU ---
            try:
                conn = get_db_connection()
                query = "SELECT * FROM Products WHERE 1=1"
                params = []
                
                if search_query:
                    query += " AND (ProductName LIKE ? OR Model LIKE ?)"
                    params.extend([f"%{search_query}%", f"%{search_query}%"])
                if warranty_search > 0:
                    query += " AND WarrantyMonths >= ?"
                    params.append(warranty_search)
                if status_filter != "Tất cả":
                    query += " AND Status = ?"
                    params.append(status_filter)
                    
                df_products = pd.read_sql(query, conn, params=params)
                
                # Hiển thị bảng chính (Bỏ cột CreatedAt và Description cho gọn mắt)
                st.dataframe(
                    df_products.drop(columns=['CreatedAt', 'Description'], errors='ignore'),
                    use_container_width=True,
                    hide_index=True
                )

                st.divider()

                # --- 3. KHU VỰC THÊM, SỬA, XÓA ---
                tab_add, tab_edit_delete = st.tabs(["➕ Thêm sản phẩm mới", "🛠️ Chỉnh sửa & Xóa"])

                # --- TAB THÊM MỚI ---
                with tab_add:
                    with st.form("add_new_product"):
                        c1, c2 = st.columns(2)
                        with c1:
                            a_name = st.text_input("Tên sản phẩm*")
                            a_sku = st.text_input("Mã SKU")
                            a_model = st.text_input("Model")
                            a_cat = st.number_input("CategoryID (FK)", min_value=1, step=1)
                            a_sup = st.number_input("SupplierID (FK)", min_value=1, step=1)
                            a_brand = st.number_input("BrandID (FK)", min_value=1, step=1)
                        with c2:
                            a_origin = st.text_input("Xuất xứ")
                            a_color = st.text_input("Màu sắc")
                            a_pur = st.number_input("Giá nhập", min_value=0.0)
                            a_sale = st.number_input("Giá bán", min_value=0.0)
                            a_war = st.number_input("Bảo hành (tháng)", min_value=0, value=12)
                            a_status = st.selectbox("Trạng thái", ['Available', 'Out of Stock', 'Discontinued'], key="add_status")
                        
                        a_img = st.text_input("Link hình ảnh (ImageURL)")
                        a_desc = st.text_area("Mô tả sản phẩm")
                        
                        if st.form_submit_button("Lưu sản phẩm mới", use_container_width=True):
                            cursor = conn.cursor()
                            sql_insert = """
                                INSERT INTO Products (SKU, ProductName, Model, CategoryID, SupplierID, BrandID, 
                                Origin, Color, PurchasePrice, SalePrice, ImageURL, WarrantyMonths, Description, Status)
                                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                            """
                            cursor.execute(sql_insert, (a_sku, a_name, a_model, a_cat, a_sup, a_brand, 
                                                        a_origin, a_color, a_pur, a_sale, a_img, a_war, a_desc, a_status))
                            conn.commit()
                            st.success("✨ Đã thêm sản phẩm thành công!")
                            st.rerun()

                # --- TAB SỬA & XÓA ---
                with tab_edit_delete:
                    col_sel, col_btn = st.columns([3, 1])
                    with col_sel:
                        edit_id = st.number_input("🔢 Nhập ProductID cần xử lý", min_value=1, step=1)
                    with col_btn:
                        st.write("##") # Khoảng trống căn đều
                        load_btn = st.button("🔍 Lấy dữ liệu cũ", use_container_width=True)

                    if load_btn:
                        cursor = conn.cursor()
                        cursor.execute("SELECT * FROM Products WHERE ProductID = ?", (edit_id,))
                        row = cursor.fetchone()
                        if row:
                            st.session_state['old_data'] = row
                        else:
                            st.error("❌ Không tìm thấy ID này!")

                    if 'old_data' in st.session_state:
                        old = st.session_state['old_data']
                        with st.form("edit_product_form"):
                            st.info(f"Đang hiệu chỉnh: {old[2]} (ID: {old[0]})")
                            
                            e1, e2 = st.columns(2)
                            with e1:
                                u_name = st.text_input("Tên sản phẩm", value=old[2])
                                u_sku = st.text_input("SKU", value=old[1] or "")
                                u_model = st.text_input("Model", value=old[3] or "")
                                u_cat = st.number_input("CategoryID", value=int(old[4] or 0))
                                u_origin = st.text_input("Xuất xứ", value=old[7] or "")
                                u_war = st.number_input("Bảo hành (tháng)", value=int(old[12] or 12))
                            with e2:
                                u_pur = st.number_input("Giá nhập", value=float(old[9] or 0.0))
                                u_sale = st.number_input("Giá bán", value=float(old[10] or 0.0))
                                u_color = st.text_input("Màu sắc", value=old[8] or "")
                                u_img = st.text_input("ImageURL", value=old[11] or "")
                                u_status = st.selectbox("Trạng thái", ['Available', 'Out of Stock', 'Discontinued'], 
                                                    index=['Available', 'Out of Stock', 'Discontinued'].index(old[14]) if old[14] in ['Available', 'Out of Stock', 'Discontinued'] else 0)

                            u_desc = st.text_area("Mô tả", value=old[13] or "")
                            
                            btn_up, btn_del = st.columns(2)
                            if btn_up.form_submit_button("✅ Cập nhật thay đổi", use_container_width=True):
                                cursor = conn.cursor()
                                sql_up = """
                                    UPDATE Products SET SKU=?, ProductName=?, Model=?, CategoryID=?, Origin=?, 
                                    Color=?, PurchasePrice=?, SalePrice=?, ImageURL=?, WarrantyMonths=?, Description=?, Status=?
                                    WHERE ProductID=?
                                """
                                cursor.execute(sql_up, (u_sku, u_name, u_model, u_cat, u_origin, u_color, u_pur, u_sale, u_img, u_war, u_desc, u_status, edit_id))
                                conn.commit()
                                st.success("✨ Đã cập nhật!")
                                del st.session_state['old_data']
                                st.rerun()
                            
                            if btn_del.form_submit_button("🗑️ Xóa sản phẩm này", use_container_width=True, type="primary"):
                                cursor = conn.cursor()
                                cursor.execute("DELETE FROM Products WHERE ProductID = ?", (edit_id,))
                                conn.commit()
                                st.warning("⚠️ Đã xóa sản phẩm!")
                                del st.session_state['old_data']
                                st.rerun()

                conn.close()
            except Exception as e:
                st.error(f"Lỗi vận hành: {e}")

        with tab_staff:
            st.subheader("👥 Quản Lý Đội Ngũ Nhân Sự")

            # --- 1. THANH TÌM KIẾM & BỘ LỌC ---
            col_search_staff, col_pos_staff, col_status_staff = st.columns([2, 1, 1])
            
            with col_search_staff:
                search_staff = st.text_input("🔍 Tìm tên hoặc số điện thoại...", placeholder="Nhập nội dung cần tìm...")
            with col_pos_staff:
                pos_filter = st.selectbox("👔 Chức vụ", ["Tất cả", "Manager", "Sales", "Technician", "Accountant"])
            with col_status_staff:
                staff_status_filter = st.selectbox("📌 Trạng thái NV", ["Tất cả", "Active", "On Leave", "Resigned"])

            # --- 2. TRUY VẤN DỮ LIỆU ---
            try:
                conn = get_db_connection()
                staff_query = "SELECT EmployeeID, FullName, Position, Phone, Email, Address, Status, HireDate FROM Employees WHERE 1=1"
                staff_params = []
                
                if search_staff:
                    staff_query += " AND (FullName LIKE ? OR Phone LIKE ?)"
                    staff_params.extend([f"%{search_staff}%", f"%{search_staff}%"])
                if pos_filter != "Tất cả":
                    staff_query += " AND Position = ?"
                    staff_params.append(pos_filter)
                if staff_status_filter != "Tất cả":
                    staff_query += " AND Status = ?"
                    staff_params.append(staff_status_filter)
                    
                df_staff = pd.read_sql(staff_query, conn, params=staff_params)
                
                # Hiển thị danh sách nhân sự
                st.dataframe(
                    df_staff,
                    use_container_width=True,
                    hide_index=True
                )

                st.divider()

                # --- 3. KHU VỰC THAO TÁC (TAB) ---
                tab_add_s, tab_edit_s = st.tabs(["➕ Thêm nhân viên", "🛠️ Hiệu chỉnh & Xóa"])

                # --- TAB THÊM NHÂN VIÊN ---
                with tab_add_s:
                    with st.form("add_staff_form"):
                        s1, s2 = st.columns(2)
                        with s1:
                            s_name = st.text_input("Họ và tên*")
                            s_pos = st.selectbox("Chức vụ", ["Manager", "Sales", "Technician", "Accountant", "Security"])
                            s_phone = st.text_input("Số điện thoại")
                        with s2:
                            s_email = st.text_input("Email")
                            s_address = st.text_input("Địa chỉ")
                            s_status = st.selectbox("Trạng thái", ["Active", "On Leave"])
                        
                        if st.form_submit_button("Thêm nhân viên mới", use_container_width=True):
                            cursor = conn.cursor()
                            cursor.execute("""
                                INSERT INTO Employees (FullName, Position, Phone, Email, Address, Status, HireDate)
                                VALUES (?, ?, ?, ?, ?, ?, GETDATE())""", 
                                (s_name, s_pos, s_phone, s_email, s_address, s_status))
                            conn.commit()
                            st.success("✨ Đã thêm nhân viên vào hệ thống!")
                            st.rerun()

                # --- TAB SỬA & XÓA NHÂN VIÊN ---
                with tab_edit_s:
                    sel_s1, sel_s2 = st.columns([3, 1])
                    with sel_s1:
                        edit_staff_id = st.number_input("🔢 Nhập EmployeeID cần xử lý", min_value=1, step=1)
                    with sel_s2:
                        st.write("##")
                        load_staff = st.button("🔍 Lấy thông tin", use_container_width=True)

                    if load_staff:
                        cursor = conn.cursor()
                        cursor.execute("SELECT * FROM Employees WHERE EmployeeID = ?", (edit_staff_id,))
                        s_row = cursor.fetchone()
                        if s_row:
                            st.session_state['old_staff'] = s_row
                        else:
                            st.error("❌ Không tìm thấy nhân viên!")

                    if 'old_staff' in st.session_state:
                        old_s = st.session_state['old_staff']
                        with st.form("edit_staff_detail"):
                            st.info(f"Đang chỉnh sửa: {old_s[1]} (ID: {old_s[0]})")
                            es1, es2 = st.columns(2)
                            with es1:
                                u_sname = st.text_input("Họ tên", value=old_s[1])
                                u_spos = st.text_input("Chức vụ", value=old_s[2])
                                u_sphone = st.text_input("Số điện thoại", value=old_s[3])
                            with es2:
                                u_semail = st.text_input("Email", value=old_s[4])
                                u_saddr = st.text_input("Địa chỉ", value=old_s[5])
                                u_sstat = st.selectbox("Trạng thái", ["Active", "On Leave", "Resigned"], 
                                                    index=0 if old_s[6] == 'Active' else 1)

                            up_btn, del_btn = st.columns(2)
                            if up_btn.form_submit_button("✅ Cập nhật hồ sơ", use_container_width=True):
                                cursor = conn.cursor()
                                cursor.execute("""
                                    UPDATE Employees SET FullName=?, Position=?, Phone=?, Email=?, Address=?, Status=?
                                    WHERE EmployeeID=?""", (u_sname, u_spos, u_sphone, u_semail, u_saddr, u_sstat, edit_staff_id))
                                conn.commit()
                                st.success("✨ Hồ sơ nhân viên đã được cập nhật!")
                                del st.session_state['old_staff']
                                st.rerun()

                            if del_btn.form_submit_button("🗑️ Xóa nhân viên", use_container_width=True, type="primary"):
                                cursor = conn.cursor()
                                cursor.execute("DELETE FROM Employees WHERE EmployeeID = ?", (edit_staff_id,))
                                conn.commit()
                                st.warning("⚠️ Đã xóa nhân viên khỏi hệ thống!")
                                del st.session_state['old_staff']
                                st.rerun()

                conn.close()
            except Exception as e:
                st.error(f"Lỗi truy xuất nhân sự: {e}")

        with tab_inventory:
            st.subheader("🏢 Quản Lý Hệ Thống Kho Hàng")

            # --- 1. TÌM KIẾM & LỌC KHO ---
            col_wh_1, col_wh_2 = st.columns([2, 1])
            with col_wh_1:
                search_wh = st.text_input("🔍 Tìm tên kho hoặc địa chỉ...", placeholder="Nhập nội dung cần tìm...")
            with col_wh_2:
                status_wh_filter = st.selectbox("📌 Trạng thái kho", ["Tất cả", "Active", "Closed", "Maintenance"])

            # --- 2. TRUY VẤN DỮ LIỆU WAREHOUSES ---
            try:
                conn = get_db_connection()
                wh_query = "SELECT * FROM Warehouses WHERE 1=1"
                wh_params = []

                if search_wh:
                    wh_query += " AND (WarehouseName LIKE ? OR Address LIKE ?)"
                    wh_params.extend([f"%{search_wh}%", f"%{search_wh}%"])
                
                if status_wh_filter != "Tất cả":
                    wh_query += " AND Status = ?"
                    wh_params.append(status_wh_filter)

                df_warehouses = pd.read_sql(wh_query, conn, params=wh_params)
                st.dataframe(df_warehouses, use_container_width=True, hide_index=True)

                st.divider()

                # --- 3. THAO TÁC: THÊM / SỬA / XÓA ---
                tab_wh_add, tab_wh_edit = st.tabs(["➕ Thêm kho mới", "🛠️ Hiệu chỉnh kho"])

                # --- THÊM KHO MỚI ---
                with tab_wh_add:
                    with st.form("add_warehouse_form"):
                        wa_name = st.text_input("Tên kho hàng*")
                        wa_addr = st.text_area("Địa chỉ chi tiết")
                        col_wa1, col_wa2 = st.columns(2)
                        wa_manager = col_wa1.number_input("ManagerID (Mã người quản lý)", min_value=1, step=1)
                        wa_status = col_wa2.selectbox("Trạng thái ban đầu", ["Active", "Maintenance"])
                        
                        if st.form_submit_button("Xác nhận tạo kho", use_container_width=True):
                            cursor = conn.cursor()
                            cursor.execute("""
                                INSERT INTO Warehouses (WarehouseName, Address, ManagerID, Status)
                                VALUES (?, ?, ?, ?)""", (wa_name, wa_addr, wa_manager, wa_status))
                            conn.commit()
                            st.success(f"✨ Đã mở kho: {wa_name}")
                            st.rerun()

                # --- SỬA & XÓA KHO ---
                with tab_wh_edit:
                    col_sel_wh, col_btn_wh = st.columns([3, 1])
                    with col_sel_wh:
                        edit_wh_id = st.number_input("🔢 Nhập WarehouseID cần sửa", min_value=1, step=1)
                    with col_btn_wh:
                        st.write("##")
                        load_wh = st.button("🔍 Lấy thông tin kho", use_container_width=True)

                    if load_wh:
                        cursor = conn.cursor()
                        cursor.execute("SELECT * FROM Warehouses WHERE WarehouseID = ?", (edit_wh_id,))
                        wh_row = cursor.fetchone()
                        if wh_row:
                            st.session_state['old_wh'] = wh_row
                        else:
                            st.error("❌ Không tìm thấy kho!")

                    if 'old_wh' in st.session_state:
                        old_w = st.session_state['old_wh']
                        with st.form("edit_wh_form"):
                            st.info(f"Đang chỉnh sửa kho: {old_w[1]} (ID: {old_w[0]})")
                            
                            ew_name = st.text_input("Tên kho hàng", value=old_w[1])
                            ew_addr = st.text_area("Địa chỉ", value=old_w[2] or "")
                            
                            ec1, ec2 = st.columns(2)
                            ew_manager = ec1.number_input("ManagerID", value=int(old_w[3] or 1))
                            ew_status = ec2.selectbox("Trạng thái", ["Active", "Closed", "Maintenance"], 
                                                    index=["Active", "Closed", "Maintenance"].index(old_w[4]) if old_w[4] in ["Active", "Closed", "Maintenance"] else 0)

                            up_wh_btn, del_wh_btn = st.columns(2)
                            if up_wh_btn.form_submit_button("✅ Lưu thay đổi", use_container_width=True):
                                cursor = conn.cursor()
                                cursor.execute("""
                                    UPDATE Warehouses SET WarehouseName=?, Address=?, ManagerID=?, Status=?
                                    WHERE WarehouseID=?""", (ew_name, ew_addr, ew_manager, ew_status, edit_wh_id))
                                conn.commit()
                                st.success("✨ Thông tin kho đã được cập nhật!")
                                del st.session_state['old_wh']
                                st.rerun()

                            if del_wh_btn.form_submit_button("🗑️ Xóa kho hàng", use_container_width=True, type="primary"):
                                # Lưu ý: Cần kiểm tra xem kho có đang chứa hàng không trước khi xóa thực tế
                                cursor = conn.cursor()
                                cursor.execute("DELETE FROM Warehouses WHERE WarehouseID = ?", (edit_wh_id,))
                                conn.commit()
                                st.warning("⚠️ Đã xóa kho khỏi hệ thống!")
                                del st.session_state['old_wh']
                                st.rerun()

                conn.close()
            except Exception as e:
                st.error(f"Lỗi quản lý kho: {e}")

        with tab_customer:
            st.subheader("👥 Quản Lý Khách Hàng Thân Thiết")

            # --- 1. THANH TÌM KIẾM & LỌC ---
            c_col1, c_col2, c_col3 = st.columns([2, 1, 1])
            with c_col1:
                search_cus = st.text_input("🔍 Tìm tên, SĐT hoặc Email khách hàng...", placeholder="Nhập nội dung...")
            with c_col2:
                type_filter = st.selectbox("💎 Loại khách hàng", ["Tất cả", "VIP", "Member", "New"])
            with c_col3:
                gender_filter = st.selectbox("🚻 Giới tính", ["Tất cả", "Nam", "Nữ", "Khác"])

            # --- 2. TRUY VẤN DỮ LIỆU CUSTOMERS ---
            try:
                conn = get_db_connection()
                cus_query = "SELECT * FROM Customers WHERE 1=1"
                cus_params = []

                if search_cus:
                    cus_query += " AND (CustomerName LIKE ? OR Phone LIKE ? OR Email LIKE ?)"
                    cus_params.extend([f"%{search_cus}%", f"%{search_cus}%", f"%{search_cus}%"])
                
                if type_filter != "Tất cả":
                    cus_query += " AND CustomerType = ?"
                    cus_params.append(type_filter)
                    
                if gender_filter != "Tất cả":
                    cus_query += " AND Gender = ?"
                    cus_params.append(gender_filter)

                df_customers = pd.read_sql(cus_query, conn, params=cus_params)
                
                # Hiển thị bảng dữ liệu (Ẩn CreatedAt cho gọn)
                st.dataframe(
                    df_customers.drop(columns=['CreatedAt'], errors='ignore'),
                    use_container_width=True,
                    hide_index=True
                )

                st.divider()

                # --- 3. THAO TÁC: THÊM / SỬA / XÓA ---
                tab_c_add, tab_c_edit = st.tabs(["➕ Đăng ký khách hàng", "🛠️ Hiệu chỉnh thông tin"])

                # --- THÊM KHÁCH HÀNG MỚI ---
                with tab_c_add:
                    with st.form("add_customer_form"):
                        ca1, ca2 = st.columns(2)
                        with ca1:
                            cn_name = st.text_input("Họ và tên khách hàng*")
                            cn_gender = st.selectbox("Giới tính", ["Nam", "Nữ", "Khác"])
                            cn_dob = st.date_input("Ngày sinh", value=None)
                            cn_phone = st.text_input("Số điện thoại")
                        with ca2:
                            cn_email = st.text_input("Email")
                            cn_addr = st.text_area("Địa chỉ liên lạc")
                            cn_type = st.selectbox("Phân loại", ["New", "Member", "VIP"])
                            cn_points = st.number_input("Điểm tích lũy ban đầu", min_value=0, step=10)
                        
                        if st.form_submit_button("Xác nhận đăng ký", use_container_width=True):
                            cursor = conn.cursor()
                            cursor.execute("""
                                INSERT INTO Customers (CustomerName, Gender, DateOfBirth, Phone, Email, Address, CustomerType, LoyaltyPoints, CreatedAt)
                                VALUES (?, ?, ?, ?, ?, ?, ?, ?, GETDATE())""", 
                                (cn_name, cn_gender, cn_dob, cn_phone, cn_email, cn_addr, cn_type, cn_points))
                            conn.commit()
                            st.success(f"✨ Chào mừng khách hàng mới: {cn_name}")
                            st.rerun()

                # --- SỬA & XÓA KHÁCH HÀNG ---
                with tab_c_edit:
                    cs_col, cs_btn = st.columns([3, 1])
                    with cs_col:
                        edit_cus_id = st.number_input("🔢 Nhập CustomerID cần xử lý", min_value=1, step=1)
                    with cs_btn:
                        st.write("##")
                        load_cus = st.button("🔍 Lấy hồ sơ khách", use_container_width=True)

                    if load_cus:
                        cursor = conn.cursor()
                        cursor.execute("SELECT * FROM Customers WHERE CustomerID = ?", (edit_cus_id,))
                        c_row = cursor.fetchone()
                        if c_row:
                            st.session_state['old_cus'] = c_row
                        else:
                            st.error("❌ Không tìm thấy mã khách hàng này!")

                    if 'old_cus' in st.session_state:
                        old_c = st.session_state['old_cus']
                        with st.form("edit_customer_form"):
                            st.info(f"Đang hiệu chỉnh hồ sơ ID: {old_c[0]}")
                            
                            ec1, ec2 = st.columns(2)
                            with ec1:
                                un_name = st.text_input("Họ tên", value=old_c[1])
                                un_gender = st.selectbox("Giới tính", ["Nam", "Nữ", "Khác"], 
                                                    index=["Nam", "Nữ", "Khác"].index(old_c[2]) if old_c[2] in ["Nam", "Nữ", "Khác"] else 0)
                                un_dob = st.date_input("Ngày sinh", value=pd.to_datetime(old_c[3]) if old_c[3] else None)
                                un_phone = st.text_input("Số điện thoại", value=old_c[4] or "")
                            with ec2:
                                un_email = st.text_input("Email", value=old_c[5] or "")
                                un_addr = st.text_area("Địa chỉ", value=old_c[6] or "")
                                un_type = st.selectbox("Loại khách", ["New", "Member", "VIP"], 
                                                    index=["New", "Member", "VIP"].index(old_c[7]) if old_c[7] in ["New", "Member", "VIP"] else 0)
                                un_points = st.number_input("Điểm tích lũy", value=int(old_c[8] or 0))

                            up_c_btn, del_c_btn = st.columns(2)
                            if up_c_btn.form_submit_button("✅ Cập nhật hồ sơ", use_container_width=True):
                                cursor = conn.cursor()
                                cursor.execute("""
                                    UPDATE Customers SET CustomerName=?, Gender=?, DateOfBirth=?, Phone=?, 
                                    Email=?, Address=?, CustomerType=?, LoyaltyPoints=?
                                    WHERE CustomerID=?""", (un_name, un_gender, un_dob, un_phone, un_email, un_addr, un_type, un_points, edit_cus_id))
                                conn.commit()
                                st.success("✨ Hồ sơ khách hàng đã được cập nhật!")
                                del st.session_state['old_cus']
                                st.rerun()

                            if del_c_btn.form_submit_button("🗑️ Xóa khách hàng", use_container_width=True, type="primary"):
                                cursor = conn.cursor()
                                cursor.execute("DELETE FROM Customers WHERE CustomerID = ?", (edit_cus_id,))
                                conn.commit()
                                st.warning("⚠️ Đã xóa thông tin khách hàng!")
                                del st.session_state['old_cus']
                                st.rerun()

                conn.close()
            except Exception as e:
                st.error(f"Lỗi quản lý khách hàng: {e}")

        with tab_order:
            st.subheader("🛒 Quản Lý Đơn Hàng & Giao Dịch")

            # --- 1. BỘ LỌC TÌM KIẾM ---
            o_col1, o_col2, o_col3 = st.columns([1, 1, 1])
            with o_col1:
                search_oid = st.text_input("🔍 Mã đơn hàng (OrderID)", placeholder="VD: 101...")
            with o_col2:
                status_order_filter = st.selectbox("📌 Trạng thái đơn", ["Tất cả", "Pending", "Completed", "Cancelled"])
            with o_col3:
                payment_filter = st.selectbox("💳 Thanh toán", ["Tất cả", "Cash", "Banking", "Credit Card"])

            # --- 2. TRUY VẤN DỮ LIỆU ORDERS ---
            try:
                conn = get_db_connection()
                # Join thêm bảng Customers và Employees để hiện tên thay vì ID đơn thuần
                order_query = """
                    SELECT o.OrderID, c.CustomerName, e.FullName as StaffName, 
                        o.OrderDate, o.PaymentMethod, o.TotalAmount, o.DiscountAmount, 
                        o.VAT, o.Status, o.Note
                    FROM Orders o
                    LEFT JOIN Customers c ON o.CustomerID = c.CustomerID
                    LEFT JOIN Employees e ON o.EmployeeID = e.EmployeeID
                    WHERE 1=1
                """
                order_params = []

                if search_oid:
                    order_query += " AND o.OrderID = ?"
                    order_params.append(search_oid)
                if status_order_filter != "Tất cả":
                    order_query += " AND o.Status = ?"
                    order_params.append(status_order_filter)
                if payment_filter != "Tất cả":
                    order_query += " AND o.PaymentMethod = ?"
                    order_params.append(payment_filter)

                df_orders = pd.read_sql(order_query, conn, params=order_params)
                
                # Hiển thị bảng đơn hàng chính
                st.dataframe(df_orders, use_container_width=True, hide_index=True)

                st.divider()

                # --- 3. THAO TÁC: XỬ LÝ ĐƠN HÀNG ---
                tab_o_detail, tab_o_update = st.tabs(["🔍 Chi tiết đơn hàng", "📝 Cập nhật trạng thái"])

                # --- XEM CHI TIẾT ĐƠN HÀNG (OrderItems) ---
                with tab_o_detail:
                    view_oid = st.number_input("Nhập OrderID để xem chi tiết sản phẩm", min_value=1, step=1, key="view_oid")
                    if st.button("Xem chi tiết", use_container_width=True):
                        item_query = """
                            SELECT p.ProductName, p.Model, oi.Quantity, oi.UnitPrice, (oi.Quantity * oi.UnitPrice) as SubTotal
                            FROM OrderItems oi
                            JOIN Products p ON oi.ProductID = p.ProductID
                            WHERE oi.OrderID = ?
                        """
                        df_items = pd.read_sql(item_query, conn, params=[view_oid])
                        if not df_items.empty:
                            st.table(df_items)
                        else:
                            st.warning("Không tìm thấy sản phẩm nào trong đơn hàng này.")

                # --- CẬP NHẬT TRẠNG THÁI & GHI CHÚ ---
                with tab_o_update:
                    with st.form("update_order_form"):
                        u_oid = st.number_input("OrderID cần cập nhật", min_value=1, step=1)
                        col_u1, col_u2 = st.columns(2)
                        u_status = col_u1.selectbox("Thay đổi trạng thái", ["Pending", "Completed", "Cancelled"])
                        u_payment = col_u2.selectbox("Phương thức thanh toán", ["Cash", "Banking", "Credit Card"])
                        u_note = st.text_area("Ghi chú mới (Note)")
                        
                        if st.form_submit_button("Lưu cập nhật", use_container_width=True):
                            cursor = conn.cursor()
                            cursor.execute("""
                                UPDATE Orders 
                                SET Status = ?, PaymentMethod = ?, Note = ? 
                                WHERE OrderID = ?""", (u_status, u_payment, u_note, u_oid))
                            conn.commit()
                            st.success(f"✨ Đơn hàng {u_oid} đã được cập nhật!")
                            st.rerun()

                conn.close()
            except Exception as e:
                st.error(f"Lỗi quản lý đơn hàng: {e}")

        with tab_log:
            st.subheader("📑 Nhật Ký Hệ Thống (Chỉ xem)")
            st.info("Chế độ lưu trữ vĩnh viễn: Dữ liệu nhật ký không thể thay đổi hoặc xóa từ giao diện này.")

            # --- 1. BỘ LỌC TRA CỨU ---
            l_col1, l_col2, l_col3 = st.columns([1, 1, 1])
            with l_col1:
                log_module = st.selectbox("🖥️ Module hệ thống", ["Tất cả", "Catalog", "Inventory", "Order Management", "Order Detail", "HR Management", "CRM"])
            with l_col2:
                log_type = st.selectbox("🛠️ Loại tác động", ["Tất cả", "INSERT", "UPDATE", "DELETE"])
            with l_col3:
                log_user = st.text_input("👤 Người thực hiện", placeholder="Tìm theo tên...")

            # --- 2. TRUY VẤN DỮ LIỆU ---
            try:
                conn = get_db_connection()
                # Chỉ lấy các cột cần thiết để hiển thị, sắp xếp mới nhất lên đầu
                log_query = "SELECT LogID, ModuleName, TableName, OperationType, RecordID, ChangedBy, ChangedAt, Note, IPAddress, OldValues, NewValues FROM Audit_Log WHERE 1=1"
                log_params = []

                if log_module != "Tất cả":
                    log_query += " AND ModuleName = ?"
                    log_params.append(log_module)
                if log_type != "Tất cả":
                    log_query += " AND OperationType = ?"
                    log_params.append(log_type)
                if log_user:
                    log_query += " AND ChangedBy LIKE ?"
                    log_params.append(f"%{log_user}%")

                log_query += " ORDER BY ChangedAt DESC"
                
                df_logs = pd.read_sql(log_query, conn, params=log_params)

                # Hiển thị bảng danh sách (Chế độ xem nhanh)
                st.dataframe(
                    df_logs.drop(columns=['OldValues', 'NewValues']), # Ẩn 2 cột dữ liệu thô cho đỡ rối
                    use_container_width=True,
                    hide_index=True,
                    column_config={
                        "LogID": "Mã",
                        "ChangedAt": st.column_config.DatetimeColumn("Thời điểm", format="DD/MM/YY HH:mm"),
                        "OperationType": "Thao tác",
                        "ChangedBy": "Tài khoản",
                        "IPAddress": "Địa chỉ IP"
                    }
                )

                st.divider()

                # --- 3. ĐỐI SOÁT CHI TIẾT ---
                st.markdown("### 🔍 Chi tiết nội dung thay đổi")
                selected_log_id = st.number_input("Nhập LogID để xem dữ liệu cũ/mới", min_value=1, step=1)

                if selected_log_id:
                    # Tìm dòng log tương ứng trong dataframe đã tải
                    log_detail = df_logs[df_logs['LogID'] == selected_log_id]
                    
                    if not log_detail.empty:
                        # Hiển thị thông tin bổ sung
                        st.write(f"📌 **Ghi chú:** {log_detail['Note'].values[0] or 'Trống'}")
                        
                        d1, d2 = st.columns(2)
                        with d1:
                            st.markdown("🔴 **Dữ liệu TRƯỚC (Old)**")
                            st.code(log_detail['OldValues'].values[0] or "N/A", language="json")
                        with d2:
                            st.markdown("🟢 **Dữ liệu SAU (New)**")
                            st.code(log_detail['NewValues'].values[0] or "N/A", language="json")
                    else:
                        st.warning("Không tìm thấy LogID này trong kết quả lọc hiện tại.")

                conn.close()
            except Exception as e:
                st.error(f"Lỗi hệ thống: {e}")
    #! 2. Kế toán trưởng
    elif user_info['role'] == "Kế toán trưởng":
        st.header("🏢 Khu vực Quản lý Tài chính & Kế toán")
        tab_salary, tab_invoice = st.tabs(["💰 Quản lý Lương", "🧾 Hệ thống Hóa đơn"])

        # --- TAB 1: QUẢN LÝ LƯƠNG ---
        with tab_salary:
            st.subheader("Điều chỉnh lương & Phúc lợi nhân viên")
            try:
                conn = get_db_connection()
                # Hiển thị danh sách nhân sự và lương hiện tại
                # Giả sử bảng Employees có cột BasicSalary (nếu chưa có bạn có thể thay bằng bảng Salaries)
                salary_query = "SELECT EmployeeID, FullName, Position, Phone, Status FROM Employees"
                df_sal = pd.read_sql(salary_query, conn)
                
                st.dataframe(df_sal, use_container_width=True, hide_index=True)
                
                st.divider()
                st.write("#### 📝 Cập nhật mức lương mới")
                with st.form("update_salary_form"):
                    col_s1, col_s2 = st.columns(2)
                    s_eid = col_s1.number_input("Nhập mã EmployeeID", min_value=1, step=1)
                    s_new_val = col_s2.number_input("Mức lương mới (VNĐ)", min_value=0, step=500000)
                    s_note = st.text_input("Lý do điều chỉnh (Ghi chú)")

                    if st.form_submit_button("Xác nhận cập nhật lương", use_container_width=True):
                        cursor = conn.cursor()
                        # Cập nhật lương và ghi lại nhật ký (Audit_Log sẽ tự nhảy nếu có Trigger)
                        # Giả sử bạn cập nhật vào một bảng Salary_History hoặc cột trong Employees
                        cursor.execute("""
                            UPDATE Employees SET Note = ? WHERE EmployeeID = ?
                        """, (f"Lương mới: {s_new_val} - {s_note}", s_eid))
                        conn.commit()
                        st.success(f"✅ Đã cập nhật thông tin lương cho nhân viên ID: {s_eid}")
                        st.rerun()
                conn.close()
            except Exception as e:
                st.error(f"Lỗi truy cập dữ liệu lương: {e}")

        # --- TAB 2: HÓA ĐƠN ---
        with tab_invoice:
            st.subheader("Danh sách hóa đơn bán hàng")
            try:
                conn = get_db_connection()
                # Truy vấn dữ liệu từ bảng Orders theo cấu trúc image_0d22bb.png
                invoice_query = """
                    SELECT o.OrderID, c.CustomerName, o.OrderDate, o.PaymentMethod, 
                        o.TotalAmount, o.DiscountAmount, o.VAT, o.Status
                    FROM Orders o
                    LEFT JOIN Customers c ON o.CustomerID = c.CustomerID
                    ORDER BY o.OrderDate DESC
                """
                df_inv = pd.read_sql(invoice_query, conn)
                
                # Hiển thị bộ lọc doanh thu nhanh
                total_rev = df_inv[df_inv['Status'] == 'Completed']['TotalAmount'].sum()
                total_vat = df_inv[df_inv['Status'] == 'Completed']['VAT'].sum()
                
                m1, m2 = st.columns(2)
                m1.metric("Tổng doanh thu (Hoàn tất)", f"{total_rev:,.0f} VNĐ")
                m2.metric("Tổng thuế VAT đã thu", f"{total_vat:,.0f} VNĐ")

                st.dataframe(df_inv, use_container_width=True, hide_index=True)
                
                # Chức năng xuất hóa đơn chi tiết (Chỉ xem)
                st.divider()
                view_inv_id = st.number_input("Nhập OrderID để xem chi tiết chứng từ", min_value=1, step=1, key="acc_view_inv")
                if st.button("Trích xuất dữ liệu hóa đơn"):
                    # Hiển thị các mặt hàng trong đơn từ bảng OrderItems
                    items_query = """
                        SELECT p.ProductName, oi.Quantity, oi.UnitPrice, (oi.Quantity * oi.UnitPrice) as SubTotal
                        FROM OrderItems oi
                        JOIN Products p ON oi.ProductID = p.ProductID
                        WHERE oi.OrderID = ?
                    """
                    df_items = pd.read_sql(items_query, conn, params=[view_inv_id])
                    if not df_items.empty:
                        st.table(df_items)
                    else:
                        st.warning("Không tìm thấy dữ liệu cho hóa đơn này.")
                conn.close()
            except Exception as e:
                st.error(f"Lỗi truy xuất hóa đơn: {e}")
            

    #! 3. TRƯỞNG PHÒNG KINH DOANH
    elif user_info['role'] == "Trưởng phòng KD":
        st.header("📈 Hệ Thống Quản Lý Kinh Doanh")
        tab_orders, tab_customers, tab_promotions, tab_sales_report = st.tabs([
            "📄 Đơn hàng", "🤝 Khách hàng", "🎁 Khuyến mãi", "📊 Báo cáo doanh số"
        ])

        with tab_orders:
            st.subheader("Danh sách đơn hàng mới nhất")
            try:
                conn = get_db_connection()
                query = """
                    SELECT o.OrderID, c.CustomerName, e.FullName as Seller, o.OrderDate, o.TotalAmount, o.Status 
                    FROM Orders o
                    JOIN Customers c ON o.CustomerID = c.CustomerID
                    JOIN Employees e ON o.EmployeeID = e.EmployeeID
                    ORDER BY o.OrderDate DESC
                """
                df_orders = pd.read_sql(query, conn)
                st.dataframe(df_orders, use_container_width=True)
                conn.close()
            except Exception as e:
                st.error(f"Lỗi: {e}")

        with tab_customers:
            st.subheader("🤝 Quản lý thông tin khách hàng")
            
            # Thanh tìm kiếm khách hàng
            search_cus = st.text_input("Tìm kiếm theo tên hoặc số điện thoại khách hàng", key="search_cus")
            
            try:
                conn = get_db_connection()
                query_cus = "SELECT CustomerID, CustomerName, Phone, Email, Address, CustomerType, LoyaltyPoints FROM Customers"
                
                if search_cus:
                    query_cus += f" WHERE CustomerName LIKE N'%{search_cus}%' OR Phone LIKE '%{search_cus}%'"
                
                df_customers = pd.read_sql(query_cus, conn)
                
                if not df_customers.empty:
                    st.dataframe(df_customers, use_container_width=True, hide_index=True)
                    st.info(f"Tìm thấy {len(df_customers)} khách hàng.")
                else:
                    st.warning("Không tìm thấy khách hàng nào phù hợp.")
                conn.close()
            except Exception as e:
                st.error(f"Lỗi truy xuất khách hàng: {e}")

        with tab_promotions:
            st.subheader("Chương trình khuyến mãi hiện tại")
            try:
                conn = get_db_connection()
                df_promo = pd.read_sql("SELECT * FROM Promotions", conn)
                st.table(df_promo)
                conn.close()
            except Exception as e:
                st.error(f"Lỗi: {e}")
        with tab_sales_report:
            st.subheader("📊 Báo cáo doanh số kinh doanh")
            
            try:
                conn = get_db_connection()
                # 1. Tính toán các chỉ số (Metrics)
                query_metrics = """
                    SELECT 
                        SUM(TotalAmount) as TotalRev, 
                        COUNT(OrderID) as TotalOrders,
                        AVG(TotalAmount) as AvgOrderValue
                    FROM Orders 
                    WHERE Status = N'Completed' OR Status = 'Active'
                """
                df_metrics = pd.read_sql(query_metrics, conn)
                
                col1, col2, col3 = st.columns(3)
                with col1:
                    st.metric("Tổng doanh thu", f"{df_metrics['TotalRev'][0]:,.0f} VNĐ")
                with col2:
                    st.metric("Số đơn hàng thành công", f"{df_metrics['TotalOrders'][0]} đơn")
                with col3:
                    st.metric("Giá trị đơn trung bình", f"{df_metrics['AvgOrderValue'][0]:,.0f} VNĐ")

                # 2. Vẽ biểu đồ doanh thu theo ngày
                st.write("---")
                st.write("#### Biểu đồ tăng trưởng doanh số")
                query_chart = """
                    SELECT CAST(OrderDate AS DATE) as Ngay, SUM(TotalAmount) as DoanhThu
                    FROM Orders
                    WHERE Status != N'Cancelled'
                    GROUP BY CAST(OrderDate AS DATE)
                    ORDER BY Ngay
                """
                df_chart = pd.read_sql(query_chart, conn)
                if not df_chart.empty:
                    # Chuyển cột Ngay sang kiểu datetime để vẽ biểu đồ
                    df_chart['Ngay'] = pd.to_datetime(df_chart['Ngay'])
                    st.line_chart(df_chart.set_index('Ngay'))
                else:
                    st.write("Chưa có dữ liệu biểu đồ.")

                # 3. Top sản phẩm bán chạy
                st.write("#### 🏆 Top 5 sản phẩm bán chạy nhất")
                query_top_p = """
                    SELECT TOP 5 p.ProductName, SUM(oi.Quantity) as SoLuongDaBan
                    FROM OrderItems oi
                    JOIN Products p ON oi.ProductID = p.ProductID
                    GROUP BY p.ProductName
                    ORDER BY SoLuongDaBan DESC
                """
                df_top_p = pd.read_sql(query_top_p, conn)
                st.table(df_top_p)

                conn.close()
            except Exception as e:
                st.error(f"Lỗi báo cáo: {e}")

                
    #! 4. QUẢN LÝ KHO TỔNG
    elif user_info['role'] == "Quản lý Kho tổng":
        st.header("🏗️ Quản Trị Kho Hàng & Nhập Cung")
        tab_warehouse, tab_purchase, tab_suppliers, tab_stock_report = st.tabs([
            "🏠 Kho hàng", "🚚 Nhập hàng", "🏢 Nhà cung cấp", "📦 Tồn kho tổng"
        ])

        with tab_warehouse:
            st.subheader("Danh sách các kho")
            try:
                conn = get_db_connection()
                df_wh = pd.read_sql("SELECT * FROM Warehouses", conn)
                st.dataframe(df_wh, use_container_width=True)
                conn.close()
            except Exception as e:
                st.error(f"Lỗi: {e}")

        with tab_purchase:
            st.subheader("🚚 Danh sách đơn nhập hàng")
            
            try:
                conn = get_db_connection()
                # Truy vấn lấy thông tin đơn nhập hàng kết hợp với Nhà cung cấp và Nhân viên
                query_po = """
                    SELECT 
                        po.PurchaseOrderID as [Mã Đơn], 
                        s.SupplierName as [Nhà Cung Cấp], 
                        e.FullName as [Người Nhập], 
                        po.OrderDate as [Ngày Đặt], 
                        po.TotalAmount as [Tổng Tiền], 
                        po.Status as [Trạng Thái]
                    FROM PurchaseOrders po
                    JOIN Suppliers s ON po.SupplierID = s.SupplierID
                    JOIN Employees e ON po.EmployeeID = e.EmployeeID
                    ORDER BY po.OrderDate DESC
                """
                df_po = pd.read_sql(query_po, conn)
                
                if not df_po.empty:
                    # Hiển thị bảng dữ liệu
                    st.dataframe(df_po, use_container_width=True, hide_index=True)
                    
                    # Thêm chức năng xem chi tiết đơn nhập khi chọn ID
                    st.divider()
                    po_id = st.number_input("Nhập Mã Đơn để xem chi tiết mặt hàng nhập", min_value=1, step=1)
                    if st.button("Xem chi tiết"):
                        query_details = """
                            SELECT p.ProductName, pd.Quantity, pd.UnitPrice, (pd.Quantity * pd.UnitPrice) as SubTotal
                            FROM PurchaseOrderDetails pd
                            JOIN Products p ON pd.ProductID = p.ProductID
                            WHERE pd.PurchaseOrderID = ?
                        """
                        df_details = pd.read_sql(query_details, conn, params=[po_id])
                        if not df_details.empty:
                            st.write(f"**Chi tiết đơn hàng #{po_id}:**")
                            st.table(df_details)
                        else:
                            st.warning("Không tìm thấy chi tiết cho mã đơn này.")
                else:
                    st.info("Hiện tại chưa có đơn nhập hàng nào trong hệ thống.")
                
                conn.close()
            except Exception as e:
                st.error(f"Lỗi truy xuất dữ liệu nhập hàng: {e}")

        with tab_suppliers:
            st.subheader("Danh sách nhà cung cấp nhạc cụ")
            try:
                conn = get_db_connection()
                df_sup = pd.read_sql("SELECT SupplierName, ContactPerson, Phone, Email, Status FROM Suppliers", conn)
                st.dataframe(df_sup, use_container_width=True)
                conn.close()
            except Exception as e:
                st.error(f"Lỗi: {e}")

        with tab_stock_report:
            st.subheader("📦 Thống kê tồn kho toàn hệ thống")
            try:
                conn = get_db_connection()
                # Thống kê tổng số lượng hàng theo từng kho
                query_stock = """
                    SELECT w.WarehouseName, SUM(i.QuantityInStock) as TotalItems, COUNT(i.ProductID) as UniqueProducts
                    FROM InventoryDetails i
                    JOIN Warehouses w ON i.WarehouseID = w.WarehouseID
                    GROUP BY w.WarehouseName
                """
                df_stock = pd.read_sql(query_stock, conn)
                
                if not df_stock.empty:
                    # Vẽ biểu đồ cột so sánh lượng hàng giữa các kho
                    st.bar_chart(df_stock.set_index('WarehouseName')['TotalItems'])
                    st.write("#### Chi tiết số lượng theo kho")
                    st.table(df_stock)
                
                conn.close()
            except Exception as e:
                st.error(f"Lỗi báo cáo kho: {e}")

    #! 5. NHÂN VIÊN KHO
    elif user_info['role'] == "Nhân viên Kho":
        st.header("📦 Nghiệp Vụ Kho Vận")
        tab_inventory, tab_update_stock = st.tabs(["🔍 Kiểm kê tồn kho", "📥 Cập nhật số lượng"])

        with tab_inventory:
            st.subheader("Kiểm tra hàng tồn thực tế")
            try:
                conn = get_db_connection()
                query = """
                    SELECT p.ProductName, w.WarehouseName, i.QuantityInStock, i.Location, i.LastUpdated
                    FROM InventoryDetails i
                    JOIN Products p ON i.ProductID = p.ProductID
                    JOIN Warehouses w ON i.WarehouseID = w.WarehouseID
                """
                df_inv = pd.read_sql(query, conn)
                st.dataframe(df_inv, use_container_width=True)
                conn.close()
            except Exception as e:
                st.error(f"Lỗi: {e}")

        with tab_update_stock:
            st.subheader("📝 Cập nhật số lượng tồn kho thực tế")
            
            # Tạo form để gom các input lại
            with st.form("quick_update_form"):
                col1, col2 = st.columns(2)
                
                with col1:
                    p_id = st.number_input("Nhập Mã Sản phẩm (ID)", min_value=1, step=1)
                    # Lấy danh sách kho để chọn
                    try:
                        conn = get_db_connection()
                        df_wh_list = pd.read_sql("SELECT WarehouseID, WarehouseName FROM Warehouses", conn)
                        warehouse_options = {row['WarehouseName']: row['WarehouseID'] for _, row in df_wh_list.iterrows()}
                        selected_wh_name = st.selectbox("Chọn Kho hàng", options=list(warehouse_options.keys()))
                        conn.close()
                    except:
                        st.error("Không thể tải danh sách kho.")
                
                with col2:
                    new_qty = st.number_input("Số lượng tồn thực tế mới", min_value=0, step=1)
                    new_location = st.text_input("Vị trí kệ (tùy chọn)", placeholder="VD: Kệ A1-02")
                
                submit_btn = st.form_submit_button("Cập nhật kho")

            # Xử lý khi bấm nút
            if submit_btn:
                try:
                    conn = get_db_connection()
                    cursor = conn.cursor()
                    
                    # 1. Kiểm tra xem sản phẩm có tồn tại không
                    cursor.execute("SELECT ProductName FROM Products WHERE ProductID = ?", (p_id,))
                    p_name = cursor.fetchone()
                    
                    if p_name:
                        wh_id = warehouse_options[selected_wh_name]
                        
                        # 2. Kiểm tra xem sản phẩm đã có trong kho đó chưa
                        cursor.execute("SELECT * FROM InventoryDetails WHERE ProductID = ? AND WarehouseID = ?", (p_id, wh_id))
                        exists = cursor.fetchone()
                        
                        if exists:
                            # Cập nhật số lượng nếu đã tồn tại
                            update_query = """
                                UPDATE InventoryDetails 
                                SET QuantityInStock = ?, Location = ?, LastUpdated = GETDATE()
                                WHERE ProductID = ? AND WarehouseID = ?
                            """
                            cursor.execute(update_query, (new_qty, new_location, p_id, wh_id))
                        else:
                            # Thêm mới nếu sản phẩm chưa có trong kho này
                            insert_query = """
                                INSERT INTO InventoryDetails (ProductID, WarehouseID, QuantityInStock, Location, LastUpdated)
                                VALUES (?, ?, ?, ?, GETDATE())
                            """
                            cursor.execute(insert_query, (p_id, wh_id, new_qty, new_location))
                        
                        conn.commit()
                        st.success(f"✅ Đã cập nhật: {p_name[0]} - Kho: {selected_wh_name} -> {new_qty} cái.")
                    else:
                        st.error(f"❌ Không tìm thấy sản phẩm có ID là {p_id}")
                        
                    conn.close()
                except Exception as e:
                    st.error(f"Lỗi khi cập nhật: {e}")
