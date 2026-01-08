//
//  ViewController.swift
//  ToDoList-App
//
//  Created by FDC.Kyle-NC-IOS on 10/21/25.
//

import UIKit

class ViewController: UIViewController {

    // MARK: - Properties
    private let todoManager = TodoManager()
    private var tableView: UITableView!
    private var addButton: UIButton!
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        
        // Observe changes to todos
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(todosDidUpdate),
            name: NSNotification.Name("TodosDidUpdate"),
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        // Create gradient background
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.systemBackground.cgColor,
            UIColor.systemGroupedBackground.cgColor
        ]
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        view.backgroundColor = .systemGroupedBackground
        title = "My Tasks"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationController?.navigationBar.largeTitleTextAttributes = [
            .foregroundColor: UIColor.label
        ]
        
        // Setup Table View
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(TodoCell.self, forCellReuseIdentifier: "TodoCell")
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        // Setup Add Button with gradient
        addButton = UIButton(type: .system)
        addButton.setTitle("+ Add New Task", for: .normal)
        addButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        
        // Create gradient background for button
        let buttonGradient = CAGradientLayer()
        buttonGradient.colors = [
            UIColor.systemBlue.cgColor,
            UIColor.systemPurple.cgColor
        ]
        buttonGradient.startPoint = CGPoint(x: 0, y: 0)
        buttonGradient.endPoint = CGPoint(x: 1, y: 0)
        buttonGradient.cornerRadius = 16
        addButton.layer.insertSublayer(buttonGradient, at: 0)
        
        addButton.setTitleColor(.white, for: .normal)
        addButton.layer.cornerRadius = 16
        addButton.layer.shadowColor = UIColor.systemBlue.cgColor
        addButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        addButton.layer.shadowRadius = 8
        addButton.layer.shadowOpacity = 0.3
        addButton.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        addButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(addButton)
        
        // Update gradient frame when view layout changes
        DispatchQueue.main.async {
            gradientLayer.frame = self.view.bounds
            buttonGradient.frame = self.addButton.bounds
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Update gradient frames
        if let gradientLayer = view.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = view.bounds
        }
        if let buttonGradient = addButton.layer.sublayers?.first as? CAGradientLayer {
            buttonGradient.frame = addButton.bounds
        }
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Table View
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: addButton.topAnchor, constant: -16),
            
            // Add Button
            addButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            addButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    // MARK: - Actions
    @objc private func addButtonTapped() {
        showAddTodoAlert()
    }
    
    @objc private func todosDidUpdate() {
        DispatchQueue.main.async {
            UIView.transition(with: self.tableView, duration: 0.3, options: .transitionCrossDissolve) {
                self.tableView.reloadData()
            }
        }
    }
    
    private func showAddTodoAlert() {
        let alert = UIAlertController(title: "New Task", message: "Enter a new task", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "Task title"
            textField.autocapitalizationType = .sentences
        }
        
        let addAction = UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let textField = alert.textFields?.first,
                  let text = textField.text,
                  !text.trimmingCharacters(in: .whitespaces).isEmpty else {
                return
            }
            self?.todoManager.addTodo(title: text)
            NotificationCenter.default.post(name: NSNotification.Name("TodosDidUpdate"), object: nil)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        alert.addAction(addAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
    }
    
    private func showEditTodoAlert(for todo: TodoItem) {
        let alert = UIAlertController(title: "Edit Task", message: "Update the task", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.text = todo.title
            textField.autocapitalizationType = .sentences
        }
        
        let saveAction = UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let textField = alert.textFields?.first,
                  let text = textField.text,
                  !text.trimmingCharacters(in: .whitespaces).isEmpty else {
                return
            }
            self?.todoManager.updateTodo(todo, newTitle: text)
            NotificationCenter.default.post(name: NSNotification.Name("TodosDidUpdate"), object: nil)
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        alert.addAction(saveAction)
        alert.addAction(cancelAction)
        
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension ViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todoManager.todos.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TodoCell", for: indexPath) as! TodoCell
        let todo = todoManager.todos[indexPath.row]
        cell.configure(with: todo)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let todo = todoManager.todos[indexPath.row]
        
        // Animate the toggle
        if let cell = tableView.cellForRow(at: indexPath) as? TodoCell {
            UIView.animate(withDuration: 0.2, animations: {
                cell.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            }) { _ in
                UIView.animate(withDuration: 0.2) {
                    cell.transform = .identity
                }
            }
        }
        
        todoManager.toggleTodo(todo)
        NotificationCenter.default.post(name: NSNotification.Name("TodosDidUpdate"), object: nil)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let todo = todoManager.todos[indexPath.row]
        
        // Delete action
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.todoManager.deleteTodo(todo)
            NotificationCenter.default.post(name: NSNotification.Name("TodosDidUpdate"), object: nil)
            completion(true)
        }
        
        // Edit action
        let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            self?.showEditTodoAlert(for: todo)
            completion(true)
        }
        editAction.backgroundColor = .systemBlue
        
        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        // Add fade-in animation
        cell.alpha = 0
        UIView.animate(withDuration: 0.3) {
            cell.alpha = 1
        }
    }
}

// MARK: - TodoCell
class TodoCell: UITableViewCell {
    private let containerView = UIView()
    private let titleLabel = UILabel()
    private let checkmarkImageView = UIImageView()
    private let checkmarkContainer = UIView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        // Container View with rounded corners and shadow
        containerView.backgroundColor = .secondarySystemGroupedBackground
        containerView.layer.cornerRadius = 16
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 8
        containerView.layer.shadowOpacity = 0.1
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)
        
        // Checkmark Container
        checkmarkContainer.backgroundColor = .systemGray6
        checkmarkContainer.layer.cornerRadius = 20
        checkmarkContainer.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(checkmarkContainer)
        
        // Checkmark Image View
        checkmarkImageView.contentMode = .scaleAspectFit
        checkmarkImageView.translatesAutoresizingMaskIntoConstraints = false
        checkmarkContainer.addSubview(checkmarkImageView)
        
        // Title Label
        titleLabel.font = .systemFont(ofSize: 17, weight: .medium)
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            // Container View
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            
            // Checkmark Container
            checkmarkContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            checkmarkContainer.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            checkmarkContainer.widthAnchor.constraint(equalToConstant: 40),
            checkmarkContainer.heightAnchor.constraint(equalToConstant: 40),
            
            // Checkmark Image View
            checkmarkImageView.centerXAnchor.constraint(equalTo: checkmarkContainer.centerXAnchor),
            checkmarkImageView.centerYAnchor.constraint(equalTo: checkmarkContainer.centerYAnchor),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 24),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 24),
            
            // Title Label
            titleLabel.leadingAnchor.constraint(equalTo: checkmarkContainer.trailingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            titleLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
    }
    
    func configure(with todo: TodoItem) {
        // Animate state changes
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseInOut) {
            if todo.isCompleted {
                // Completed state
                self.checkmarkImageView.image = UIImage(systemName: "checkmark.circle.fill")
                self.checkmarkImageView.tintColor = .white
                self.checkmarkContainer.backgroundColor = .systemGreen
                self.titleLabel.textColor = .secondaryLabel
                
                // Apply strikethrough
                let attributedString = NSMutableAttributedString(string: todo.title)
                attributedString.addAttribute(
                    .strikethroughStyle,
                    value: NSUnderlineStyle.single.rawValue,
                    range: NSRange(location: 0, length: todo.title.count)
                )
                self.titleLabel.attributedText = attributedString
                
                // Slight scale down for completed items
                self.containerView.transform = CGAffineTransform(scaleX: 0.98, y: 0.98)
                self.containerView.alpha = 0.8
            } else {
                // Incomplete state - NO strikethrough (completely removed)
                self.checkmarkImageView.image = UIImage(systemName: "circle")
                self.checkmarkImageView.tintColor = .systemGray3
                self.checkmarkContainer.backgroundColor = .systemGray6
                self.titleLabel.textColor = .label
                
                // Create fresh attributed string WITHOUT strikethrough
                let attributedString = NSAttributedString(string: todo.title)
                self.titleLabel.attributedText = attributedString
                
                // Normal scale and opacity
                self.containerView.transform = .identity
                self.containerView.alpha = 1.0
            }
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        containerView.transform = .identity
        containerView.alpha = 1.0
    }
}

